import 'package:flutter_assignment/models/catalog_item.dart';
import 'package:flutter_assignment/models/favourites_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final latte = catalogItems[1];
  final croissant = catalogItems[4];

  test('add, toggle and remove notify listeners and keep a correct count', () {
    final model = FavouritesModel();
    var notifications = 0;
    model.addListener(() => notifications++);

    model.add(latte);
    model.add(latte); // duplicate is ignored
    expect(model.count, 1);
    expect(notifications, 1);

    model.toggle(croissant);
    expect(model.contains(croissant), isTrue);
    expect(model.count, 2);

    model.toggle(latte);
    model.remove(latte); // already gone: no extra notification
    expect(model.items, [croissant]);
    expect(notifications, 3);

    model.dispose();
  });

  test('items cannot be changed from outside the model', () {
    final model = FavouritesModel()..add(latte);
    expect(() => model.items.add(croissant), throwsUnsupportedError);
    model.dispose();
  });
}
