import 'package:flutter/material.dart';

import '../models/catalog_item.dart';
import '../widgets/menu_item_widgets.dart';

/// Detail page for one menu item. The item arrives through the constructor.
///
/// It pops with `true` when the user confirms "Mark as sold out", so the
/// menu screen that opened it can remove the item from its list.
class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({
    super.key,
    required this.item,
    required this.favourites,
    required this.onToggleFavourite,
    this.isAvailable = true,
  });

  final CatalogItem item;
  final List<CatalogItem> favourites;
  final ValueChanged<CatalogItem> onToggleFavourite;

  /// False when the item is already sold out (opened from Favourites).
  final bool isAvailable;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  CatalogItem get item => widget.item;

  void _toggleFavourite() {
    widget.onToggleFavourite(item); // the root updates the shared list
    setState(() {}); // this pushed route must redraw itself
  }

  Future<void> _confirmSoldOut() async {
    final colorScheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.remove_shopping_cart_outlined),
        title: Text('Mark ${item.title} as sold out?'),
        content: const Text(
          "It will be removed from today's menu. "
          'You can undo this from the menu screen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Mark sold out'),
          ),
        ],
      ),
    );

    // Return the answer to the menu screen; on Cancel stay on this page.
    if (confirmed == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final colors = categoryColors(colorScheme, item.category);
    final favourites = widget.favourites;
    final isFavourite = favourites.contains(item);

    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
        actions: [
          IconButton(
            tooltip: isFavourite
                ? 'Remove from favourites'
                : 'Add to favourites',
            icon: Badge.count(
              count: favourites.length,
              isLabelVisible: favourites.isNotEmpty,
              child: Icon(isFavourite ? Icons.favorite : Icons.favorite_border),
            ),
            onPressed: _toggleFavourite,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: colors.background.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    alignment: Alignment.center,
                    child: MenuItemIcon(item: item, size: 112),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Expanded lets a long name wrap next to the price.
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              item.subtitle,
                              style: textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      PriceTag(price: item.formattedPrice),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(
                        avatar: Icon(
                          Icons.sell_outlined,
                          color: colors.foreground,
                        ),
                        label: Text(item.category),
                        backgroundColor: colors.background,
                        labelStyle: textTheme.labelLarge?.copyWith(
                          color: colors.foreground,
                        ),
                        side: BorderSide.none,
                      ),
                      if (!widget.isAvailable)
                        Chip(
                          avatar: Icon(
                            Icons.block,
                            color: colorScheme.onErrorContainer,
                          ),
                          label: const Text('Sold out today'),
                          backgroundColor: colorScheme.errorContainer,
                          labelStyle: textTheme.labelLarge?.copyWith(
                            color: colorScheme.onErrorContainer,
                          ),
                          side: BorderSide.none,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(item.description, style: textTheme.bodyLarge),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: _toggleFavourite,
                    icon: Icon(
                      isFavourite ? Icons.favorite : Icons.favorite_border,
                    ),
                    label: Text(
                      isFavourite
                          ? 'Remove from favourites'
                          : 'Add to favourites',
                    ),
                  ),
                  if (widget.isAvailable) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colorScheme.error,
                        side: BorderSide(color: colorScheme.error),
                      ),
                      onPressed: _confirmSoldOut,
                      icon: const Icon(Icons.remove_shopping_cart_outlined),
                      label: const Text('Mark as sold out'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
