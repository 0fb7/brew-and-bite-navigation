# Brew & Bite — Assignment 3: Navigation and State

**Student:** Fares Salem Basaleh · **Course:** Mobile Application Development · **Section:** 250

## Project Overview

Brew & Bite is a small café app. Assignment 1 built the student profile and the menu catalog (list and grid). Assignment 2 added light and dark themes, the Poppins font and the rewards-club registration form.

Assignment 3 turns these screens into one connected app:

- a **Home** screen that links to every section
- a reusable **navigation drawer** on every top-level screen
- **Today's Menu** with tabs (Drinks, Food, Sweets, Favourites)
- an **item detail** screen with a confirmation dialog that sends a result back to the list
- **Favourites** shared across screens. It was built twice: first with lifted state, then with `ChangeNotifier`.

## Features

**From Assignments 1 and 2**
- Student profile and the full menu as a list and a grid (`Full menu (list & grid)`).
- Light/dark themes from one seed colour with a manual toggle, plus the Poppins font.
- Registration form with validation, a summary dialog and swipe-to-delete.

**Navigation (Assignment 3)**
- `Navigator.push` with `MaterialPageRoute` and `Navigator.pop` for every route. No named routes are used.
- `AppDrawer` (`lib/widgets/app_drawer.dart`) has a `DrawerHeader` and six `ListTile`s: Home, Today's menu, Favourites, Full menu, Join the club and Student profile. Every top-level screen uses it, and the current screen is highlighted. Opening a section from the drawer first returns to Home, so the back stack is always *Home → section*.
- `MenuScreen` uses `DefaultTabController`, `TabBar` and `TabBarView` with four tabs.
- Tapping an item opens `ItemDetailScreen(item: …)`. The `CatalogItem` object is passed through the constructor.
- **Returned result:** on the detail screen, *Mark as sold out* opens an `AlertDialog` through `showDialog<bool>`. *Cancel* returns `false` and the user stays on the page. *Mark sold out* returns `true`, and the detail screen pops with `true`. The menu awaits `Navigator.push<bool>` and removes the item from today's list when the result is `true`. A SnackBar then offers *Undo*.

**Shared state: Favourites**
- Tap a heart on the menu, or *Add to favourites* on the detail screen.
- The count updates immediately on the badges in the Home app bar, the Favourites tab, the drawer tile and the detail screen. It also updates on Home's "Favourites · n saved" tile and the "Your favourites (n)" preview.
- The Favourites tab lists the saved items. Saved items that are sold out are marked "Sold out today".

## Navigation Map

```mermaid
flowchart TD
    Home[Home] -->|push| Menu["Today's Menu<br/>tabs: Drinks · Food · Sweets · Favourites"]
    Home -->|push| Catalog["Full Menu<br/>list & grid"]
    Home -->|push| Join[Join the Club form]
    Home -->|push| Profile[Student Profile]
    Menu -->|"push&lt;bool&gt;(item)"| Detail[Item Detail]
    Detail -->|"showDialog&lt;bool&gt;"| Dialog{Mark as sold out?}
    Dialog -->|false| Detail
    Dialog -->|true| PopTrue["pop(true)"]
    PopTrue -->|result| Menu
    Drawer[[AppDrawer on every top-level screen]] -.-> Home
    Drawer -.-> Menu
    Drawer -.-> Catalog
    Drawer -.-> Join
    Drawer -.-> Profile
```

## State Management: Version 1 vs Version 2

The same feature (favourites) was implemented twice. Each version is a separate commit with its own Git tag.

