import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/common/utils/auth_guard.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/review_service.dart';
import 'package:ecommerce_app/model/review/review_model.dart';
import 'package:get/get.dart' hide Trans;

/// Filter of the review list. [star] 1..5 or null; [photos] = with images.
class ReviewFilter {
  const ReviewFilter({this.star, this.photos = false});

  final int? star;
  final bool photos;

  bool matches(ReviewModel r) {
    if (photos && !r.hasImages) return false;
    if (star != null && r.rating != star) return false;
    return true;
  }

  @override
  bool operator ==(Object other) =>
      other is ReviewFilter && other.star == star && other.photos == photos;

  @override
  int get hashCode => Object.hash(star, photos);
}

/// All reviews of a product. The backend list is unpaginated, so the
/// controller pages it client-side ([pageSize] per step).
class ReviewListScreenController extends GetxController {
  static const int pageSize = 10;

  String productId = '';
  String productName = '';

  final RxList<ReviewModel> all = <ReviewModel>[].obs;
  final Rx<ReviewFilter> filter = const ReviewFilter().obs;
  final RxInt visibleCount = pageSize.obs;
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();
  final RxSet<String> voted = <String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      productId = (args['productId'] ?? '').toString().trim();
      productName = (args['productName'] ?? '').toString().trim();
    }
    voted.addAll(ReviewService.votedThisSession);
    load();
  }

  ReviewStats get stats => ReviewStats.from(all);

  bool get hasAnyPhotos => all.any((r) => r.hasImages);

  List<ReviewModel> get filtered =>
      all.where((r) => filter.value.matches(r)).toList();

  List<ReviewModel> get visible {
    final list = filtered;
    final n = visibleCount.value;
    return list.length <= n ? list : list.sublist(0, n);
  }

  bool get hasMore => filtered.length > visibleCount.value;

  int countFor(ReviewFilter f) => all.where(f.matches).length;

  void setFilter(ReviewFilter f) {
    filter.value = f;
    visibleCount.value = pageSize;
  }

  void loadMore() {
    if (hasMore) visibleCount.value += pageSize;
  }

  Future<void> load({bool silent = false}) async {
    if (productId.isEmpty) {
      errorMessage.value = tr('review.errorMissingProduct');
      return;
    }
    if (!silent) isLoading.value = true;
    errorMessage.value = null;
    try {
      all.assignAll(await ReviewService.getProductReviews(productId));
      visibleCount.value = pageSize;
    } catch (e) {
      final error = AppException.from(e);
      if (all.isEmpty) {
        errorMessage.value = error.message;
      } else {
        SnackBarService.showSnackBar(error.message);
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Optimistic helpful vote, once per review per app session.
  Future<void> voteHelpful(ReviewModel review) async {
    if (voted.contains(review.id)) return;
    if (!await requireLogin()) return;
    final index = all.indexWhere((r) => r.id == review.id);
    if (index < 0) return;
    final before = all[index];
    voted.add(review.id);
    ReviewService.votedThisSession.add(review.id);
    all[index] = before.copyWith(helpfulCount: before.helpfulCount + 1);
    try {
      final updated = await ReviewService.voteHelpful(review.id);
      if (updated != null) {
        final i = all.indexWhere((r) => r.id == review.id);
        if (i >= 0) all[i] = updated;
      }
    } catch (e) {
      final i = all.indexWhere((r) => r.id == review.id);
      if (i >= 0) all[i] = before;
      voted.remove(review.id);
      ReviewService.votedThisSession.remove(review.id);
      SnackBarService.showSnackBar(AppException.from(e).message);
    }
  }

  Future<void> report(ReviewModel review) async {
    if (!await requireLogin()) return;
    try {
      await ReviewService.report(review.id);
      SnackBarService.showSnackBar(tr('review.reportSuccess'));
    } catch (e) {
      SnackBarService.showSnackBar(AppException.from(e).message);
    }
  }

  Future<void> writeReview() async {
    if (!await requireLogin()) return;
    final result = await Get.toNamed(
      AppRoutes.writeReview,
      arguments: {'productId': productId, 'productName': productName},
    );
    if (result is ReviewModel) await load(silent: true);
  }
}
