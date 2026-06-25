import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/services/flightlabs_service.dart';

class SchedulesScreen extends StatefulWidget {
  const SchedulesScreen({super.key});

  @override
  State<SchedulesScreen> createState() => _SchedulesScreenState();
}

class _SchedulesScreenState extends State<SchedulesScreen> {
  final FlightLabsService service = FlightLabsService();
  List schedules = [];
  bool loading = true;

  Future<void> loadSchedules() async {
    setState(() => loading = true);
    final data = await service.getSchedules();
    setState(() {
      schedules = data;
      loading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    loadSchedules();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      // 1. Remove hardcoded Color(0xFFF8FAFC)
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        // 2. Background transparent or theme color
        backgroundColor: Colors.transparent,
        title: Text(
          'Live Flight Tracker',
          style: TextStyle(
            // 3. Remove hardcoded black87
            color: theme.textTheme.titleLarge?.color,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.orange),
            onPressed: loadSchedules,
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : schedules.isEmpty
          ? _buildEmptyState(theme)
          : ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: schedules.length,
        itemBuilder: (context, index) {
          final data = schedules[index];
          return GestureDetector(
            onTap: () async {
              final flightNumber = data["number"];
              final details = await service.getFlightByNumber(flightNumber);
              if (details != null) {
                showModalBottomSheet(
                  context: context,
                  // 4. Modal needs a background color that matches dark mode
                  backgroundColor: theme.colorScheme.surface,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  builder: (_) => _buildFlightDetails(details, theme),
                );
              }
            },
            child: _buildFlightTicket(data, theme),
          );
        },
      ),
    );
  }

  Widget _buildFlightDetails(Map<String, dynamic> data, ThemeData theme) {
    final flight = data["number"] ?? "N/A";
    final dep = data["departure"]?["airport"];
    final arr = data["arrival"]?["airport"];
    final depIata = dep?["iata"] ?? "---";
    final arrIata = arr?["iata"] ?? "---";
    final depCity = dep?["municipalityName"] ?? "Unknown";
    final arrCity = arr?["municipalityName"] ?? "Unknown";
    final time = data["departure"]?["scheduledTime"]?["local"] ?? "";

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            flight,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildAirportNode(depIata, depCity, CrossAxisAlignment.start, theme),
              const Icon(Icons.flight, color: Colors.orange),
              _buildAirportNode(arrIata, arrCity, CrossAxisAlignment.end, theme),
            ],
          ),
          const SizedBox(height: 20),
          Text("Departure: $time", style: TextStyle(color: theme.hintColor)),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.airplanemode_inactive, size: 80, color: theme.disabledColor),
          const SizedBox(height: 16),
          Text(
            "No active schedules found",
            style: TextStyle(color: theme.hintColor, fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildFlightTicket(dynamic data, ThemeData theme) {
    final flightNum = data["number"] ?? "N/A";
    final depAirport = "ADD";
    final depCity = "Addis Ababa";
    final movement = data["movement"] ?? {};
    final destAirportObj = movement["airport"] ?? {};
    final arrAirport = destAirportObj["iata"] ?? "---";
    final arrCity = destAirportObj["name"] ?? "Destination";

    final status = data["status"] ?? "Scheduled";

    final rawTime = movement["scheduledTime"]?["local"] ?? "";

    String formattedTime = "--";

    if (rawTime.isNotEmpty) {
      try {
        final parsedDate = DateTime.parse(rawTime);

        formattedTime = DateFormat(
          'MMM d \'at\' hh:mm a',
        ).format(parsedDate);
      } catch (e) {
        formattedTime = "Invalid time";
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // 5. Use surface color (will be white in light, dark grey in dark)
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(theme.brightness == Brightness.dark ? 0.3 : 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(flightNum, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  status,
                  style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(depAirport, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(width: 10),
              const Icon(Icons.flight_takeoff, color: Colors.orange),
              const SizedBox(width: 10),
              Text(arrAirport, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(depCity, style: TextStyle(color: theme.hintColor)),
              Text(arrCity, style: TextStyle(color: theme.hintColor)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Departure", style: TextStyle(color: theme.hintColor)),
              Text(formattedTime, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAirportNode(String iata, String city, CrossAxisAlignment align, ThemeData theme) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          iata,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: theme.textTheme.titleLarge?.color,
          ),
        ),
        Text(
          city,
          style: TextStyle(fontSize: 12, color: theme.hintColor, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}