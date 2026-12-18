import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiErrorBody.parse', () {
    test('reads a wrapped error with string details and field errors', () {
      final body = ApiErrorBody.parse({
        'success': false,
        'error': {
          'code': 'VALIDATION_ERROR',
          'message': 'Validation failed',
          'details': ['phone: invalid'],
          'fieldErrors': {'phone': 'invalid'},
        },
      });
      expect(body.code, 'VALIDATION_ERROR');
      expect(body.message, 'Validation failed');
      expect(body.details, ['phone: invalid']);
      expect(body.fieldErrors, {'phone': 'invalid'});
    });

    test('reads a bare error with object details', () {
      final body = ApiErrorBody.parse({
        'code': 'INSUFFICIENT_RESOURCE',
        'details': [
          {'sku': 'IP15-128-BLK', 'requested': 3, 'available': 1},
        ],
      });
      expect(body.code, 'INSUFFICIENT_RESOURCE');
      expect(body.details, hasLength(1));
      expect(body.details.first, isA<Map>());
    });

    test('returns an empty body for non-map data', () {
      final body = ApiErrorBody.parse('Bad gateway');
      expect(body.code, isEmpty);
      expect(body.details, isEmpty);
      expect(body.fieldErrors, isEmpty);
    });
  });

  group('StockShortage.tryParse', () {
    test('parses a shortage object with numeric strings', () {
      final s = StockShortage.tryParse({
        'sku': ' SKU-1 ',
        'requested': '2',
        'available': 0,
      });
      expect(s, isNotNull);
      expect(s!.sku, 'SKU-1');
      expect(s.requested, 2);
      expect(s.available, 0);
    });

    test('ignores strings and objects without sku', () {
      expect(StockShortage.tryParse('out of stock'), isNull);
      expect(StockShortage.tryParse({'requested': 1}), isNull);
    });
  });

  group('AppException.stockShortages', () {
    test('keeps only shortage objects from mixed details', () {
      final error = AppException(
        code: AppException.codeInsufficientResource,
        message: 'x',
        status: 409,
        details: [
          'plain text',
          {'sku': 'A', 'requested': 2, 'available': 1},
          {'sku': 'B', 'requested': 1, 'available': 0},
        ],
      );
      final list = error.stockShortages;
      expect(list.map((e) => e.sku), ['A', 'B']);
      expect(error.isInsufficientStock, isTrue);
      expect(error.isConflict, isTrue);
    });

    test('flags cart locked and invalid order state codes', () {
      expect(
        AppException(code: AppException.codeCartLocked, message: '')
            .isCartLocked,
        isTrue,
      );
      expect(
        AppException(code: AppException.codeInvalidOrderState, message: '')
            .isInvalidOrderState,
        isTrue,
      );
    });
  });

  group('AppException.messageKeyFor', () {
    test('maps backend codes before HTTP status', () {
      expect(
        AppException.messageKeyFor(status: 409, code: 'INSUFFICIENT_RESOURCE'),
        'error.insufficientStock',
      );
      expect(
        AppException.messageKeyFor(status: 409, code: 'cart_locked'),
        'error.cartLocked',
      );
      expect(
        AppException.messageKeyFor(status: 409, code: 'INVALID_ORDER_STATE'),
        'error.invalidOrderState',
      );
    });

    test('maps HTTP status when the code is generic', () {
      expect(AppException.messageKeyFor(status: 400, code: ''), 'error.validation');
      expect(AppException.messageKeyFor(status: 401, code: ''), 'error.unauthorized');
      expect(AppException.messageKeyFor(status: 403, code: ''), 'error.forbidden');
      expect(AppException.messageKeyFor(status: 404, code: 'NOT_FOUND'), 'error.notFound');
      expect(AppException.messageKeyFor(status: 409, code: 'CONFLICT'), 'error.conflict');
      expect(AppException.messageKeyFor(status: 503, code: ''), 'error.server');
      expect(AppException.messageKeyFor(code: ''), 'error.unknown');
    });
  });
}
