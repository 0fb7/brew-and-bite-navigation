import 'dart:collection';

import 'package:flutter/widgets.dart';

import 'catalog_item.dart';

/// Shared favourites list.
///
/// Every change goes through a method here and ends with notifyListeners(),
/// so every ListenableBuilder that listens to this model redraws at once,
/// on whichever route it is.
class FavouritesModel extends ChangeNotifier {
  final List<CatalogItem> _items = [];

  /// Read-only view: widgets cannot change the list directly.
  UnmodifiableListView<CatalogItem> get items => UnmodifiableListView(_items);

  int get count => _items.length;

  bool contains(CatalogItem item) => _items.contains(item);

  void add(CatalogItem item) {
    if (contains(item)) return; // no duplicates
    _items.add(item);
    notifyListeners();
  }

  void remove(CatalogItem item) {
    if (_items.remove(item)) notifyListeners();
  }

  void toggle(CatalogItem item) => contains(item) ? remove(item) : add(item);
}

/// Makes one [FavouritesModel] available to every screen below it, so
/// screens call `FavouritesScope.of(context)` instead of receiving the list
/// and callbacks through their constructors.
class FavouritesScope extends InheritedWidget {
  const FavouritesScope({super.key, required this.model, required super.child});

  final FavouritesModel model;

  static FavouritesModel of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<FavouritesScope>();
    assert(scope != null, 'No FavouritesScope above this widget');
    return scope!.model;
  }

  // The model object never changes; its listeners handle the updates.
  @override
  bool updateShouldNotify(FavouritesScope oldWidget) =>
      model != oldWidget.model;
}
