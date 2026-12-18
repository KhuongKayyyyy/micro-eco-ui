/// One review from reviewService `ReviewResponse`.
///
/// Reviews are published at once (APPROVED). The public list holds APPROVED
/// reviews plus the caller's own non-approved ones. [verifiedPurchase] is
/// decided by the server from order history.
class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.productId,
    required this.userId,
    required this.rating,
    this.authorName = '',
    this.title = '',
    this.content = '',
    this.images = const [],
    this.helpfulCount = 0,
    this.reportCount = 0,
    this.status = '',
    this.verifiedPurchase = false,
    this.createdAt,
    this.updatedAt,
  });

  static const String statusPending = 'PENDING';
  static const String statusApproved = 'APPROVED';

  final String id;
  final String productId;
  final String userId;
  final int rating;

  /// Display name resolved by the backend ("Customer" when unknown).
  final String authorName;
  final String title;
  final String content;
  final List<String> images;
  final int helpfulCount;
  final int reportCount;
  final String status;
  final bool verifiedPurchase;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isPending => status.toUpperCase() == statusPending;
  bool get hasImages => images.isNotEmpty;

  /// [authorName], or a short masked user id when the name is missing.
  String get displayName {
    final name = authorName.trim();
    if (name.isNotEmpty) return name;
    final clean = userId.replaceAll('-', '').trim();
    if (clean.isEmpty) return '***';
    final head = clean.length > 4 ? clean.substring(0, 4) : clean;
    return '$head***';
  }

  /// Letter for the avatar circle.
  String get initial {
    final name = displayName;
    return name.isEmpty || name.startsWith('*') ? '?' : name[0].toUpperCase();
  }

  ReviewModel copyWith({int? helpfulCount}) => ReviewModel(
    id: id,
    productId: productId,
    userId: userId,
    rating: rating,
    authorName: authorName,
    title: title,
    content: content,
    images: images,
    helpfulCount: helpfulCount ?? this.helpfulCount,
    reportCount: reportCount,
    status: status,
    verifiedPurchase: verifiedPurchase,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'];
    return ReviewModel(
      id: json['id']?.toString() ?? '',
      productId: json['productId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      rating: _int(json['rating']).clamp(0, 5),
      authorName: json['authorName']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      images: rawImages is List
          ? rawImages
                .map((e) => e.toString())
                .where((e) => e.trim().isNotEmpty)
                .toList()
          : const [],
      helpfulCount: _int(json['helpfulCount']),
      reportCount: _int(json['reportCount']),
      status: json['status']?.toString() ?? '',
      verifiedPurchase: json['verifiedPurchase'] == true,
      createdAt: _date(json['createdAt']),
      updatedAt: _date(json['updatedAt']),
    );
  }

  static int _int(dynamic v) {
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '') ?? 0;
  }

  /// Accepts an ISO string or a Jackson array `[y, m, d, h, min, s, ns]`.
  static DateTime? _date(dynamic v) {
    if (v == null) return null;
    if (v is List && v.length >= 3) {
      int at(int i) => i < v.length ? _int(v[i]) : 0;
      return DateTime(at(0), at(1), at(2), at(3), at(4), at(5));
    }
    return DateTime.tryParse(v.toString());
  }
}

/// Star distribution computed client-side from a list of reviews.
class ReviewStats {
  const ReviewStats({
    required this.total,
    required this.average,
    required this.countByStar,
  });

  final int total;
  final double average;

  /// Keys 1..5.
  final Map<int, int> countByStar;

  factory ReviewStats.from(List<ReviewModel> reviews) {
    final counts = {for (var s = 1; s <= 5; s++) s: 0};
    var sum = 0;
    var rated = 0;
    for (final r in reviews) {
      if (r.rating < 1 || r.rating > 5) continue;
      counts[r.rating] = counts[r.rating]! + 1;
      sum += r.rating;
      rated++;
    }
    return ReviewStats(
      total: rated,
      average: rated == 0 ? 0 : sum / rated,
      countByStar: counts,
    );
  }

  static const ReviewStats empty = ReviewStats(
    total: 0,
    average: 0,
    countByStar: {1: 0, 2: 0, 3: 0, 4: 0, 5: 0},
  );
}
