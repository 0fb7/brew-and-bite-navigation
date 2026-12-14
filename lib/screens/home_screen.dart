import 'package:flutter/material.dart';

import '../models/catalog_item.dart';
import '../models/favourites_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/menu_item_widgets.dart';
import '../widgets/theme_toggle_button.dart';
import 'catalog_screen.dart';
import 'menu_screen.dart';
import 'profile_screen.dart';
import 'registration_screen.dart';

/// First screen of the app: a welcome card, shortcuts to every section and
/// a preview of the user's favourites.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _push(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
  }

  void _openMenu(BuildContext context, MenuTab tab) {
    _push(context, MenuScreen(initialTab: tab));
  }

  @override
  Widget build(BuildContext context) {
    final favourites = FavouritesScope.of(context);

    // Only the parts that show favourites listen to the model.
    return ListenableBuilder(
      listenable: favourites,
      builder: (context, _) {
        final sections = [
          _Section(
            icon: Icons.restaurant_menu,
            title: "Today's menu",
            subtitle: 'Drinks, food & sweets',
            onTap: () => _openMenu(context, MenuTab.drinks),
          ),
          _Section(
            icon: Icons.favorite_outline,
            title: 'Favourites',
            subtitle: '${favourites.count} saved',
            onTap: () => _openMenu(context, MenuTab.favourites),
          ),
          _Section(
            icon: Icons.how_to_reg_outlined,
            title: 'Join the club',
            subtitle: 'Rewards sign-up',
            onTap: () => _push(context, const RegistrationScreen()),
          ),
          _Section(
            icon: Icons.grid_view_outlined,
            title: 'Full menu',
            subtitle: 'List & grid view',
            onTap: () => _push(context, const CatalogScreen()),
          ),
          _Section(
            icon: Icons.person_outline,
            title: 'Student profile',
            subtitle: 'About the developer',
            onTap: () => _push(context, const ProfileScreen()),
          ),
        ];

        return Scaffold(
          appBar: AppBar(
            title: const Text('Brew & Bite'),
            actions: [
              IconButton(
                tooltip: 'Favourites',
                icon: Badge.count(
                  count: favourites.count,
                  isLabelVisible: favourites.count > 0,
                  child: const Icon(Icons.favorite_outline),
                ),
                onPressed: () => _openMenu(context, MenuTab.favourites),
              ),
              const ThemeToggleButton(),
              const SizedBox(width: 8),
            ],
          ),
          drawer: const AppDrawer(current: DrawerDestination.home),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _WelcomeCard(),
                      const SizedBox(height: 24),
                      const _SectionTitle('Explore'),
                      const SizedBox(height: 10),
                      _SectionGrid(sections: sections),
                      const SizedBox(height: 24),
                      _SectionTitle('Your favourites (${favourites.count})'),
                      const SizedBox(height: 10),
                      _FavouritesPreview(
                        favourites: favourites.items,
                        onOpen: () => _openMenu(context, MenuTab.favourites),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          // Expanded wraps the greeting beside the fixed-size icon.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome to Brew & Bite',
                  style: textTheme.titleLarge?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Fresh coffee, warm bakes and a stamp with every order.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.coffee, size: 32, color: colorScheme.onPrimary),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}

/// Data for one shortcut tile on the home screen.
class _Section {
  const _Section({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}

/// Shortcut tiles: two per row on phones, three on wider screens.
class _SectionGrid extends StatelessWidget {
  const _SectionGrid({required this.sections});

  final List<_Section> sections;

  static const double _spacing = 12;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 560 ? 3 : 2;
        final tileWidth =
            (constraints.maxWidth - _spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: _spacing,
          runSpacing: _spacing,
          children: [
            for (final section in sections)
              SizedBox(
                width: tileWidth,
                child: _SectionTile(section: section),
              ),
          ],
        );
      },
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({required this.section});

  final _Section section;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: section.onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  section.icon,
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                section.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                section.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Favourite items as chips, or a hint when there are none yet.
class _FavouritesPreview extends StatelessWidget {
  const _FavouritesPreview({required this.favourites, required this.onOpen});

  final List<CatalogItem> favourites;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    if (favourites.isEmpty) {
      return Card(
        child: ListTile(
          leading: Icon(Icons.favorite_border, color: colorScheme.primary),
          title: const Text('Nothing saved yet'),
          subtitle: const Text('Open the menu and tap a heart.'),
          trailing: const Icon(Icons.chevron_right),
          onTap: onOpen,
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in favourites)
          ActionChip(
            avatar: MenuItemIcon(item: item, size: 24),
            label: Text(item.title),
            onPressed: onOpen,
          ),
      ],
    );
  }
}
