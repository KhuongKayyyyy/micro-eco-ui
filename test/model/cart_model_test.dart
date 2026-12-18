import 'package:ecommerce_app/model/cart/cart_model.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _line({
  String id = 'i1',
  Object price = 100000,
  int qty = 1,
  bool selected = true,
  int? available,
  bool? inStock,
}) => {
  'itemId': id,
  'productId': 'p-$id',
  'sku': 'sku-$id',
  'productName': 'Phone $id',
  'thumbnail': '',
  'unitPrice': price,
  'quantity': qty,
  'selected': selected,
  if (available != null) 'availableQuantity': available,
  if (inStock != null) 'inStock': inStock,
};

void main() {
  group('CartItemModel', () {
    test('fromJson reads stock fields and computes a missing line total', () {
      final item = CartItemModel.fromJson(
        _line(price: '25000', qty: 2, available: 5, inStock: true),
      );
      expect(item.unitPrice, 25000);
      expect(item.lineTotal, 50000);
      expect(item.availableQuantity, 5);
      expect(item.inStock, isTrue);
      expect(item.name, 'Phone i1');
    });

    test('soldOut when no price or no stock; unknown stock is not sold out', () {
      expect(CartItemModel.fromJson(_line(price: 0)).soldOut, isTrue);
      expect(CartItemModel.fromJson(_line(available: 0)).soldOut, isTrue);
      final unknown = CartItemModel.fromJson(_line());
      expect(unknown.soldOut, isFalse);
      expect(unknown.availableQuantity, isNull);
      expect(unknown.inStock, isNull);
      expect(unknown.maxQuantity, isNull);
    });

    test('exceedsStock and maxQuantity follow availableQuantity', () {
      final item = CartItemModel.fromJson(_line(qty: 4, available: 2));
      expect(item.exceedsStock, isTrue);
      expect(item.maxQuantity, 2);
      final ok = CartItemModel.fromJson(_line(qty: 1, available: 3));
      expect(ok.exceedsStock, isFalse);
      expect(ok.maxQuantity, 3);
    });

    test('copyWith recomputes line total and inStock', () {
      final item = CartItemModel.fromJson(_line(qty: 1, available: 2));
      final more = item.copyWith(quantity: 3);
      expect(more.lineTotal, 300000);
      expect(more.inStock, isFalse);
    });
  });

  group('CartModel', () {
    CartModel cart() => CartModel.fromJson({
      'cartId': 'c1',
      'items': [
        _line(id: 'a', qty: 2),
        _line(id: 'b', selected: false),
        _line(id: 'c', available: 0),
      ],
      'subtotal': 200000,
      'voucherCode': ' SALE10 ',
      'voucherDiscount': 50000,
      'total': 150000,
      'locked': false,
    });

    test('fromJson reads totals and trims the voucher code', () {
      final c = cart();
      expect(c.totalItems, 3);
      expect(c.voucherCode, 'SALE10');
      expect(c.total, 150000);
      expect(c.locked, isFalse);
    });

    test('selection helpers skip sold-out rows', () {
      final c = cart();
      expect(c.selectableItems.map((e) => e.itemId), ['a', 'b']);
      expect(c.selectedItems.map((e) => e.itemId), ['a']);
      expect(c.allSelected, isFalse);
      expect(c.selectedQuantity, 2);
    });

    test('withItems recomputes subtotal and caps the discount', () {
      final c = cart();
      final next = c.withItems([c.items.first.copyWith(quantity: 0)]);
      expect(next.subtotal, 0);
      expect(next.voucherDiscount, 0);
      expect(next.total, 0);
      expect(next.totalItems, 1);
    });

    test('withoutVoucher clears the code and discount', () {
      final c = cart().withoutVoucher();
      expect(c.voucherCode, isNull);
      expect(c.voucherDiscount, 0);
      expect(c.total, 200000);
    });

    test('a missing blank voucher code is null and total is never negative', () {
      final c = CartModel.fromJson({'voucherCode': '', 'total': -5});
      expect(c.voucherCode, isNull);
      expect(c.total, 0);
      expect(c.isEmpty, isTrue);
    });
  });
}
