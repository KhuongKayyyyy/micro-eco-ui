/// Currency suffix (Vietnamese dong sign) written as an escape so Dart sources
/// stay ASCII-only.
const String kCurrencySuffix = '\u0111';

/// Formats [price] with dot thousand separators and the currency suffix,
/// e.g. `12.990.000` + suffix.
String formatPrice(num price) {
  final digits = price.round().toString();
  final grouped = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return '$grouped$kCurrencySuffix';
}
