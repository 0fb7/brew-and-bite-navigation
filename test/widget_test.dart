import 'package:flutter/material.dart';
import 'package:flutter_assignment/models/catalog_item.dart';
import 'package:flutter_assignment/theme/theme_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

/// Assignment 1 and 2 behaviour that must still work in Assignment 3.
void main() {
  const narrow = Size(320, 640);
  const wide = Size(1100, 800);

  setUp(() => themeController.value = ThemeMode.system);

  group('Theme', () {
    testWidgets('starts in system mode with light and dark themes set', (
      tester,
    ) async {
      await pumpApp(tester);

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.system);
      expect(app.theme!.brightness, Brightness.light);
      expect(app.darkTheme!.brightness, Brightness.dark);
      expect(app.theme!.textTheme.bodyMedium!.fontFamily, 'Poppins');
    });

    testWidgets('toggle switches between dark and light, then back to system', (
      tester,
    ) async {
      await pumpApp(tester);

      await tapVisible(tester, find.byTooltip('Switch to dark theme'));
      expect(themeController.value, ThemeMode.dark);
      expect(
        Theme.of(tester.element(find.text('Brew & Bite').first)).brightness,
        Brightness.dark,
      );

      await tapVisible(tester, find.byTooltip('Switch to light theme'));
      expect(themeController.value, ThemeMode.light);

      await tapVisible(tester, find.byTooltip('Follow system theme'));
      expect(themeController.value, ThemeMode.system);
    });
  });

  group('Profile screen', () {
    for (final size in [narrow, wide]) {
      testWidgets('renders without overflow at ${size.width.toInt()}px', (
        tester,
      ) async {
        await pumpApp(tester, size: size);
        await openFromDrawer(tester, 'Student profile');

        expect(tester.takeException(), isNull);
        expect(find.text('Fares Salem Basaleh'), findsOneWidget);
        expect(find.byType(CircleAvatar), findsOneWidget);
        expect(find.byIcon(Icons.email_outlined), findsOneWidget);
      });
    }
  });

  group('Full menu (A1 catalog)', () {
    testWidgets('list view uses Card + ListTile for every item', (
      tester,
    ) async {
      await pumpApp(tester, size: const Size(400, 2000));
      await tapVisible(tester, find.text('Full menu'));

      expect(tester.takeException(), isNull);
      expect(catalogItems.length, greaterThanOrEqualTo(10));
      expect(find.byType(ListTile), findsNWidgets(catalogItems.length));
      expect(find.text('28.00 SAR'), findsOneWidget);
    });

    for (final size in [narrow, wide]) {
      testWidgets('grid view renders at ${size.width.toInt()}px', (
        tester,
      ) async {
        await pumpApp(tester, size: size);
        await openFromDrawer(tester, 'Full menu (list & grid)');
        await tapVisible(tester, find.text('Grid'));

        expect(tester.takeException(), isNull);
        expect(find.byType(GridView), findsOneWidget);
      });
    }
  });
}
