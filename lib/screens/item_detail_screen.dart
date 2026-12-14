import 'package:flutter/material.dart';

import '../models/catalog_item.dart';
import '../models/favourites_model.dart';
import '../widgets/menu_item_widgets.dart';

/// Detail page for one menu item. The item arrives through the constructor.
///
/// It pops with `true` when the user confirms "Mark as sold out", so the
/// menu screen that opened it can remove the item from its list.
class ItemDetailScreen extends StatelessWidget {
  const ItemDetailScreen({
    super.key,
    required this.item,
    this.isAvailable = true,
  });

  final CatalogItem item;

  /// False when the item is already sold out (opened from Favourites).
  final bool isAvailable;

  Future<void> _confirmSoldOut(BuildContext context) async {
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
    if (confirmed == true && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final colors = categoryColors(colorScheme, item.category);
    final favourites = FavouritesScope.of(context);

    // Rebuilds the heart, badge and button as soon as the model changes.
    return ListenableBuilder(
      listenable: favourites,
      builder: (context, _) {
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
                  count: favourites.count,
                  isLabelVisible: favourites.count > 0,
                  child: Icon(
                    isFavourite ? Icons.favorite : Icons.favorite_border,
                  ),
                ),
                onPressed: () => favourites.toggle(item),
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
                          if (!isAvailable)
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
                        onPressed: () => favourites.toggle(item),
                        icon: Icon(
                          isFavourite ? Icons.favorite : Icons.favorite_border,
                        ),
                        label: Text(
                          isFavourite
                              ? 'Remove from favourites'
                              : 'Add to favourites',
                        ),
                      ),
                      if (isAvailable) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colorScheme.error,
                            side: BorderSide(color: colorScheme.error),
                          ),
                          onPressed: () => _confirmSoldOut(context),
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
      },
    );
  }
}
