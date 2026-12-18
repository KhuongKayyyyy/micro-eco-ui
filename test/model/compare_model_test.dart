import 'package:ecommerce_app/model/product/compare_model.dart';
import 'package:ecommerce_app/screens/product/compare/compare_screen_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CompareProduct', () {
    test('parses categoryId, listPrice and attributes', () {
      final p = CompareProduct.fromJson({
        'id': 'p1',
        'name': 'Phone A',
        'brandName': 'Brand',
        'categoryId': 'cat-phone',
        'categoryName': 'Phones',
        'price': 900,
        'listPrice': '1000',
        'thumbnail': '',
        'averageRating': 4.5,
        'attributes': [
          {'group': 'Display', 'name': 'Size', 'value': '6.1"'},
          {'group': 'Display', 'name': '', 'value': 'dropped'},
        ],
      });
      expect(p.categoryId, 'cat-phone');
      expect(p.price, 900);
      expect(p.listPrice, 1000);
      expect(p.hasDiscount, isTrue);
      expect(p.averageRating, 4.5);
      expect(p.attributes.single.name, 'Size');
    });

    test('listPrice defaults to price; no discount then', () {
      final p = CompareProduct.fromJson({'id': 'p2', 'price': 500});
      expect(p.listPrice, 500);
      expect(p.hasDiscount, isFalse);
      expect(p.categoryId, isEmpty);
    });

    test('listFromResponse keeps the backend order and drops empty ids', () {
      final list = CompareProduct.listFromResponse({
        'products': [
          {'id': 'b'},
          {'id': ''},
          {'id': 'a'},
        ],
      });
      expect(list.map((e) => e.id), ['b', 'a']);
      expect(CompareProduct.listFromResponse('bad'), isEmpty);
    });
  });

  group('CompareRow.differs', () {
    test('ignores case and surrounding spaces', () {
      expect(
        const CompareRow(label: 'RAM', values: ['8 GB', ' 8 gb ']).differs,
        isFalse,
      );
      expect(
        const CompareRow(label: 'RAM', values: ['8 GB', '12 GB']).differs,
        isTrue,
      );
      expect(const CompareRow(label: 'x', values: ['', 'a']).differs, isTrue);
    });
  });

  group('CompareScreenController.compareUnknownId', () {
    test('finds the id named in a 404 message', () {
      expect(
        CompareScreenController.compareUnknownId(
          'Product not found: p2',
          ['p1', 'p2'],
        ),
        'p2',
      );
    });

    test('returns null when no id is named', () {
      expect(
        CompareScreenController.compareUnknownId('Not found', ['p1']),
        isNull,
      );
      expect(CompareScreenController.compareUnknownId(null, ['p1']), isNull);
    });
  });
}
