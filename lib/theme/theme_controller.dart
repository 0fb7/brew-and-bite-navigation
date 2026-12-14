import 'package:flutter/material.dart';

/// The theme the user has chosen. It starts as [ThemeMode.system], so the
/// app follows the device until the user presses the theme toggle.
final ValueNotifier<ThemeMode> themeController = ValueNotifier(
  ThemeMode.system,
);

/// Switches to the opposite of the theme currently on screen.
void toggleTheme(Brightness currentBrightness) {
  themeController.value = currentBrightness == Brightness.dark
      ? ThemeMode.light
      : ThemeMode.dark;
}
