// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:e_commerce/features/data/models/product.dart';

void main() {
  test('Product can be created from FakeStore JSON', () {
    final product = Product.fromJson({
      'id': 1,
      'title': 'Test product',
      'price': 12.5,
      'description': 'Description',
      'category': 'test',
      'image': 'https://example.com/image.jpg',
      'rating': {'rate': 4.2},
    });
    expect(product.id, 1);
    expect(product.price, 12.5);
    expect(product.rating, 4.2);
  });
}
