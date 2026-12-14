import 'package:flutter/material.dart';
import 'package:flutter_assignment/main.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps the whole app at a given logical screen size (it opens on Home).
Future<void> pumpApp(
  WidgetTester tester, {
  Size size = const Size(800, 1000),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const BrewAndBiteApp());
  await tester.pumpAndSettle();
}

/// Taps a widget that is currently visible and waits for animations.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.tap(finder.hitTestable().first);
  await tester.pumpAndSettle();
}

/// Opens the drawer of the screen on top and taps one of its entries.
Future<void> openFromDrawer(WidgetTester tester, String title) async {
  await tapVisible(tester, find.byTooltip('Open navigation menu'));
  await tapVisible(
    tester,
    find.descendant(of: find.byType(Drawer), matching: find.text(title)),
  );
}

/// Presses the system back button (Android back / browser back).
Future<void> systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}
