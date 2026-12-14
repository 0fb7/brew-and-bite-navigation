import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

export 'screens/home_shell.dart' show AppScreen;

void main() {
  runApp(const AssignmentApp());
}

class AssignmentApp extends StatelessWidget {
  const AssignmentApp({super.key, this.initialScreen = AppScreen.profile});

  /// The tab shown first (the tests use this to open a specific screen).
  final AppScreen initialScreen;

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
          home: HomeShell(initialScreen: initialScreen),
        );
      },
    );
  }
}
