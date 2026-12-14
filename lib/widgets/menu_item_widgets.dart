import 'package:flutter/material.dart';

import '../models/catalog_item.dart';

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

/// Rounded, category-tinted square holding the product icon.
class MenuItemIcon extends StatelessWidget {
  const MenuItemIcon({super.key, required this.item, required this.size});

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

/// Small pill showing a price.
class PriceTag extends StatelessWidget {
  const PriceTag({super.key, required this.price, this.compact = false});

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
