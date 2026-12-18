import 'package:ecommerce_app/common/utils/form_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Vietnamese phone', () {
    test('accepts 0 / +84 prefixes and strips separators', () {
      expect(FormValidators.isVnPhone('0912345678'), isTrue);
      expect(FormValidators.isVnPhone('+84 912 345 678'), isTrue);
      expect(FormValidators.isVnPhone('091-234.5678'), isTrue);
      expect(FormValidators.normalizePhone(' 091 234 5678 '), '0912345678');
    });

    test('rejects wrong prefixes and lengths', () {
      expect(FormValidators.isVnPhone('0212345678'), isFalse);
      expect(FormValidators.isVnPhone('091234567'), isFalse);
      expect(FormValidators.isVnPhone('09123456789'), isFalse);
      expect(FormValidators.isVnPhone(''), isFalse);
    });
  });

  group('HTTP URL', () {
    test('accepts http and https with a host', () {
      expect(FormValidators.isHttpUrl('https://example.com/a.jpg'), isTrue);
      expect(FormValidators.isHttpUrl(' http://cdn.test/x '), isTrue);
    });

    test('rejects other schemes and relative paths', () {
      expect(FormValidators.isHttpUrl('ftp://example.com/a.jpg'), isFalse);
      expect(FormValidators.isHttpUrl('/images/a.jpg'), isFalse);
      expect(FormValidators.isHttpUrl('https://'), isFalse);
    });
  });

  group('Password rule (8+ chars, a letter and a digit)', () {
    test('valid passwords', () {
      expect(FormValidators.isValidPassword('abcdefg1'), isTrue);
      expect(FormValidators.isValidPassword('12345678a'), isTrue);
      expect(FormValidators.passwordErrorKey('Secret99'), isNull);
    });

    test('invalid passwords map to the right key', () {
      expect(FormValidators.isValidPassword('abc1'), isFalse);
      expect(FormValidators.isValidPassword('abcdefgh'), isFalse);
      expect(FormValidators.isValidPassword('12345678'), isFalse);
      expect(
        FormValidators.passwordErrorKey(''),
        'auth.validation.passwordRequired',
      );
      expect(
        FormValidators.passwordErrorKey('abcdefgh'),
        'auth.validation.passwordTooShort',
      );
    });

    test('strength stays weak below the minimum length', () {
      expect(FormValidators.passwordStrength(''), PasswordStrength.empty);
      expect(FormValidators.passwordStrength('Ab1!'), PasswordStrength.weak);
      expect(
        FormValidators.passwordStrength('Abcdefg1!'),
        PasswordStrength.strong,
      );
    });
  });
}
