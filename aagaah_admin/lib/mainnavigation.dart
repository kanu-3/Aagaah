import 'package:flutter/material.dart';

import 'mainscreens/navigationscreens/home.dart';
import 'mainscreens/navigationscreens/alerts/alert.dart';
import 'mainscreens/navigationscreens/sos.dart';
import 'mainscreens/navigationscreens/zone.dart';
import 'mainscreens/navigationscreens/profile.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    Alerts(),
    SosScreen(),
    ZoneScreen(),
    AdminProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.warning), label: "Alert"),
          BottomNavigationBarItem(
            icon: Icon(Icons.radio_button_checked), 
            label: "SOS"
          ),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: "Zone"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
