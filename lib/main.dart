import 'dart:collection';

import 'package:flutter/material.dart';

import 'models/catalog_item.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

void main() {
  runApp(const BrewAndBiteApp());
}

/// App root.
///
/// Lifted state: this StatefulWidget owns the favourites list. It passes a
/// read-only view of the list down through constructors and receives
/// changes back through the [_toggleFavourite] callback.
class BrewAndBiteApp extends StatefulWidget {
  const BrewAndBiteApp({super.key});

  @override
  State<BrewAndBiteApp> createState() => _BrewAndBiteAppState();
}

class _BrewAndBiteAppState extends State<BrewAndBiteApp> {
  final List<CatalogItem> _favourites = [];

  void _toggleFavourite(CatalogItem item) {
    setState(() {
      // remove() returns false when the item was not there, so add it.
      if (!_favourites.remove(item)) _favourites.add(item);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds MaterialApp whenever the theme toggle changes the mode.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeController,
      builder: (context, themeMode, _) {
        return MaterialApp(
          title: 'Brew & Bite',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          home: HomeScreen(
            favourites: UnmodifiableListView(_favourites),
            onToggleFavourite: _toggleFavourite,
          ),
        );
      },
    );
  }
}
