import 'package:ecommerce_app/model/checkout/checkout_preview_model.dart';
import 'package:ecommerce_app/model/checkout/shipping_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CheckoutPreviewModel', () {
    test('parses items, totals and the resolved shipping address', () {
      final preview = CheckoutPreviewModel.fromJson({
        'cartId': 'c1',
        'items': [
          {
            'productId': 'p1',
            'sku': 'S1',
            'productName': 'Phone',
            'unitPrice': '1000',
            'quantity': 2,
          },
          {'productId': 'p2', 'sku': 'S2', 'unitPrice': 500, 'quantity': 1},
        ],
        'subtotal': 2500,
        'voucherDiscount': 0,
        'shippingFee': 30000,
        'total': 32500,
        'shippingAddress': {
          'addressId': 'a1',
          'fullName': 'Nguyen Van A',
          'phone': '0912345678',
          'fullAddress': '1 Le Loi, Ben Nghe, Ho Chi Minh',
        },
      });
      expect(preview.items, hasLength(2));
      expect(preview.items.first.lineTotal, 2000);
      expect(preview.totalQuantity, 3);
      expect(preview.total, 32500);
      expect(preview.shippingAddressId, 'a1');
      expect(preview.shippingAddress!.isResolved, isTrue);
    });

    test('an address with only the id is not resolved; no id means null', () {
      final onlyId = CheckoutPreviewModel.fromJson({
        'shippingAddress': {'addressId': 'a2'},
      });
      expect(onlyId.shippingAddressId, 'a2');
      expect(onlyId.shippingAddress!.isResolved, isFalse);

      final none = CheckoutPreviewModel.fromJson({
        'shippingAddress': {'addressId': ''},
      });
      expect(none.shippingAddress, isNull);
      expect(none.items, isEmpty);
    });
  });

  group('ShippingFeeEstimate', () {
    test('parses fee, ETA and provider code', () {
      final e = ShippingFeeEstimate.fromJson({
        'shippingFee': 22000,
        'currency': 'VND',
        'estimatedDays': '2',
        'providerCode': 'ghtk',
        'baseFee': 15000,
        'weightFee': 2000,
        'locationFee': 5000,
      });
      expect(e.shippingFee, 22000);
      expect(e.estimatedDays, 2);
      expect(e.providerCode, 'GHTK');
      expect(e.baseFee + e.weightFee + e.locationFee, 22000);
    });

    test('defaults when fields are missing', () {
      final e = ShippingFeeEstimate.fromJson({});
      expect(e.shippingFee, 0);
      expect(e.currency, 'VND');
      expect(e.estimatedDays, isNull);
      expect(e.providerCode, isEmpty);
    });
  });

  group('ShipmentTracking', () {
    test('parses status, eta and events', () {
      final t = ShipmentTracking.fromJson({
        'orderId': 'o1',
        'trackingCode': 'GHN123',
        'provider': 'GHN',
        'status': 'shipping',
        'eta': '2026-12-20',
        'events': [
          {'status': 'CREATED', 'message': 'Created', 'at': '2026-12-18T10:00:00'},
          {'status': 'SHIPPING', 'message': 'Picked up', 'at': [2026, 12, 18, 15, 30]},
        ],
      });
      expect(t.status, 'SHIPPING');
      expect(t.trackingCode, 'GHN123');
      expect(t.eta, DateTime(2026, 12, 20));
      expect(t.events, hasLength(2));
      expect(t.events.last.at, DateTime(2026, 12, 18, 15, 30));
    });

    test('missing events give an empty list', () {
      final t = ShipmentTracking.fromJson({'trackingCode': 'X'});
      expect(t.events, isEmpty);
      expect(t.eta, isNull);
    });
  });
}
