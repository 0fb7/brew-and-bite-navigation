import 'package:flutter/material.dart';

import '../models/catalog_item.dart';
import '../widgets/theme_toggle_button.dart';

/// The two ways the same catalog data can be presented.
enum CatalogView { list, grid }

/// Background and foreground colour for a menu category, taken from the
/// theme's colour scheme so they adapt to light and dark mode.
({Color background, Color foreground}) categoryColors(
  ColorScheme colorScheme,
  String category,
) {
  return switch (category) {
    'Hot Drinks' => (
      background: colorScheme.primaryContainer,
      foreground: colorScheme.onPrimaryContainer,
    ),
    'Meals' => (
      background: colorScheme.secondaryContainer,
      foreground: colorScheme.onSecondaryContainer,
    ),
    _ => (
      background: colorScheme.tertiaryContainer,
      foreground: colorScheme.onTertiaryContainer,
    ),
  };
}

/// Screen 2 — café catalog shown as a list or as a grid.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, this.items = catalogItems});

  /// Data source shared by both views.
  final List<CatalogItem> items;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  CatalogView _view = CatalogView.list;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Brew & Bite Menu'),
        actions: const [ThemeToggleButton(), SizedBox(width: 8)],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CatalogHeader(
              itemCount: widget.items.length,
              view: _view,
              onViewChanged: (view) => setState(() => _view = view),
            ),
            // Expanded hands the list/grid the remaining *bounded* height of
            // the Column. Without it a scrollable inside a Column receives
            // unbounded height and Flutter throws a layout error.
            Expanded(
              child: _view == CatalogView.list
                  ? _CatalogList(items: widget.items)
                  : _CatalogGrid(items: widget.items),
            ),
          ],
        ),
      ),
    );
  }
}

/// Title, item count and the List/Grid toggle.
class _CatalogHeader extends StatelessWidget {
  const _CatalogHeader({
    required this.itemCount,
    required this.view,
    required this.onViewChanged,
  });

  final int itemCount;
  final CatalogView view;
  final ValueChanged<CatalogView> onViewChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Row(
        children: [
          // Expanded lets the title take only the width the toggle leaves
          // free, so on narrow phones the text ellipsizes instead of
          // overflowing the Row.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Today's menu",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '$itemCount items · prices in $kCurrency',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SegmentedButton<CatalogView>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: CatalogView.list,
                icon: Icon(Icons.view_agenda_outlined),
                label: Text('List'),
                tooltip: 'List view',
              ),
              ButtonSegment(
                value: CatalogView.grid,
                icon: Icon(Icons.grid_view_rounded),
                label: Text('Grid'),
                tooltip: 'Grid view',
              ),
            ],
            selected: {view},
            onSelectionChanged: (selection) => onViewChanged(selection.first),
          ),
        ],
      ),
    );
  }
}

/// List presentation: ListView.builder + Card + ListTile.
class _CatalogList extends StatelessWidget {
  const _CatalogList({required this.items});

  final List<CatalogItem> items;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 6,
              ),
              leading: _ItemIcon(item: item, size: 48),
              title: Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                item.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: _PriceTag(price: item.formattedPrice),
            ),
          ),
        );
      },
    );
  }
}

/// Grid presentation: GridView.count with a column count that adapts
/// to the available width.
class _CatalogGrid extends StatelessWidget {
  const _CatalogGrid({required this.items});

  final List<CatalogItem> items;

  static const double _padding = 16;
  static const double _spacing = 12;
  static const double _targetTileWidth = 190;
  static const double _tileHeight = 214;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final usableWidth = constraints.maxWidth - _padding * 2;
        // 2 columns on phones, more on wider screens.
        final columns = (usableWidth / _targetTileWidth).floor().clamp(2, 6);
        final tileWidth = (usableWidth - _spacing * (columns - 1)) / columns;

        return GridView.count(
          crossAxisCount: columns,
          // Fixed tile height keeps cards readable at every width.
          childAspectRatio: tileWidth / _tileHeight,
          padding: const EdgeInsets.fromLTRB(_padding, 0, _padding, 24),
          mainAxisSpacing: _spacing,
          crossAxisSpacing: _spacing,
          children: [for (final item in items) _GridCard(item: item)],
        );
      },
    );
  }
}

class _GridCard extends StatelessWidget {
  const _GridCard({required this.item});

  final CatalogItem item;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final colors = categoryColors(colorScheme, item.category);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Expanded makes the tinted icon area absorb whatever height the
          // text below does not need, so every tile fills its grid cell
          // exactly with no overflow.
          Expanded(
            child: Container(
              width: double.infinity,
              color: colors.background.withValues(alpha: 0.45),
              alignment: Alignment.center,
              child: _ItemIcon(item: item, size: 60),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  item.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _CategoryDot(category: item.category)),
                    const SizedBox(width: 6),
                    _PriceTag(price: item.formattedPrice, compact: true),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Rounded, category-tinted square holding the product icon.
class _ItemIcon extends StatelessWidget {
  const _ItemIcon({required this.item, required this.size});

  final CatalogItem item;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = categoryColors(Theme.of(context).colorScheme, item.category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(item.icon, color: colors.foreground, size: size * 0.5),
    );
  }
}

class _PriceTag extends StatelessWidget {
  const _PriceTag({required this.price, this.compact = false});

  final String price;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        compact ? price : '$price $kCurrency',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: colorScheme.onPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Small coloured dot + category name.
class _CategoryDot extends StatelessWidget {
  const _CategoryDot({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = categoryColors(colorScheme, category);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: colors.foreground,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        // Flexible lets the category name shrink and ellipsize when the
        // price tag needs the room on narrow grid tiles.
        Flexible(
          child: Text(
            category,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
