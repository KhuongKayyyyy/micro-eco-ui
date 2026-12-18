import 'package:ecommerce_app/data/service/search_service.dart';
import 'package:ecommerce_app/model/product/product_model.dart';
import 'package:flutter_test/flutter_test.dart';

ProductModel _p(String id, double price) =>
    ProductModel.fromJson({'id': id, 'name': 'P$id', 'price': price});

void main() {
  final items = [_p('b', 300), _p('a', 0), _p('d', 100), _p('c', 200)];

  test('price ascending puts unpriced items last', () {
    final sorted = sortSearchMatches(items, SearchSort.priceAsc);
    expect(sorted.map((e) => e.id), ['d', 'c', 'b', 'a']);
  });

  test('price descending also puts unpriced items last', () {
    final sorted = sortSearchMatches(items, SearchSort.priceDesc);
    expect(sorted.map((e) => e.id), ['b', 'c', 'd', 'a']);
  });

  test('newest sorts by id descending; popular keeps the input order', () {
    expect(
      sortSearchMatches(items, SearchSort.newest).map((e) => e.id),
      ['d', 'c', 'b', 'a'],
    );
    expect(
      sortSearchMatches(items, SearchSort.popular).map((e) => e.id),
      ['b', 'a', 'd', 'c'],
    );
  });

  test('does not modify the input list', () {
    sortSearchMatches(items, SearchSort.priceAsc);
    expect(items.map((e) => e.id), ['b', 'a', 'd', 'c']);
  });
}
