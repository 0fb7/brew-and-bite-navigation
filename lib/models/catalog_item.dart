import 'package:flutter/material.dart';

/// Currency label shown next to every price.
const String kCurrency = 'SAR';

/// One product in the café catalog.
class CatalogItem {
  final String title;
  final String subtitle;
  final double price;
  final IconData icon;

  /// Longer text shown on the detail screen.
  final String description;

  /// Menu section used to group and colour-tag items
  /// (the colours come from the theme, see catalog_screen.dart).
  final String category;

  const CatalogItem({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.icon,
    required this.description,
    required this.category,
  });

  /// Price formatted with two decimals, e.g. "8.00".
  String get formattedPrice => price.toStringAsFixed(2);
}

/// The single data source for every menu screen.
const List<CatalogItem> catalogItems = [
  CatalogItem(
    title: 'Espresso',
    subtitle: 'Strong and small',
    price: 8.0,
    icon: Icons.coffee,
    description:
        'A short, intense shot pulled from our house blend, with a thick golden crema.',
    category: 'Hot Drinks',
  ),
  CatalogItem(
    title: 'Latte',
    subtitle: 'Milky coffee',
    price: 12.0,
    icon: Icons.local_cafe,
    description:
        'Espresso topped with plenty of steamed milk and a thin layer of foam.',
    category: 'Hot Drinks',
  ),
  CatalogItem(
    title: 'Karak Tea',
    subtitle: 'Spiced milk tea',
    price: 5.0,
    icon: Icons.emoji_food_beverage,
    description:
        'Black tea simmered with milk, cardamom and a little sugar, the Gulf way.',
    category: 'Hot Drinks',
  ),
  CatalogItem(
    title: 'Chicken Sandwich',
    subtitle: 'Grilled, with salad',
    price: 18.0,
    icon: Icons.lunch_dining,
    description:
        'Grilled chicken breast with lettuce, tomato and garlic sauce in toasted bread.',
    category: 'Meals',
  ),
  CatalogItem(
    title: 'Croissant',
    subtitle: 'Fresh and buttery',
    price: 9.0,
    icon: Icons.bakery_dining,
    description:
        'Baked every morning: flaky layers, crisp outside and soft inside.',
    category: 'Bakery',
  ),
  CatalogItem(
    title: 'Chocolate Cake',
    subtitle: 'One slice',
    price: 14.0,
    icon: Icons.cake,
    description:
        'A rich slice of dark chocolate cake with a smooth ganache topping.',
    category: 'Desserts',
  ),
  CatalogItem(
    title: 'Ice Cream',
    subtitle: 'Two scoops',
    price: 10.0,
    icon: Icons.icecream,
    description: 'Two scoops of creamy vanilla and chocolate, served in a cup.',
    category: 'Desserts',
  ),
  CatalogItem(
    title: 'Noodle Bowl',
    subtitle: 'Hot and spicy',
    price: 22.0,
    icon: Icons.ramen_dining,
    description: 'Wok-fried noodles with vegetables and a hot, spicy sauce.',
    category: 'Meals',
  ),
  CatalogItem(
    title: 'Pizza Slice',
    subtitle: 'Margherita',
    price: 11.0,
    icon: Icons.local_pizza,
    description: 'Thin crust with tomato sauce, mozzarella and fresh basil.',
    category: 'Meals',
  ),
  CatalogItem(
    title: 'Fish Plate',
    subtitle: 'With rice',
    price: 28.0,
    icon: Icons.set_meal,
    description: 'Seasoned grilled fish served on a bed of rice with lemon.',
    category: 'Meals',
  ),
];
