import 'package:ecommerce_app/model/order/order.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _summary(String id, {int itemCount = 3}) => {
  'id': id,
  'status': 'shipping',
  'total': '1500000',
  'paymentStatus': 'paid',
  'shippingStatus': 'shipping',
  'createdAt': [2026, 12, 18, 9, 5, 0],
  'itemCount': itemCount,
  'firstItem': {
    'productId': 'p1',
    'sku': 'S1',
    'productName': 'Phone',
    'thumbnail': 'https://img/1.png',
  },
};

void main() {
  group('OrderSummary', () {
    test('listFrom accepts a plain list', () {
      final list = OrderSummary.listFrom([
        _summary('a'),
        _summary('b', itemCount: 1),
      ]);
      expect(list.map((e) => e.id), ['a', 'b']);
      final first = list.first;
      expect(first.status, 'SHIPPING');
      expect(first.paymentStatus, 'PAID');
      expect(first.total, 1500000);
      expect(first.createdAt, DateTime(2026, 12, 18, 9, 5));
      expect(first.firstItem!.thumbnail, 'https://img/1.png');
      expect(first.otherUnits, 2);
      expect(list.last.otherUnits, 0);
    });

    test('listFrom accepts a page object and ignores other shapes', () {
      final page = OrderSummary.listFrom({
        'content': [_summary('x')],
        'totalElements': 1,
      });
      expect(page.single.id, 'x');
      expect(OrderSummary.listFrom('oops'), isEmpty);
      expect(OrderSummary.listFrom({'content': null}), isEmpty);
    });

    test('no first item means no "+n" count', () {
      final s = OrderSummary.fromJson({'id': 'z', 'itemCount': 4});
      expect(s.firstItem, isNull);
      expect(s.otherUnits, 0);
    });

    test('shortCode is the first 8 UUID chars in upper case', () {
      expect(shortOrderCode('3f2a9c1b-77aa-4e00-9a11-000000000000'), '3F2A9C1B');
      expect(shortOrderCode('ab'), 'AB');
    });
  });

  group('OrderDetail', () {
    test('parses the new detail fields and item metadata', () {
      final d = OrderDetail.fromJson({
        'id': 'o1',
        'items': [
          {
            'productId': 'p1',
            'sku': 'S1',
            'productName': 'Phone',
            'quantity': 2,
            'unitPrice': 100,
            'thumbnail': 'https://img/p1.png',
            'variantLabel': '256GB / Black',
          },
        ],
        'subtotal': 200,
        'shippingFee': 30,
        'discount': 0,
        'total': 230,
        'shippingAddressId': 'a1',
        'paymentMethod': 'cod',
        'status': 'paid',
        'paymentStatus': 'failed',
        'shippingStatus': 'created',
        'timeline': [
          {'status': 'PENDING_PAYMENT', 'message': 'Created'},
        ],
        'note': 'Call before delivery',
        'trackingCode': 'GHN-1',
        'shippingProvider': 'ghn',
        'createdAt': '2026-12-18T09:00:00',
        'updatedAt': [2026, 12, 18, 10, 0, 0],
      });
      expect(d.items.single.lineTotal, 200);
      expect(d.items.single.thumbnail, 'https://img/p1.png');
      expect(d.items.single.variantLabel, '256GB / Black');
      expect(d.itemCount, 2);
      expect(d.paymentMethod, 'COD');
      expect(d.paymentStatus, 'FAILED');
      expect(d.note, 'Call before delivery');
      expect(d.hasTracking, isTrue);
      expect(d.shippingProvider, 'GHN');
      expect(d.createdAt, isNotNull);
      expect(d.updatedAt, DateTime(2026, 12, 18, 10));
      expect(d.timeline.single.status, 'PENDING_PAYMENT');
    });

    test('older orders without the new fields still parse', () {
      final d = OrderDetail.fromJson({'id': 'o2', 'items': 'bad'});
      expect(d.items, isEmpty);
      expect(d.note, isEmpty);
      expect(d.hasTracking, isFalse);
      expect(d.createdAt, isNull);
    });
  });

  group('OrderStatus rules', () {
    test('cancel only from PENDING_PAYMENT or PAID', () {
      expect(OrderStatus.canCancel(OrderStatus.pendingPayment), isTrue);
      expect(OrderStatus.canCancel(OrderStatus.paid), isTrue);
      for (final s in [
        OrderStatus.packing,
        OrderStatus.shipping,
        OrderStatus.delivered,
        OrderStatus.canceled,
      ]) {
        expect(OrderStatus.canCancel(s), isFalse, reason: s);
      }
    });

    test('confirm received only from SHIPPING', () {
      expect(OrderStatus.canConfirmReceived(OrderStatus.shipping), isTrue);
      expect(OrderStatus.canConfirmReceived(OrderStatus.paid), isFalse);
      expect(OrderStatus.canConfirmReceived(OrderStatus.delivered), isFalse);
    });
  });

  test('parseBackendDate handles ISO strings, arrays and null', () {
    expect(parseBackendDate(null), isNull);
    expect(parseBackendDate([2026, 1, 2]), DateTime(2026, 1, 2));
    expect(parseBackendDate('not a date'), isNull);
  });
}
