import 'package:flutter/material.dart';
import 'package:flutter_assignment/main.dart';
import 'package:flutter_assignment/models/catalog_item.dart';
import 'package:flutter_assignment/theme/theme_controller.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps the app at a given logical screen size.
Future<void> pumpAt(WidgetTester tester, AppScreen screen, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(AssignmentApp(initialScreen: screen));
  await tester.pumpAndSettle();
}

void main() {
  const narrow = Size(320, 640);
  const wide = Size(1100, 800);

  setUp(() => themeController.value = ThemeMode.system);

  group('Theme', () {
    testWidgets('starts in system mode with light and dark themes set', (
      tester,
    ) async {
      await pumpAt(tester, AppScreen.profile, wide);

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.system);
      expect(app.theme!.brightness, Brightness.light);
      expect(app.darkTheme!.brightness, Brightness.dark);
      expect(app.theme!.textTheme.bodyMedium!.fontFamily, 'Poppins');
    });

    testWidgets('toggle switches between dark and light, then back to system', (
      tester,
    ) async {
      await pumpAt(tester, AppScreen.profile, wide);
      final toggle = find.byTooltip('Switch to dark theme');

      await tester.tap(toggle.hitTestable());
      await tester.pumpAndSettle();
      expect(themeController.value, ThemeMode.dark);
      expect(
        Theme.of(tester.element(find.text('Student Profile'))).brightness,
        Brightness.dark,
      );

      await tester.tap(find.byTooltip('Switch to light theme').hitTestable());
      await tester.pumpAndSettle();
      expect(themeController.value, ThemeMode.light);

      await tester.tap(find.byTooltip('Follow system theme').hitTestable());
      await tester.pumpAndSettle();
      expect(themeController.value, ThemeMode.system);
    });
  });

  group('Profile screen', () {
    for (final size in [narrow, wide]) {
      testWidgets('renders without overflow at ${size.width.toInt()}px', (
        tester,
      ) async {
        await pumpAt(tester, AppScreen.profile, size);

        expect(tester.takeException(), isNull);
        expect(find.text('Fares Salem Basaleh'), findsOneWidget);
        expect(find.byType(CircleAvatar), findsOneWidget);
        expect(find.byIcon(Icons.email_outlined), findsOneWidget);
        expect(find.byIcon(Icons.phone_outlined), findsOneWidget);
        expect(find.byIcon(Icons.location_on_outlined), findsOneWidget);
      });
    }
  });

  group('Catalog screen', () {
    testWidgets('list view uses Card + ListTile for every item', (
      tester,
    ) async {
      await pumpAt(tester, AppScreen.catalog, const Size(400, 2000));

      expect(tester.takeException(), isNull);
      expect(catalogItems.length, greaterThanOrEqualTo(10));
      expect(find.byType(ListTile), findsNWidgets(catalogItems.length));
      expect(find.text('28.00 SAR'), findsOneWidget);
    });

    for (final size in [narrow, wide]) {
      testWidgets('grid view renders at ${size.width.toInt()}px', (
        tester,
      ) async {
        await pumpAt(tester, AppScreen.catalog, size);

        await tester.tap(find.text('Grid'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(GridView), findsOneWidget);
        expect(find.text('Espresso'), findsOneWidget);
      });
    }
  });

  testWidgets('bottom navigation opens the registration form', (tester) async {
    await pumpAt(tester, AppScreen.profile, narrow);

    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();

    expect(find.text('Join the Club'), findsOneWidget);
    expect(find.text('Submit'), findsOneWidget);
  });
}
