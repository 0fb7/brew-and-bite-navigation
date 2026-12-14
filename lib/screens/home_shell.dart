import 'package:flutter/material.dart';

import 'catalog_screen.dart';
import 'profile_screen.dart';
import 'registration_screen.dart';

/// The three screens of the app, in the order of the navigation bar.
enum AppScreen { profile, catalog, register }

/// Bottom navigation between the profile, the catalog and the registration
/// form. IndexedStack keeps each screen alive, so a half-filled form is not
/// lost when the user looks at another tab.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.initialScreen = AppScreen.profile});

  final AppScreen initialScreen;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _selectedIndex = widget.initialScreen.index;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: const [
          ProfileScreen(),
          CatalogScreen(),
          RegistrationScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_cafe_outlined),
            selectedIcon: Icon(Icons.local_cafe),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Icon(Icons.how_to_reg_outlined),
            selectedIcon: Icon(Icons.how_to_reg),
            label: 'Join',
          ),
        ],
      ),
    );
  }
}
