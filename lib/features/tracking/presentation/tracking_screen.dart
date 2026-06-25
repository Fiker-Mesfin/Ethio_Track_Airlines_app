import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../core/services/api_service.dart';
import '../../home/data/aircraft_model.dart';
import '../../../core/theme/theme_provider.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  final ApiService apiService = ApiService();
  final TextEditingController searchController = TextEditingController();
  final MapController mapController = MapController();

  List<AircraftModel> flights = [];
  List<AircraftModel> filteredFlights = [];
  bool isLoading = false;
  Timer? refreshTimer;

  // Stores the search query so background refreshes don't wipe out your search
  String currentSearchQuery = "";

  @override
  void initState() {
    super.initState();
    fetchFlights();

    // Auto-refresh every 15 seconds
    refreshTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      fetchFlights();
    });
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    searchController.dispose();
    super.dispose();
  }

  Future<void> fetchFlights() async {
    // Only show the big spinner on the very first load
    if (flights.isEmpty) {
      setState(() => isLoading = true);
    }

    try {
      final data = await apiService.getFlights();

      // Filter for Ethiopian Airlines (ETH)
      final etFlights = data.where((flight) {
        final callsign = (flight[1] ?? '').toString();
        return callsign.contains('ETH');
      }).toList();

      // Map to models and remove invalid coordinates
      flights = etFlights
          .map((e) => AircraftModel.fromJson(e))
          .where((flight) => flight.latitude != 0 && flight.longitude != 0)
          .toList();

      // Re-apply current search filter to the fresh data
      _applyFilter();

    } catch (e) {
      debugPrint("Fetch Error: ${e.toString()}");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _applyFilter() {
    setState(() {
      if (currentSearchQuery.isEmpty) {
        filteredFlights = flights;
      } else {
        filteredFlights = flights.where((flight) {
          return flight.callsign
              .toLowerCase()
              .contains(currentSearchQuery.toLowerCase());
        }).toList();
      }
    });
  }

  void searchFlight(String query) {
    currentSearchQuery = query;
    _applyFilter();

    // Auto-center camera if a specific flight is found via search
    if (filteredFlights.length == 1) {
      mapController.move(
        LatLng(filteredFlights.first.latitude, filteredFlights.first.longitude),
        6.5,
      );
    }
  }

  void showFlightDetails(AircraftModel flight) {
    // Access theme once at the start
    final theme = Theme.of(context);

    showModalBottomSheet(
      // Use theme surface color so it's not "pinkish" in light mode
      backgroundColor: theme.colorScheme.surface,
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Icon(Icons.flight, size: 50, color: theme.colorScheme.primary),
              ),
              const SizedBox(height: 15),
              Text(
                flight.callsign,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: theme.textTheme.titleLarge?.color,
                ),
              ),
              const SizedBox(height: 20),
              buildInfoRow(theme, 'Speed', '${flight.velocity.toStringAsFixed(0)} km/h'),
              buildInfoRow(theme, 'Altitude', '${flight.altitude.toStringAsFixed(0)} m'),
              buildInfoRow(theme, 'Latitude', '${flight.latitude.toStringAsFixed(4)}'),
              buildInfoRow(theme, 'Longitude', '${flight.longitude.toStringAsFixed(4)}'),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close Details', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildInfoRow(ThemeData theme, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontSize: 16, color: theme.hintColor)),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: theme.textTheme.bodyLarge?.color)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: const MapOptions(
              initialCenter: LatLng(9.03, 38.74),
              initialZoom: 5,
            ),
            children: [
              TileLayer(
                // We remove the 'isDark' check and always use the standard OSM URL
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',

                // You don't need subdomains for standard OpenStreetMap
                userAgentPackageName: 'com.ethiotrack.app',
              ),
              MarkerLayer(
                markers: filteredFlights.map((flight) {
                  return Marker(
                    point: LatLng(flight.latitude, flight.longitude),
                    width: 80,
                    height: 80,
                    child: GestureDetector(
                      onTap: () => showFlightDetails(flight),
                      child: Column(
                        children: [
                          Transform.rotate(
                            angle: flight.heading * 3.14159 / 180,
                            child: Icon(
                              Icons.airplanemode_active,
                              color: theme.colorScheme.primary, // Using your Ethio-Green
                              size: 35,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              // Keep label dark but readable
                              color: isDark ? Colors.white.withOpacity(0.9) : Colors.black.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              flight.callsign,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.black : Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          // Search Bar
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.5 : 0.1),
                    blurRadius: 20,
                  )
                ],
              ),
              child: TextField(
                controller: searchController,
                onChanged: searchFlight,
                style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                decoration: InputDecoration(
                  hintText: 'Search Ethiopian Flight...',
                  hintStyle: TextStyle(color: theme.hintColor),
                  prefixIcon: Icon(Icons.search, color: theme.colorScheme.primary),
                  filled: true,
                  // Use theme surface color!
                  fillColor: theme.colorScheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: isDark ? BorderSide(color: theme.dividerColor) : BorderSide.none,
                  ),
                ),
              ),
            ),
          ),

          if (isLoading)
            Center(child: CircularProgressIndicator(color: theme.colorScheme.primary)),
        ],
      ),
    );
  }
}