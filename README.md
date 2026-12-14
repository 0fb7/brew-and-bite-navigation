# Brew & Bite — Assignment 2: Styling, Input and Forms

**Student:** Fares Salem Basaleh · **Course:** Mobile Application Development · **Section:** 250
**Learning outcomes:** CLO2, CLO3, CLO4

## Project Overview

This builds on the Assignment 1 app (student profile + café catalog). Assignment 2 adds:

- a light and a dark theme, generated from one caramel seed colour, that follow the device by default
- a manual theme toggle
- the **Poppins** font, applied once through the theme's text theme
- a **registration form** for the café's rewards club, with validation, a summary dialog and swipe-to-delete for submitted members

The three screens are connected by a bottom `NavigationBar`: **Profile**, **Menu** and **Join**.

## Features

**Theming (Part 1)**
- `ThemeData` for light and dark, both built with `ColorScheme.fromSeed(seedColor: …)`; `MaterialApp.themeMode` starts as `ThemeMode.system`.
- A sun/moon `IconButton` in every app bar switches the theme instantly. After a manual choice, an "auto" button returns to the system setting.
- Poppins (4 weights) is declared in `pubspec.yaml` and applied through `textTheme.apply(fontFamily: 'Poppins')`.
- All screens read colours from `Theme.of(context).colorScheme` and text styles from `Theme.of(context).textTheme`. There are no hard-coded colours in screen widgets; fixed values exist only in `lib/theme/app_theme.dart`.
- Buttons, inputs, cards, the segmented button, SnackBars and dialogs are styled once in the theme (`styleFrom` / component themes).

**Registration form (Part 2)**
- `Form` with `GlobalKey<FormState>`.
- Fields:
  - **Full name**: required, at least 3 characters (trimmed).
  - **Email**: `TextInputType.emailAddress`, checked with a regular expression.
  - **Password**: `obscureText`, at least 8 characters, with a show/hide button.
  - **Mobile number**: digits only (`FilteringTextInputFormatter.digitsOnly`), 10 digits starting with `05`.
  - **Country**: `DropdownButtonFormField`, required.
  - **Terms**: a `Checkbox` inside a `FormField<bool>`; it must be ticked.
  - **Coffee experience level**: a `Slider` from 1 to 5 with `divisions` and a `label` (Beginner → Barista).
- **Submit** runs `_formKey.currentState!.validate()`. The first failed submit switches `autovalidateMode` to `onUserInteraction`, so fields re-validate as the user types. No errors are shown before that.
- On success, the app calls `save()`, shows a `SnackBar` via `ScaffoldMessenger` and an `AlertDialog` summarising the values. The password is shown only as `••••••••`.
- **Reset** clears every field, the dropdown, the checkbox, the slider, the password visibility and all errors, and turns automatic validation off again.
- **Gesture**: submitted members appear in a list where each card is a `Dismissible`. Swipe to remove it, with **Undo** in the SnackBar.

## Technologies

- Flutter (Material 3) and Dart, SDK `^3.10.7`
- Poppins font (SIL Open Font License, `assets/fonts/OFL.txt`)
- `flutter_test` for unit and widget tests

No third-party packages are used.

## Getting Started

```bash
flutter pub get
flutter run                      # emulator, device or Chrome
flutter test                     # unit + widget tests
dart run bin/dart_problems.dart  # Assignment 1, Part 1 console output
```

## Screenshots

Captured from the running app (release web build, 390 × 844 phone viewport). Dark mode screenshots were captured with the system set to dark, so the app is following `ThemeMode.system`.

| Light — Profile | Light — Menu | Light — Registration |
|---|---|---|
| <img src="screenshots/light_profile.png" width="230"> | <img src="screenshots/light_catalog.png" width="230"> | <img src="screenshots/light_register.png" width="230"> |

| Dark — Profile | Dark — Menu | Dark — Registration |
|---|---|---|
| <img src="screenshots/dark_profile.png" width="230"> | <img src="screenshots/dark_catalog.png" width="230"> | <img src="screenshots/dark_register.png" width="230"> |

| Validation errors (light) | Validation errors (dark) | Successful submit |
|---|---|---|
| <img src="screenshots/form_validation_errors_light.png" width="230"> | <img src="screenshots/form_validation_errors_dark.png" width="230"> | <img src="screenshots/form_success_dialog.png" width="230"> |

## Project Structure

```text
lib/
├── main.dart                        # MaterialApp: light/dark themes, themeMode
├── theme/
│   ├── app_theme.dart               # ColorScheme.fromSeed, Poppins textTheme, component themes
│   └── theme_controller.dart        # ValueNotifier<ThemeMode> + toggle
├── widgets/theme_toggle_button.dart # Sun/moon button used in every AppBar
├── models/
│   ├── catalog_item.dart            # A1 catalog data (10 items)
│   └── registration.dart            # Submitted registration + experience levels
└── screens/
    ├── home_shell.dart              # NavigationBar + IndexedStack
    ├── profile_screen.dart          # A1 Screen 1 (restyled)
    ├── catalog_screen.dart          # A1 Screen 2 (restyled)
    └── registration_screen.dart     # A2 registration form
assets/fonts/                        # Poppins TTF files + licence
assets/images/avatar.png             # Profile picture
bin/dart_problems.dart               # A1 Part 1
test/                                # Dart, theme, screen and form tests
screenshots/                         # README screenshots
```

## Assignment Requirements

**Part 1: Theme the A1 app (3 marks)**
- [x] Light and dark `ThemeData` with `ColorScheme.fromSeed`, `themeMode: ThemeMode.system`
- [x] Theme toggle (`IconButton`) for manual light/dark switching
- [x] Custom font in `pubspec.yaml`, applied through the text theme
- [x] A1 screens use only `colorScheme` and `textTheme`, with no hard-coded colours

**Part 2: Registration form (5 marks)**
- [x] `Form` + `GlobalKey<FormState>`
- [x] Full name, email (pattern), password (obscure + toggle), digits-only mobile, country dropdown, terms `FormField<bool>`, slider with divisions and label
- [x] `validate()` on Submit with clear messages under each field
- [x] `save()` + `SnackBar` + `AlertDialog` summary on success
- [x] Reset button clears the form
- [x] `autovalidateMode` turns on after the first failed submit
- [x] Gesture: swipe-to-delete (`Dismissible`) list of submitted registrations
- [x] Modern buttons (`FilledButton`, `OutlinedButton`, `TextButton`) styled through `styleFrom` in the theme
