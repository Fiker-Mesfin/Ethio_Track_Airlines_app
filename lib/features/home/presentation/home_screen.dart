import 'package:flutter/material.dart';
import '../../tracking/presentation/tracking_screen.dart';
import '../../schedules/presentation/schedules_screen.dart';
import '../../routes/presentation/routes_screen.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/theme_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      // --- THE DRAWER ---
      drawer: Drawer(
        child: Column(
          children: [
            // Header with App Branding
            DrawerHeader(
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.flight, color: Colors.white, size: 40),
                    SizedBox(height: 10),
                    Text(
                      'ETHIO TRACK',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Welcome Section
            const ListTile(
              leading: Icon(Icons.handshake_rounded),
              title: Text('Welcome'),
              subtitle: Text('Enjoy real-time tracking of Ethiopian Airlines.'),
            ),

            const Divider(),

            // About Us Section
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'About Us',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Ethio Track is an independent flight monitoring tool. Our mission is to provide aviation enthusiasts and travelers with accurate, live data for Ethiopian Airlines across the globe.',
                    style: TextStyle(fontSize: 14, height: 1.5),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Version Info
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Version 1.0.0',
                style: TextStyle(color: theme.hintColor, fontSize: 12),
              ),
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Wrap with Builder so context can find the Scaffold to open Drawer
                    Builder(
                      builder: (context) => IconButton(
                        icon: const Icon(Icons.menu),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
                    ),

                    IconButton(
                      onPressed: () {
                        Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
                      },
                      icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: Image.asset(
                    'assets/images/plane.png', // Ensure this exists in your assets
                    height: 250,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),

                const SizedBox(height: 30),

                const Text(
                  'ETHIO TRACK',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Track Ethiopian Airlines flights in real time with live radar, routes, and schedules.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 40),

                buildMenuCard(
                  context: context,
                  title: 'Track Flights',
                  icon: Icons.flight_takeoff,
                  screen: const TrackingScreen(),
                ),
                buildMenuCard(
                  context: context,
                  title: 'Flight Schedules',
                  icon: Icons.schedule,
                  screen: const SchedulesScreen(),
                ),
                buildMenuCard(
                  context: context,
                  title: 'Airline Routes',
                  icon: Icons.route,
                  screen: const RoutesScreen(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildMenuCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Widget screen,
  }) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(theme.brightness == Brightness.dark ? 0.3 : 0.1),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 35,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: theme.hintColor,
            ),
          ],
        ),
      ),
    );
  }
}