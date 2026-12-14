import 'package:flutter/material.dart';

import '../theme/theme_controller.dart';

/// App bar actions that switch between the light and dark theme.
///
/// After a manual choice, a second button appears that hands control back
/// to the device's system setting.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeController,
      builder: (context, mode, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (mode != ThemeMode.system)
              IconButton(
                tooltip: 'Follow system theme',
                icon: const Icon(Icons.brightness_auto_outlined),
                onPressed: () => themeController.value = ThemeMode.system,
              ),
            IconButton(
              tooltip: isDark
                  ? 'Switch to light theme'
                  : 'Switch to dark theme',
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              ),
              onPressed: () => toggleTheme(brightness),
            ),
          ],
        );
      },
    );
  }
}
