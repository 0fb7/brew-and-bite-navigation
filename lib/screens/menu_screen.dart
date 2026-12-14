import 'package:flutter/material.dart';

import '../models/catalog_item.dart';
import '../widgets/app_drawer.dart';
import '../widgets/menu_item_widgets.dart';
import '../widgets/theme_toggle_button.dart';
import 'item_detail_screen.dart';

/// The tabs of the menu screen, in TabBar order.
enum MenuTab { drinks, food, sweets, favourites }

/// Today's menu split into tabs, plus a Favourites tab.
///
/// The menu list lives in this screen's state: marking an item as sold out
/// on the detail screen returns `true`, and this screen removes the item.
/// The favourites are lifted state owned by the app root. Pushed routes
/// are not rebuilt by the root's setState, so this screen also refreshes
/// itself after a toggle and after the detail screen closes.
class MenuScreen extends StatefulWidget {
  const MenuScreen({
    super.key,
    required this.favourites,
    required this.onToggleFavourite,
    this.initialTab = MenuTab.drinks,
  });

  final List<CatalogItem> favourites;
  final ValueChanged<CatalogItem> onToggleFavourite;
  final MenuTab initialTab;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  /// Items still available today (sold-out items are removed from here).
  final List<CatalogItem> _todaysMenu = List.of(catalogItems);

  List<CatalogItem> _inCategories(Set<String> categories) => [
    for (final item in _todaysMenu)
      if (categories.contains(item.category)) item,
  ];

  void _toggleFavourite(CatalogItem item) {
    widget.onToggleFavourite(item); // the root updates the shared list
    setState(() {}); // redraw this route with the new list
  }

  /// Opens the detail screen and waits for its result:
  /// `true` means the item was marked as sold out.
  Future<void> _openDetails(CatalogItem item) async {
    final soldOut = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ItemDetailScreen(
          item: item,
          favourites: widget.favourites,
          onToggleFavourite: _toggleFavourite,
          isAvailable: _todaysMenu.contains(item),
        ),
      ),
    );

    if (!mounted) return;
    // null (back button) or false (cancelled) leave the menu unchanged,
    // but favourites may have changed on the detail screen.
    if (soldOut != true) {
      setState(() {});
      return;
    }

    final index = _todaysMenu.indexOf(item);
    setState(() => _todaysMenu.removeAt(index));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.title} is sold out for today'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => setState(() => _todaysMenu.insert(index, item)),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final favouriteCount = widget.favourites.length;

    return DefaultTabController(
      length: MenuTab.values.length,
      initialIndex: widget.initialTab.index,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Today's Menu"),
          actions: const [ThemeToggleButton(), SizedBox(width: 8)],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              const Tab(icon: Icon(Icons.coffee_outlined), text: 'Drinks'),
              const Tab(icon: Icon(Icons.lunch_dining_outlined), text: 'Food'),
              const Tab(icon: Icon(Icons.cake_outlined), text: 'Sweets'),
              Tab(
                icon: Badge.count(
                  count: favouriteCount,
                  isLabelVisible: favouriteCount > 0,
                  child: const Icon(Icons.favorite_outline),
                ),
                text: 'Favourites',
              ),
            ],
          ),
        ),
        drawer: AppDrawer(
          current: widget.initialTab == MenuTab.favourites
              ? DrawerDestination.favourites
              : DrawerDestination.menu,
          favourites: widget.favourites,
          onToggleFavourite: _toggleFavourite,
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              _MenuList(
                items: _inCategories({'Hot Drinks'}),
                favourites: widget.favourites,
                onToggleFavourite: _toggleFavourite,
                onOpen: _openDetails,
              ),
              _MenuList(
                items: _inCategories({'Meals'}),
                favourites: widget.favourites,
                onToggleFavourite: _toggleFavourite,
                onOpen: _openDetails,
              ),
              _MenuList(
                items: _inCategories({'Bakery', 'Desserts'}),
                favourites: widget.favourites,
                onToggleFavourite: _toggleFavourite,
                onOpen: _openDetails,
              ),
              _MenuList(
                items: widget.favourites,
                favourites: widget.favourites,
                onToggleFavourite: _toggleFavourite,
                onOpen: _openDetails,
                soldOutItems: [
                  for (final item in widget.favourites)
                    if (!_todaysMenu.contains(item)) item,
                ],
                emptyState: const _EmptyState(
                  icon: Icons.favorite_border,
                  title: 'No favourites yet',
                  message:
                      'Tap the heart on any drink or dish to keep it here.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One tab's list of items: Card + ListTile, with a favourite button.
class _MenuList extends StatelessWidget {
  const _MenuList({
    required this.items,
    required this.favourites,
    required this.onToggleFavourite,
    required this.onOpen,
    this.soldOutItems = const [],
    this.emptyState = const _EmptyState(
      icon: Icons.no_food_outlined,
      title: 'All sold out',
      message: 'Everything in this section is sold out for today.',
    ),
  });

  final List<CatalogItem> items;
  final List<CatalogItem> favourites;
  final ValueChanged<CatalogItem> onToggleFavourite;
  final ValueChanged<CatalogItem> onOpen;
  final List<CatalogItem> soldOutItems;
  final Widget emptyState;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return emptyState;

    final colorScheme = Theme.of(context).colorScheme;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final isFavourite = favourites.contains(item);
        final isSoldOut = soldOutItems.contains(item);

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
              leading: MenuItemIcon(item: item, size: 48),
              title: Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                isSoldOut
                    ? 'Sold out today'
                    : '${item.formattedPrice} $kCurrency · ${item.subtitle}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: isSoldOut
                    ? Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: colorScheme.error)
                    : null,
              ),
              trailing: IconButton(
                tooltip: isFavourite
                    ? 'Remove from favourites'
                    : 'Add to favourites',
                icon: Icon(
                  isFavourite ? Icons.favorite : Icons.favorite_border,
                  color: isFavourite ? colorScheme.primary : null,
                ),
                onPressed: () => onToggleFavourite(item),
              ),
              onTap: () => onOpen(item),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 36,
                color: colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
