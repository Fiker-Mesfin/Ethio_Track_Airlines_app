import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/theme_provider.dart';
import 'core/theme/app_theme.dart';

import 'features/home/presentation/home_screen.dart';
import 'features/routes/presentation/routes_screen.dart';
import 'features/schedules/presentation/schedules_screen.dart';
import 'features/settings/presentation/settings_screen.dart';
import 'features/tracking/presentation/tracking_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),

      child: const EthioTrackApp(),
    ),
  );
}

class EthioTrackApp extends StatelessWidget {
  const EthioTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.currentTheme,

      // Keep your light theme or move it to AppTheme too
      theme: ThemeData(
        useMaterial3: true, // If using Material 3
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,

        // This part removes the "pinkish" tint from cards and containers
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
          surface: Colors.white, // Forces cards/containers to be white
        ),

        // Explicitly setting card color for older widgets
        cardColor: Colors.white,
      ),

      // FIX: Use your custom darkTheme here instead of creating a new one
      darkTheme: AppTheme.darkTheme,

      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() =>
      _MainNavigationState();
}

class _MainNavigationState
    extends State<MainNavigation> {
  int currentIndex = 0;

  final List<Widget> screens = [
    const HomeScreen(),
    const TrackingScreen(),
    const SchedulesScreen(),
    const RoutesScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[currentIndex],

      bottomNavigationBar:
      BottomNavigationBar(
        currentIndex: currentIndex,

        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },

        type:
        BottomNavigationBarType.fixed,

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.flight),
            label: 'Tracking',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.schedule),
            label: 'Schedules',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.route),
            label: 'Routes',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}