import 'package:ecommerce_app/common/utils/vietnamese_search_normalize.dart';
import 'package:flutter_test/flutter_test.dart';

// Accented inputs are written as Unicode escapes so the Dart source stays ASCII-only.
const _daNang = '  \u0110\u00e0   N\u1eb5ng ';
const _canTho = 'C\u1ea7n Th\u01a1';
const _haNoi = 'H\u00e0 N\u1ed9i';

void main() {
  group('normalizeVietnameseForSearch', () {
    test('removes diacritics and the d-stroke, lowercases and trims', () {
      expect(normalizeVietnameseForSearch(_daNang), 'da nang');
      expect(normalizeVietnameseForSearch(_canTho), 'can tho');
    });
  });

  group('matchesVietnameseSearch', () {
    test('matches accent-insensitively', () {
      expect(matchesVietnameseSearch(_haNoi, 'ha noi'), isTrue);
      expect(matchesVietnameseSearch(_haNoi, 'sai gon'), isFalse);
    });

    test('empty query matches everything', () {
      expect(matchesVietnameseSearch('anything', '  '), isTrue);
    });
  });
}
