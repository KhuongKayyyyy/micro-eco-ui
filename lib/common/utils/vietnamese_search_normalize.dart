import 'package:diacritic/diacritic.dart';

/// Normalizes Vietnamese (and Latin) text for accent-insensitive substring search.
/// Example: accented city names match their unaccented spelling, so
/// `"can tho"` finds the accented form of that name.
String normalizeVietnameseForSearch(String input) {
  var s = input.toLowerCase().trim();
  s = s.replaceAll(RegExp(r'\s+'), ' ');
  s = removeDiacritics(s);
  // The d-with-stroke letter is not a combining mark, so map it to "d" explicitly.
  s = s.replaceAll(RegExp(r'\u0111'), 'd');
  return s;
}

/// True if [query] matches [text] after normalizing both.
bool matchesVietnameseSearch(String text, String query) {
  final q = query.trim();
  if (q.isEmpty) return true;
  final nText = normalizeVietnameseForSearch(text);
  final nQuery = normalizeVietnameseForSearch(q);
  return nText.contains(nQuery);
}
