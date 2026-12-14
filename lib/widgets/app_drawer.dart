import 'package:flutter/material.dart';

import '../models/catalog_item.dart';
import '../screens/catalog_screen.dart';
import '../screens/menu_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/registration_screen.dart';

/// The top-level sections the drawer can open.
enum DrawerDestination { home, menu, favourites, fullMenu, joinClub, profile }

/// Navigation drawer shown on every top-level screen.
///
/// Lifted state: the drawer does not own the favourites. It receives the
/// list and the toggle callback from its screen, only to show the counter
/// and to hand them on to the screens it opens.
class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.current,
    required this.favourites,
    required this.onToggleFavourite,
  });

  final DrawerDestination current;
  final List<CatalogItem> favourites;
  final ValueChanged<CatalogItem> onToggleFavourite;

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
      DrawerDestination.menu || DrawerDestination.favourites => MenuScreen(
        favourites: favourites,
        onToggleFavourite: onToggleFavourite,
        initialTab: destination == DrawerDestination.favourites
            ? MenuTab.favourites
            : MenuTab.drinks,
      ),
      DrawerDestination.fullMenu => CatalogScreen(
        favourites: favourites,
        onToggleFavourite: onToggleFavourite,
      ),
      DrawerDestination.joinClub => RegistrationScreen(
        favourites: favourites,
        onToggleFavourite: onToggleFavourite,
      ),
      DrawerDestination.profile => ProfileScreen(
        favourites: favourites,
        onToggleFavourite: onToggleFavourite,
      ),
      DrawerDestination.home => throw ArgumentError('Home is the root route'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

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
                  trailing: Badge.count(
                    count: favourites.length,
                    isLabelVisible: favourites.isNotEmpty,
                    backgroundColor: colorScheme.primary,
                    textColor: colorScheme.onPrimary,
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
