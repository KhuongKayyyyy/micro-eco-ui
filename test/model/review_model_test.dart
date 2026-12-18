import 'package:ecommerce_app/model/review/review_model.dart';
import 'package:flutter_test/flutter_test.dart';

ReviewModel _review(int rating, {String author = '', String userId = 'u1'}) =>
    ReviewModel(
      id: 'r$rating$author',
      productId: 'p1',
      userId: userId,
      rating: rating,
      authorName: author,
    );

void main() {
  group('ReviewModel', () {
    test('fromJson reads authorName, images and server verifiedPurchase', () {
      final r = ReviewModel.fromJson({
        'id': 'r1',
        'productId': 'p1',
        'userId': 'abcd-1234',
        'rating': 9,
        'authorName': 'Lan',
        'content': 'Great phone, very fast.',
        'images': ['https://img/1.png', ' '],
        'helpfulCount': '3',
        'status': 'APPROVED',
        'verifiedPurchase': true,
        'createdAt': [2026, 12, 18, 8, 0, 0],
      });
      expect(r.rating, 5);
      expect(r.displayName, 'Lan');
      expect(r.initial, 'L');
      expect(r.images, ['https://img/1.png']);
      expect(r.hasImages, isTrue);
      expect(r.helpfulCount, 3);
      expect(r.verifiedPurchase, isTrue);
      expect(r.isPending, isFalse);
      expect(r.createdAt, DateTime(2026, 12, 18, 8));
    });

    test('displayName falls back to a masked user id', () {
      expect(_review(4, userId: 'abcd-ef12-3456').displayName, 'abcd***');
      expect(_review(4, userId: 'ab').displayName, 'ab***');
      expect(_review(4, userId: '').displayName, '***');
      expect(_review(4, userId: '').initial, '?');
      expect(_review(4, author: '  ', userId: 'xy12').displayName, 'xy12***');
    });

    test('copyWith keeps the author name', () {
      final r = _review(5, author: 'Minh').copyWith(helpfulCount: 7);
      expect(r.helpfulCount, 7);
      expect(r.authorName, 'Minh');
    });
  });

  group('ReviewStats', () {
    test('computes average and histogram, skipping invalid ratings', () {
      final stats = ReviewStats.from([
        _review(5),
        _review(5),
        _review(4),
        _review(1),
        _review(0),
      ]);
      expect(stats.total, 4);
      expect(stats.average, closeTo(3.75, 0.0001));
      expect(stats.countByStar, {1: 1, 2: 0, 3: 0, 4: 1, 5: 2});
    });

    test('empty list gives zero stats', () {
      final stats = ReviewStats.from(const []);
      expect(stats.total, 0);
      expect(stats.average, 0);
      expect(stats.countByStar.values.every((v) => v == 0), isTrue);
      expect(ReviewStats.empty.total, 0);
    });
  });
}
