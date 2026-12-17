import 'package:ecommerce_app/constants/api_path.dart';
import 'package:ecommerce_app/constants/app_env.dart';
import 'package:ecommerce_app/data/dio/dio_service.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/model/review/review_model.dart';
import 'package:get/get.dart';

/// reviewService endpoints (behind the API gateway).
///
/// Backend notes: the product list is unpaginated and excludes only REJECTED
/// reviews; new reviews are created as PENDING; create does not verify the
/// purchase (verify-purchase is internal only); vote-helpful and report have
/// no body and no once-per-user check.
class ReviewService {
  static DioService get _dio => Get.find<DioService>();

  /// Review ids voted helpful in this app session (the backend does not
  /// stop repeated votes, so the UI allows one vote per session).
  static final Set<String> votedThisSession = <String>{};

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

  /// `POST reviews` (USER). Returns the created review (status PENDING).
  static Future<ReviewModel> create({
    required String productId,
    required int rating,
    required String content,
    String? title,
    List<String>? images,
    bool? verifiedPurchase,
  }) async {
    final data = await _dio.post<dynamic>(
      path: ApiPath.reviews,
      data: {
        'productId': productId,
        'rating': rating,
        'content': content,
        if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
        if (images != null && images.isNotEmpty) 'images': images,
        if (verifiedPurchase != null) 'verifiedPurchase': verifiedPurchase,
      },
      baseUrl: AppEnv.apiBaseUrl,
    );
    if (data is! Map) throw AppException.from(StateError('Invalid review'));
    return ReviewModel.fromJson(Map<String, dynamic>.from(data));
  }

  /// `POST reviews/{reviewId}/vote-helpful`.
  static Future<ReviewModel?> voteHelpful(String reviewId) async {
    final data = await _dio.post<dynamic>(
      path: ApiPath.fill(ApiPath.reviewVoteHelpful, {'reviewId': reviewId}),
      baseUrl: AppEnv.apiBaseUrl,
    );
    return data is Map
        ? ReviewModel.fromJson(Map<String, dynamic>.from(data))
        : null;
  }

  /// `POST reviews/{reviewId}/report`. The backend takes no reason; the
  /// reason picked in the UI is not sent.
  static Future<void> report(String reviewId) async {
    await _dio.post<dynamic>(
      path: ApiPath.fill(ApiPath.reviewReport, {'reviewId': reviewId}),
      baseUrl: AppEnv.apiBaseUrl,
    );
  }
}
