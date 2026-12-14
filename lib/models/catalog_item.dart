import 'package:flutter/material.dart';

/// Currency label shown next to every price.
const String kCurrency = 'SAR';

/// One product in the café catalog.
class CatalogItem {
  final String title;
  final String subtitle;
  final double price;
  final IconData icon;

  /// Menu section used to group and colour-tag items
  /// (the colours come from the theme, see catalog_screen.dart).
  final String category;

  const CatalogItem({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.icon,
    required this.category,
  });

  /// Price formatted with two decimals, e.g. "8.00".
  String get formattedPrice => price.toStringAsFixed(2);
}

/// The single data source used by both the list and the grid views.
const List<CatalogItem> catalogItems = [
  CatalogItem(
    title: 'Espresso',
    subtitle: 'Strong and small',
    price: 8.0,
    icon: Icons.coffee,
    category: 'Hot Drinks',
  ),
  CatalogItem(
    title: 'Latte',
    subtitle: 'Milky coffee',
    price: 12.0,
    icon: Icons.local_cafe,
    category: 'Hot Drinks',
  ),
  CatalogItem(
    title: 'Karak Tea',
    subtitle: 'Spiced milk tea',
    price: 5.0,
    icon: Icons.emoji_food_beverage,
    category: 'Hot Drinks',
  ),
  CatalogItem(
    title: 'Chicken Sandwich',
    subtitle: 'Grilled, with salad',
    price: 18.0,
    icon: Icons.lunch_dining,
    category: 'Meals',
  ),
  CatalogItem(
    title: 'Croissant',
    subtitle: 'Fresh and buttery',
    price: 9.0,
    icon: Icons.bakery_dining,
    category: 'Bakery',
  ),
  CatalogItem(
    title: 'Chocolate Cake',
    subtitle: 'One slice',
    price: 14.0,
    icon: Icons.cake,
    category: 'Desserts',
  ),
  CatalogItem(
    title: 'Ice Cream',
    subtitle: 'Two scoops',
    price: 10.0,
    icon: Icons.icecream,
    category: 'Desserts',
  ),
  CatalogItem(
    title: 'Noodle Bowl',
    subtitle: 'Hot and spicy',
    price: 22.0,
    icon: Icons.ramen_dining,
    category: 'Meals',
  ),
  CatalogItem(
    title: 'Pizza Slice',
    subtitle: 'Margherita',
    price: 11.0,
    icon: Icons.local_pizza,
    category: 'Meals',
  ),
  CatalogItem(
    title: 'Fish Plate',
    subtitle: 'With rice',
    price: 28.0,
    icon: Icons.set_meal,
    category: 'Meals',
  ),
];
