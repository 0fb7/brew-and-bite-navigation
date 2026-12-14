import 'package:flutter/material.dart';

import 'models/favourites_model.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

void main() {
  runApp(const BrewAndBiteApp());
}

/// App root. It creates the one shared [FavouritesModel], places it above
/// the Navigator with [FavouritesScope] so every route can reach it, and
/// disposes it when the app is closed.
class BrewAndBiteApp extends StatefulWidget {
  const BrewAndBiteApp({super.key});

  @override
  State<BrewAndBiteApp> createState() => _BrewAndBiteAppState();
}

class _BrewAndBiteAppState extends State<BrewAndBiteApp> {
  final FavouritesModel _favourites = FavouritesModel();

  @override
  void dispose() {
    _favourites.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FavouritesScope(
      model: _favourites,
      // Rebuilds MaterialApp whenever the theme toggle changes the mode.
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: themeController,
        builder: (context, themeMode, _) {
          return MaterialApp(
            title: 'Brew & Bite',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