| | **v1: lifted state** (`a3-lifted-state`) | **v2: ChangeNotifier** (`a3-changenotifier`) |
|---|---|---|
| Who owns the list | `_BrewAndBiteAppState` (the app root) | `FavouritesModel extends ChangeNotifier`, created and disposed by the app root |
| How screens get it | Constructor parameters `favourites` + `onToggleFavourite`, passed down through every screen and the drawer | `FavouritesScope.of(context)` (a small `InheritedWidget` above `MaterialApp`) |
| How a change is made | Callback up to the root, which calls `setState` | `model.toggle(item)` → `notifyListeners()` |
| How screens redraw | Pushed routes are separate from the root's widget tree, so the menu, detail and home screens call `setState` themselves after a toggle or when a pushed route returns | `ListenableBuilder(listenable: model)` around the parts that show favourites, on any route |
| Constructors | Every screen and the drawer take two extra parameters | `MenuScreen(initialTab:)`, `ItemDetailScreen(item:, isAvailable:)`, other screens take none |

**Why change it.** In v1 every screen had to carry the favourites list and callback, even screens that only pass them on to the drawer. Each pushed route also had to remember to refresh itself, which is easy to forget. In v2 one model is the single source of truth. Any widget can listen to it, and every badge updates the moment `notifyListeners()` runs, with no manual refreshes. UI-only values (the selected tab and today's sold-out list) stay in the widgets' own state, not in the model.

Files changed by the refactor: `lib/main.dart`, `lib/models/favourites_model.dart` (new), `lib/widgets/app_drawer.dart`, and all screens in `lib/screens/`. The widget tests did not change between the two versions, and both versions pass them.

## Git Tags

| Tag | Commit message |
|---|---|
| `a3-lifted-state` | feat: implement assignment 3 navigation and lifted state |
| `a3-changenotifier` | refactor: migrate assignment 3 shared state to ChangeNotifier |

```bash
git checkout a3-lifted-state     # version 1
git checkout a3-changenotifier   # version 2
git checkout main                # latest
```

## Screenshots

Captured from the running app (release web build of version 2, 390 × 844 phone viewport, light theme). Two drinks were added to favourites first.

| Home | Drawer | Tabs |
|---|---|---|
| ![Home](screenshots/a3_home.png) | ![Drawer](screenshots/a3_drawer.png) | ![Tabs](screenshots/a3_tabs.png) |

| Detail screen | Confirmation dialog | Result: item removed + Undo |
|---|---|---|
| ![Detail](screenshots/a3_detail.png) | ![Dialog](screenshots/a3_dialog.png) | ![Sold out](screenshots/a3_sold_out.png) |

| Favourites tab |
|---|
| ![Favourites tab](screenshots/a3_favourites_tab.png) |

Screenshots from Assignment 2 (themes and the form) are kept in `screenshots/` (`light_*`, `dark_*`, `form_*`).

## Getting Started

```bash
flutter pub get
flutter run          # emulator, device or Chrome
flutter test         # unit + widget tests
flutter analyze
```

Requirements: Flutter 3.38+ (Dart `^3.10.7`). No third-party packages are used.

## Project Structure

```
lib/
  main.dart                       app root: owns and disposes FavouritesModel, theme mode
  models/
    catalog_item.dart             menu data (single source for every menu screen)
    favourites_model.dart         FavouritesModel (ChangeNotifier) + FavouritesScope
    registration.dart             form data
  screens/
    home_screen.dart              Home: shortcuts + favourites preview
    menu_screen.dart              Today's Menu: TabBar / TabBarView, awaits the detail result
    item_detail_screen.dart       detail + sold-out AlertDialog
    catalog_screen.dart           full menu, list & grid (Assignment 1)
    registration_screen.dart      club form (Assignment 2)
    profile_screen.dart           student profile (Assignment 1)
  widgets/
    app_drawer.dart               reusable drawer
    menu_item_widgets.dart        shared icon / price / category colours
    theme_toggle_button.dart
  theme/                          light & dark ThemeData, theme controller
test/
  navigation_and_state_test.dart  navigation, drawer, tabs, dialog result, shared favourites
  favourites_model_test.dart      ChangeNotifier unit tests
  registration_test.dart, widget_test.dart
```
