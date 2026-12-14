import 'package:flutter/material.dart';
import 'package:flutter_assignment/main.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> openForm(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    const AssignmentApp(initialScreen: AppScreen.register),
  );
  await tester.pumpAndSettle();
}

Finder field(String label) =>
    find.widgetWithText(TextFormField, label).hitTestable();

Future<void> fillValidForm(WidgetTester tester) async {
  await tester.enterText(field('Full name'), 'Fares Basaleh');
  await tester.enterText(field('Email'), 'fares@example.com');
  await tester.enterText(field('Password'), 'coffee123');
  await tester.enterText(field('Mobile number'), '0557405199');

  await tester.tap(find.text('Country').hitTestable());
  await tester.pumpAndSettle();
  await tester.tap(find.text('Saudi Arabia').last);
  await tester.pumpAndSettle();

  await tester.tap(find.byType(Checkbox).hitTestable());
  await tester.pump();
}

Future<void> submit(WidgetTester tester) async {
  await tester.tap(find.text('Submit').hitTestable());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('no errors are shown before the first submit', (tester) async {
    await openForm(tester);
    await tester.enterText(field('Full name'), 'Fa');
    await tester.pump();

    expect(find.text('Name must be at least 3 characters.'), findsNothing);
  });

  testWidgets('empty submit shows an error under every required field', (
    tester,
  ) async {
    await openForm(tester);
    await submit(tester);

    expect(find.text('Please enter your full name.'), findsOneWidget);
    expect(find.text('Please enter your email.'), findsOneWidget);
    expect(find.text('Please create a password.'), findsOneWidget);
    expect(find.text('Please enter your mobile number.'), findsOneWidget);
    expect(find.text('Please choose a country.'), findsOneWidget);
    expect(find.text('You need to accept the terms to join.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('after a failed submit, fields re-validate while typing', (
    tester,
  ) async {
    await openForm(tester);
    await submit(tester);

    await tester.enterText(field('Full name'), 'Fa');
    await tester.pump();
    expect(find.text('Name must be at least 3 characters.'), findsOneWidget);

    await tester.enterText(field('Full name'), 'Fares');
    await tester.pump();
    expect(find.text('Name must be at least 3 characters.'), findsNothing);

    await tester.enterText(field('Email'), 'fares@');
    await tester.pump();
    expect(
      find.text('Enter a valid email, e.g. name@example.com.'),
      findsOneWidget,
    );

    await tester.enterText(field('Password'), 'short');
    await tester.pump();
    expect(
      find.text('Password must be at least 8 characters.'),
      findsOneWidget,
    );
  });

  testWidgets('mobile field accepts digits only', (tester) async {
    await openForm(tester);
    await tester.enterText(field('Mobile number'), '05ab-57 40x5199');
    await tester.pump();

    final input = tester.widget<EditableText>(
      find.descendant(
        of: field('Mobile number'),
        matching: find.byType(EditableText),
      ),
    );
    expect(input.controller.text, '0557405199');
  });

  testWidgets('password visibility can be toggled', (tester) async {
    await openForm(tester);
    EditableText passwordInput() => tester.widget<EditableText>(
      find.descendant(
        of: field('Password'),
        matching: find.byType(EditableText),
      ),
    );

    expect(passwordInput().obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(passwordInput().obscureText, isFalse);
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(passwordInput().obscureText, isTrue);
  });

  testWidgets(
    'valid submit shows a SnackBar and a summary without the password',
    (tester) async {
      await openForm(tester);
      await fillValidForm(tester);
      await submit(tester);

      expect(find.text('Welcome to Brew & Bite, Fares!'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
      final dialog = find.byType(AlertDialog);
      expect(
        find.descendant(of: dialog, matching: find.text('Fares Basaleh')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('0557405199')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('3 · Regular')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('coffee123')),
        findsNothing,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('•••••••• (hidden)')),
        findsOneWidget,
      );
    },
  );

  testWidgets('reset clears the fields, errors and slider', (tester) async {
    await openForm(tester);
    await submit(tester); // fail first, so errors are visible
    await tester.enterText(field('Full name'), 'Fares');
    await tester.drag(find.byType(Slider), const Offset(300, 0));
    await tester.pump();
    expect(find.text('5 · Barista'), findsWidgets);

    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    expect(find.text('Fares'), findsNothing);
    expect(find.text('Please enter your email.'), findsNothing);
    expect(find.text('3 · Regular'), findsWidgets);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
  });

  testWidgets('a submitted member can be swiped away', (tester) async {
    await openForm(tester);
    await fillValidForm(tester);
    await submit(tester);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text('New members (1)'), findsOneWidget);
    await tester.drag(find.byKey(const ValueKey(1)), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey(1)), findsNothing);
    expect(find.text('New members (1)'), findsNothing);
    expect(find.text('Fares Basaleh removed'), findsOneWidget);
  });
}
