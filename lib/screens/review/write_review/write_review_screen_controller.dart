import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/review_service.dart';
import 'package:flutter/widgets.dart' show TextEditingController;
import 'package:get/get.dart' hide Trans;

/// Write a review for one product. Arguments: `productId`, `productName`,
/// optional `orderId` (context only; the server decides verifiedPurchase).
/// Reviews are published at once; one review per user per product.
class WriteReviewScreenController extends GetxController {
  static const int minContentLength = 15;
  static const int maxContentLength = 2000;

  String productId = '';
  String productName = '';
  String orderId = '';

  final RxInt rating = 0.obs;
  final RxInt contentLength = 0.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool showErrors = false.obs;
  final contentController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      productId = (args['productId'] ?? '').toString().trim();
      productName = (args['productName'] ?? '').toString().trim();
      orderId = (args['orderId'] ?? '').toString().trim();
    }
    contentController.addListener(
      () => contentLength.value = contentController.text.trim().length,
    );
  }

  @override
  void onClose() {
    contentController.dispose();
    super.onClose();
  }

  void setRating(int value) => rating.value = value;

  bool get ratingValid => rating.value >= 1 && rating.value <= 5;

  /// Backend rule: content is empty or 15-2000 characters.
  bool get contentValid => isContentLengthValid(contentLength.value);

  static bool isContentLengthValid(int length) =>
      length == 0 ||
      (length >= minContentLength && length <= maxContentLength);

  Future<void> submit() async {
    if (isSubmitting.value) return;
    showErrors.value = true;
    if (productId.isEmpty) {
      SnackBarService.showSnackBar(tr('review.errorMissingProduct'));
      return;
    }
    if (!ratingValid || !contentValid) return;
    isSubmitting.value = true;
    try {
      final created = await ReviewService.create(
        productId: productId,
        rating: rating.value,
        content: contentController.text.trim(),
      );
      Get.back(result: created);
      SnackBarService.showSnackBar(tr('review.submitSuccess'));
    } catch (e) {
      final error = AppException.from(e);
      final String message;
      if (error.isConflict) {
        message = tr('review.errorAlreadyReviewed');
      } else if (error.isForbidden) {
        message = tr('review.errorNotPurchased');
      } else {
        message = error.message;
      }
      SnackBarService.showSnackBar(message);
    } finally {
      isSubmitting.value = false;
    }
  }
}
