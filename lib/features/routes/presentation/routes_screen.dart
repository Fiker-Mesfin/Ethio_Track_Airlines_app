import 'package:flutter/material.dart';
import '../../../core/services/flightlabs_service.dart';

class RoutesScreen extends StatefulWidget {
  const RoutesScreen({super.key});

  @override
  State<RoutesScreen> createState() => _RoutesScreenState();
}

class _RoutesScreenState extends State<RoutesScreen> {
  final FlightLabsService service = FlightLabsService();
  List<Map<String, dynamic>> processedRoutes = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetchAndProcessRoutes();
  }

  Future<void> _fetchAndProcessRoutes() async {
    setState(() => loading = true);
    final rawSchedules = await service.getSchedules();
    Map<String, Map<String, dynamic>> routeGroups = {};

    for (var flight in rawSchedules) {
      final movement = flight["movement"] ?? {};
      final destObj = movement["airport"] ?? {};
      final iata = destObj["iata"] ?? "---";
      final city = destObj["name"] ?? "Unknown Destination";

      if (iata != "---") {
        if (routeGroups.containsKey(iata)) {
          routeGroups[iata]!["flights"] += 1;
        } else {
          routeGroups[iata] = {
            "from": "ADD",
            "to": iata,
            "fromCity": "Addis Ababa",
            "toCity": city,
            "flights": 1,
          };
        }
      }
    }

    final sortedList = routeGroups.values.toList();
    sortedList.sort((a, b) => b["flights"].compareTo(a["flights"]));

    setState(() {
      processedRoutes = sortedList;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); // Access current theme

    return Scaffold(
      // Use theme background instead of hardcoded hex
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent, // Looks better with dark mode
        title: Text(
          "Popular Routes Today",
          style: TextStyle(
            color: theme.textTheme.titleLarge?.color, // Adapt text color
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.orange),
            onPressed: _fetchAndProcessRoutes,
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : processedRoutes.isEmpty
          ? _buildEmptyState(theme)
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: processedRoutes.length,
        itemBuilder: (_, index) {
          return _buildRouteCard(processedRoutes[index], theme);
        },
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.map_outlined, size: 80, color: theme.disabledColor),
          const SizedBox(height: 16),
          Text(
            "No active routes found right now.",
            style: TextStyle(color: theme.hintColor, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteCard(Map<String, dynamic> route, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        // Use surface color for the card background
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            // Subtle shadow that adapts to dark mode
            color: Colors.black.withOpacity(theme.brightness == Brightness.dark ? 0.3 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Airport Codes
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                route["from"].toString(),
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const Icon(Icons.flight_takeoff, color: Colors.orange, size: 28),
              Text(
                route["to"].toString(),
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Cities
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                route["fromCity"].toString(),
                style: TextStyle(color: theme.hintColor),
              ),
              Text(
                route["toCity"].toString(),
                style: TextStyle(color: theme.hintColor),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Flights Count Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.trending_up, size: 16, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  "${route["flights"]} Flights Today",
                  style: const TextStyle(
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}