import 'package:flutter/material.dart';

import '../models/favourites_model.dart';
import '../screens/catalog_screen.dart';
import '../screens/menu_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/registration_screen.dart';

/// The top-level sections the drawer can open.
enum DrawerDestination { home, menu, favourites, fullMenu, joinClub, profile }

/// Navigation drawer shown on every top-level screen.
///
/// It reads the favourites counter straight from the shared model, so no
/// screen has to pass favourites data into it.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.current});

  final DrawerDestination current;

  /// Closes the drawer, goes back to the home screen and pushes the chosen
  /// section on top of it, so the back stack is always Home → section.
  void _open(BuildContext context, DrawerDestination destination) {
    final navigator = Navigator.of(context);
    navigator.pop(); // close the drawer
    if (destination == current) return;

    navigator.popUntil((route) => route.isFirst);
    if (destination == DrawerDestination.home) return;
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => _screenFor(destination)),
    );
  }

  Widget _screenFor(DrawerDestination destination) {
    return switch (destination) {
      DrawerDestination.menu => const MenuScreen(),
      DrawerDestination.favourites => const MenuScreen(
        initialTab: MenuTab.favourites,
      ),
      DrawerDestination.fullMenu => const CatalogScreen(),
      DrawerDestination.joinClub => const RegistrationScreen(),
      DrawerDestination.profile => const ProfileScreen(),
      DrawerDestination.home => throw ArgumentError('Home is the root route'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final favourites = FavouritesScope.of(context);

    Widget tile(
      DrawerDestination destination,
      IconData icon,
      String title, {
      Widget? trailing,
    }) {
      return ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: trailing,
        selected: destination == current,
        selectedColor: colorScheme.onSecondaryContainer,
        selectedTileColor: colorScheme.secondaryContainer,
        shape: const StadiumBorder(),
        onTap: () => _open(context, destination),
      );
    }

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: colorScheme.primaryContainer),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.coffee, color: colorScheme.onPrimary),
                ),
                const SizedBox(height: 12),
                Text(
                  'Brew & Bite',
                  style: textTheme.titleLarge?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Café menu & rewards club',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                tile(DrawerDestination.home, Icons.home_outlined, 'Home'),
                tile(
                  DrawerDestination.menu,
                  Icons.restaurant_menu,
                  "Today's menu",
                ),
                tile(
                  DrawerDestination.favourites,
                  Icons.favorite_outline,
                  'Favourites',
                  trailing: ListenableBuilder(
                    listenable: favourites,
                    builder: (context, _) => Badge.count(
                      count: favourites.count,
                      isLabelVisible: favourites.count > 0,
                      backgroundColor: colorScheme.primary,
                      textColor: colorScheme.onPrimary,
                    ),
                  ),
                ),
                tile(
                  DrawerDestination.fullMenu,
                  Icons.grid_view_outlined,
                  'Full menu (list & grid)',
                ),
                tile(
                  DrawerDestination.joinClub,
                  Icons.how_to_reg_outlined,
                  'Join the club',
                ),
                tile(
                  DrawerDestination.profile,
                  Icons.person_outline,
                  'Student profile',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
