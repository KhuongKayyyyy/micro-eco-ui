import 'package:ecommerce_app/constants/api_path.dart';
import 'package:ecommerce_app/constants/app_env.dart';
import 'package:ecommerce_app/data/dio/dio_service.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/model/review/review_model.dart';
import 'package:get/get.dart';

/// Report reasons accepted by `POST reviews/{id}/report`.
enum ReviewReportReason {
  spam('SPAM'),
  offensive('OFFENSIVE'),
  incorrect('INCORRECT'),
  other('OTHER');

  const ReviewReportReason(this.code);

  final String code;
}

/// reviewService endpoints (behind the API gateway).
///
/// Backend notes: the public list returns APPROVED reviews (plus the caller's
/// own), newest first; `rating`, `withImages` and `paged=true` are optional.
/// The app loads the full list once so the summary and the filter counts
/// stay exact, then filters and pages it locally. New reviews are APPROVED at
/// once; verifiedPurchase is set by the server; one review per user per
/// product (409). Helpful vote and report count once per user (repeats
/// return 200 unchanged).
class ReviewService {
  static DioService get _dio => Get.find<DioService>();

  /// `GET products/{productId}/reviews` (public), newest first.
  static Future<List<ReviewModel>> getProductReviews(String productId) async {
    final data = await _dio.get<dynamic>(
      path: ApiPath.fill(ApiPath.productReviews, {'productId': productId}),
      baseUrl: AppEnv.apiBaseUrl,
    );
    if (data is! List) throw AppException.from(StateError('Invalid reviews'));
    final list = data
        .whereType<Map>()
        .map((e) => ReviewModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    list.sort((a, b) {
      final da = a.createdAt;
      final db = b.createdAt;
      if (da == null && db == null) return 0;
      if (da == null) return 1;
      if (db == null) return -1;
      return db.compareTo(da);
    });
    return list;
  }

  /// `POST reviews` (USER). Returns the created review (APPROVED). Content
  /// must be empty or 15-2000 characters; 409 when already reviewed.
  static Future<ReviewModel> create({
    required String productId,
    required int rating,
    required String content,
    String? title,
    List<String>? images,
  }) async {
    final data = await _dio.post<dynamic>(
      path: ApiPath.reviews,
      data: {
        'productId': productId,
        'rating': rating,
        'content': content,
        if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
        if (images != null && images.isNotEmpty) 'images': images,
      },
      baseUrl: AppEnv.apiBaseUrl,
    );
    if (data is! Map) throw AppException.from(StateError('Invalid review'));
    return ReviewModel.fromJson(Map<String, dynamic>.from(data));
  }

  /// `POST reviews/{reviewId}/vote-helpful`. Idempotent per user.
  static Future<ReviewModel?> voteHelpful(String reviewId) async {
    final data = await _dio.post<dynamic>(
      path: ApiPath.fill(ApiPath.reviewVoteHelpful, {'reviewId': reviewId}),
      baseUrl: AppEnv.apiBaseUrl,
    );
    return data is Map
        ? ReviewModel.fromJson(Map<String, dynamic>.from(data))
        : null;
  }

  /// Request body of `POST reviews/{reviewId}/report`.
  static Map<String, dynamic> reportBody(
    ReviewReportReason reason, {
    String? text,
  }) => {
    'reason': reason.code,
    if (text != null && text.trim().isNotEmpty) 'text': text.trim(),
  };

  /// `POST reviews/{reviewId}/report` with `{reason, text}`. One report per
  /// user; hidden from public lists after 3 reports.
  static Future<void> report(
    String reviewId,
    ReviewReportReason reason, {
    String? text,
  }) async {
    await _dio.post<dynamic>(
      path: ApiPath.fill(ApiPath.reviewReport, {'reviewId': reviewId}),
      data: reportBody(reason, text: text),
      baseUrl: AppEnv.apiBaseUrl,
    );
  }
}
