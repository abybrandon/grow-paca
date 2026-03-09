import 'package:flutter/material.dart';
import 'package:growpaca/home/dashboard_screen.dart';
import 'package:growpaca/home/growth_screen.dart' show GrowthTrackerScreen;
import 'package:growpaca/home/herd_list_screen.dart';
import 'package:growpaca/profile/profile_screen.dart';
// Import halaman-halaman yang nanti akan dibuat
// import 'dashboard_screen.dart';
// import 'herd_list_screen.dart';
// import 'growth_tracker_screen.dart';
// import 'settings_screen.dart';

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _selectedIndex = 0;

  // List halaman untuk navigasi
  final List<Widget> _screens = [
    DashboardScreen(),
    HerdListScreen(),
    GrowthTrackerScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: NavigationBar(
          elevation: 0,
          backgroundColor: Colors.white,
          selectedIndex: _selectedIndex,
          onDestinationSelected: (int index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          // Warna indikator (lingkaran di belakang ikon yang aktif)
          indicatorColor: const Color(0xFFE8F0EC),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined, color: Colors.black54),
              selectedIcon: Icon(Icons.dashboard, color: Color(0xFF4A6B5C)),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.pets_outlined, color: Colors.black54),
              selectedIcon: Icon(Icons.pets, color: Color(0xFF4A6B5C)),
              label: 'Herd',
            ),
            NavigationDestination(
              icon: Icon(Icons.show_chart_outlined, color: Colors.black54),
              selectedIcon: Icon(Icons.show_chart, color: Color(0xFF4A6B5C)),
              label: 'Growth',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined, color: Colors.black54),
              selectedIcon: Icon(Icons.settings, color: Color(0xFF4A6B5C)),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
