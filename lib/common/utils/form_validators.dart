/// Shared form rules used by sign up, reset/change password, My Details and
/// the address form.
library;

/// Password strength level used for the hint under a new-password field.
enum PasswordStrength { empty, weak, medium, strong }

class FormValidators {
  FormValidators._();

  static const int minPasswordLength = 8;

  static final RegExp _letter = RegExp(r'[A-Za-z]');
  static final RegExp _digit = RegExp(r'\d');

  /// Backend rule: at least [minPasswordLength] characters with at least one
  /// letter and one digit.
  static bool isValidPassword(String value) =>
      value.length >= minPasswordLength &&
      _letter.hasMatch(value) &&
      _digit.hasMatch(value);

  /// Translation key of the password error, or null when [value] is valid.
  static String? passwordErrorKey(String value) {
    if (value.isEmpty) return 'auth.validation.passwordRequired';
    if (!isValidPassword(value)) return 'auth.validation.passwordTooShort';
    return null;
  }

  /// Vietnamese mobile numbers: 0 or +84, then 3/5/7/8/9 and 8 more digits.
  static final RegExp vnPhonePattern = RegExp(r'^(0|\+84)(3|5|7|8|9)\d{8}$');

  /// Removes spaces, dots and dashes the user may type in a phone number.
  static String normalizePhone(String raw) =>
      raw.trim().replaceAll(RegExp(r'[\s.-]'), '');

  static bool isVnPhone(String raw) =>
      vnPhonePattern.hasMatch(normalizePhone(raw));

  /// True for an absolute http/https URL with a host.
  static bool isHttpUrl(String raw) {
    final uri = Uri.tryParse(raw.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  static PasswordStrength passwordStrength(String value) {
    if (value.isEmpty) return PasswordStrength.empty;
    var score = 0;
    if (value.length >= minPasswordLength) score++;
    if (RegExp(r'[a-z]').hasMatch(value) && RegExp(r'[A-Z]').hasMatch(value)) {
      score++;
    }
    if (RegExp(r'\d').hasMatch(value)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(value)) score++;
    if (value.length < minPasswordLength || score <= 1) {
      return PasswordStrength.weak;
    }
    if (score == 2 || score == 3) return PasswordStrength.medium;
    return PasswordStrength.strong;
  }
}
