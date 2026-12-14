import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

/// Taps a tab of the menu screen by its label.
Future<void> openTab(WidgetTester tester, String label) async {
  await tapVisible(
    tester,
    find.descendant(of: find.byType(TabBar), matching: find.text(label)),
  );
}

/// The number shown inside the Badge that wraps [icon] (null when hidden).
String? badgeLabel(WidgetTester tester, Finder scope, IconData icon) {
  final badge = find.ancestor(
    of: find.descendant(of: scope, matching: find.byIcon(icon)),
    matching: find.byType(Badge),
  );
  final widget = tester.widget<Badge>(badge.first);
  if (!widget.isLabelVisible) return null;
  return (widget.label! as Text).data;
}

void main() {
  group('Navigation', () {
    testWidgets('home links to every section and back works', (tester) async {
      await pumpApp(tester);

      for (final (tile, title) in [
        ("Today's menu", "Today's Menu"),
        ('Join the club', 'Join the Club'),
        ('Full menu', 'Full Menu'),
        ('Student profile', 'Student Profile'),
      ]) {
        await tapVisible(tester, find.text(tile));
        expect(find.text(title), findsOneWidget);
        await systemBack(tester);
        expect(find.text('Welcome to Brew & Bite'), findsOneWidget);
      }
    });

    testWidgets('AppDrawer has a header, at least four tiles and is on '
        'every top-level screen', (tester) async {
      await pumpApp(tester);

      for (final entry in [
        "Today's menu",
        'Join the club',
        'Full menu (list & grid)',
        'Student profile',
        'Home',
      ]) {
        await tapVisible(tester, find.byTooltip('Open navigation menu'));
        expect(find.byType(DrawerHeader), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(Drawer),
            matching: find.byType(ListTile),
          ),
          findsAtLeastNWidgets(4),
        );
        await tapVisible(
          tester,
          find.descendant(of: find.byType(Drawer), matching: find.text(entry)),
        );
      }
      // Drawer navigation always resets to Home → section, so after "Home"
      // there is nothing left to go back to.
      expect(find.text('Welcome to Brew & Bite'), findsOneWidget);
      expect(find.byTooltip('Back'), findsNothing);
    });

    testWidgets('menu screen has working tabs', (tester) async {
      await pumpApp(tester);
      await tapVisible(tester, find.text("Today's menu"));

      expect(find.byType(Tab), findsNWidgets(4));
      expect(find.text('Espresso'), findsOneWidget);

      await openTab(tester, 'Food');
      expect(find.text('Chicken Sandwich'), findsOneWidget);
      expect(find.text('Espresso'), findsNothing);

      await openTab(tester, 'Sweets');
      expect(find.text('Croissant'), findsOneWidget);

      await openTab(tester, 'Favourites');
      expect(find.text('No favourites yet'), findsOneWidget);
    });

    testWidgets('detail screen shows the item passed through the constructor', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapVisible(tester, find.text("Today's menu"));
      await tapVisible(tester, find.text('Karak Tea'));

      expect(find.textContaining('cardamom'), findsOneWidget);
      expect(find.text('5.00 SAR'), findsOneWidget);
      expect(find.text('Hot Drinks'), findsOneWidget);
    });
  });

  group('Returning a result from the detail screen', () {
    Future<void> openLatteAndAskSoldOut(WidgetTester tester) async {
      await pumpApp(tester);
      await tapVisible(tester, find.text("Today's menu"));
      await tapVisible(tester, find.text('Latte'));
      await tapVisible(tester, find.text('Mark as sold out'));
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Mark Latte as sold out?'), findsOneWidget);
    }

    testWidgets('confirming returns true and the list removes the item', (
      tester,
    ) async {
      await openLatteAndAskSoldOut(tester);
      await tapVisible(tester, find.text('Mark sold out'));

      expect(find.text("Today's Menu"), findsOneWidget);
      expect(find.text('Latte'), findsNothing);
      expect(find.text('Latte is sold out for today'), findsOneWidget);

      await tapVisible(tester, find.text('Undo'));
      expect(find.text('Latte'), findsOneWidget);
    });

    testWidgets('cancelling keeps the item and stays on the detail screen', (
      tester,
    ) async {
      await openLatteAndAskSoldOut(tester);
      await tapVisible(tester, find.text('Cancel'));

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Mark as sold out'), findsOneWidget);

      await tapVisible(tester, find.byTooltip('Back'));
      expect(find.text('Latte'), findsOneWidget);
    });
  });

  group('Shared favourites', () {
    testWidgets('favourite on the detail screen shows up in the Favourites '
        'tab and every badge', (tester) async {
      await pumpApp(tester);
      await tapVisible(tester, find.text("Today's menu"));
      await tapVisible(tester, find.text('Latte'));

      await tapVisible(tester, find.text('Add to favourites'));
      expect(find.text('Remove from favourites'), findsOneWidget);
      expect(badgeLabel(tester, find.byType(AppBar), Icons.favorite), '1');

      await tapVisible(tester, find.byTooltip('Back'));
      expect(
        badgeLabel(tester, find.byType(TabBar), Icons.favorite_outline),
        '1',
      );
      await openTab(tester, 'Favourites');
      expect(
        find.descendant(
          of: find.byType(TabBarView),
          matching: find.text('Latte'),
        ),
        findsOneWidget,
      );

      await systemBack(tester);
      expect(find.text('Your favourites (1)'), findsOneWidget);
      expect(find.text('1 saved'), findsOneWidget);
      expect(
        badgeLabel(tester, find.byType(AppBar), Icons.favorite_outline),
        '1',
      );
    });

    testWidgets('hearts in the list toggle without duplicates and the '
        'counter goes back to zero', (tester) async {
      await pumpApp(tester);
      await tapVisible(tester, find.text("Today's menu"));

      await tapVisible(tester, find.byTooltip('Add to favourites'));
      await tapVisible(tester, find.byTooltip('Add to favourites'));
      expect(
        badgeLabel(tester, find.byType(TabBar), Icons.favorite_outline),
        '2',
      );

      await openTab(tester, 'Favourites');
      expect(find.byTooltip('Remove from favourites'), findsNWidgets(2));

      await tapVisible(tester, find.byTooltip('Remove from favourites'));
      await tapVisible(tester, find.byTooltip('Remove from favourites'));
      expect(find.text('No favourites yet'), findsOneWidget);
      expect(
        badgeLabel(tester, find.byType(TabBar), Icons.favorite_outline),
        isNull,
      );
    });

    testWidgets('drawer badge shows the same count', (tester) async {
      await pumpApp(tester);
      await tapVisible(tester, find.text("Today's menu"));
      await tapVisible(tester, find.byTooltip('Add to favourites'));
      await tapVisible(tester, find.byTooltip('Open navigation menu'));

      final drawerBadge = tester.widget<Badge>(
        find.descendant(of: find.byType(Drawer), matching: find.byType(Badge)),
      );
      expect((drawerBadge.label! as Text).data, '1');
    });
  });
}
