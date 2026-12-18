import 'package:ecommerce_app/model/address/user_address_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AddressType.parse', () {
    test('accepts known values case-insensitively', () {
      expect(AddressType.parse('HOME'), AddressType.home);
      expect(AddressType.parse('office'), AddressType.office);
      expect(AddressType.parse(' Other '), AddressType.other);
    });

    test('falls back to HOME for unknown or missing values', () {
      expect(AddressType.parse(null), AddressType.home);
      expect(AddressType.parse('WAREHOUSE'), AddressType.home);
    });

    test('label keys follow addressBook.type.<CODE>', () {
      expect(AddressType.office.labelKey, 'addressBook.type.OFFICE');
    });
  });

  group('UserAddressModel', () {
    final json = {
      'id': 'a1',
      'recipientName': ' Nguyen Van A ',
      'phone': '0912345678',
      'line1': '1 Le Loi',
      'ward': 'Ben Nghe',
      'district': '',
      'city': 'Ho Chi Minh',
      'defaultAddress': true,
      'type': 'OFFICE',
    };

    test('fromJson trims text and reads type and default flag', () {
      final a = UserAddressModel.fromJson(json);
      expect(a.recipientName, 'Nguyen Van A');
      expect(a.type, AddressType.office);
      expect(a.isDefault, isTrue);
      expect(a.fullAddress, '1 Le Loi, Ben Nghe, Ho Chi Minh');
    });

    test('toRequestJson sends the type code and the default flag', () {
      final body = UserAddressModel.fromJson(json).toRequestJson();
      expect(body['type'], 'OFFICE');
      expect(body['defaultAddress'], isTrue);
      expect(body['recipientName'], 'Nguyen Van A');
      expect(body.containsKey('id'), isFalse);
    });

    test('a missing type defaults to HOME in the request', () {
      final a = UserAddressModel.fromJson({'id': 'a2'});
      expect(a.type, AddressType.home);
      expect(a.toRequestJson()['type'], 'HOME');
      expect(a.isDefault, isFalse);
    });
  });
}
