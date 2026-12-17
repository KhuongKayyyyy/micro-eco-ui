import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/navigation_payload_store.dart';
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/common/utils/auth_guard.dart';
import 'package:ecommerce_app/screens/tab/cart/cart_screen_controller.dart';
import 'package:ecommerce_app/screens/tab/tab_controller.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/product_service.dart';
import 'package:ecommerce_app/data/service/review_service.dart';
import 'package:ecommerce_app/model/product/product_detail_model.dart';
import 'package:ecommerce_app/model/review/review_model.dart';
import 'package:ecommerce_app/screens/product/product_detail/components/product_variant_section.dart';
import 'package:flutter/widgets.dart'
    show GlobalKey, ScrollController, Scrollable;
import 'package:get/get.dart' hide Trans;

/// Stock of the selected SKU as shown on the PDP.
enum ProductStockState { unknown, inStock, low, outOfStock }

class ProductDetailScreenController extends GetxController {
  /// Stock at or below this value shows "Only N left".
  static const int lowStockThreshold = 5;

  late final String productId;
  final isLoading = false.obs;
  final detail = Rxn<ProductDetailModel>();
  final selectedColorIndex = 0.obs;
  final selectedColorImage = RxnString();
  final errorMessage = RxnString();
  final scrollController = ScrollController();
  final descriptionKey = GlobalKey();
  final specsKey = GlobalKey();
  final reviewsKey = GlobalKey();

  /// Reviews of the shown product (unpaginated BE list, newest first).
  final reviews = <ReviewModel>[].obs;
  final reviewsLoading = false.obs;

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  void scrollToSection(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: AppMotion.duration(ctx, AppMotion.medium),
      curve: AppMotion.curve,
    );
  }

  @override
  void onInit() {
    super.onInit();
    final directParam = (Get.parameters['productId'] ?? '').trim();
    if (directParam.isNotEmpty) {
      productId = directParam;
    } else {
      final saved = Get.find<NavigationPayloadStore>().consume(
        AppRoutes.productDetail,
      );
      productId = (saved['productId'] ?? '').trim();
    }
    _loadDetail(productId);
  }

  /// Reloads the current product after an error (used by the retry action).
  Future<void> retry() => _loadDetail(detail.value?.id ?? productId);

  Future<void> _loadDetail(String id) async {
    if (id.isEmpty) {
      errorMessage.value = tr('productDetail.errorMissingId');
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;
    try {
      final data = await ProductService.getProductDetailById(id);
      detail.value = data;
      _resetColorSelection(data);
      loadReviews();
    } catch (e) {
      final error = AppException.from(e);
      errorMessage.value = (error.isNetwork || error.isNotFound)
          ? error.message
          : tr('productDetail.errorLoad');
    } finally {
      isLoading.value = false;
    }
  }

  /// Loads another configuration (e.g. storage size) of the same model.
  Future<void> onSelectConfig(int index) async {
    final d = detail.value;
    if (d == null || index < 0 || index >= d.configs.length) return;
    final target = d.configs[index];
    if (target.selected || target.productId == d.id) return;

    isLoading.value = true;
    errorMessage.value = null;
    try {
      final next = await ProductService.getProductDetailById(target.productId);
      detail.value = next;
      _resetColorSelection(next);
      loadReviews();
    } catch (_) {
      errorMessage.value = tr('productDetail.errorLoadVariant');
    } finally {
      isLoading.value = false;
    }
  }

  /// Loads the review list; failures keep the summary from the detail.
  Future<void> loadReviews() async {
    final id = detail.value?.id ?? productId;
    if (id.isEmpty) return;
    reviewsLoading.value = true;
    try {
      reviews.assignAll(await ReviewService.getProductReviews(id));
    } catch (_) {
      reviews.clear();
    } finally {
      reviewsLoading.value = false;
    }
  }

  Future<void> openAllReviews() async {
    final d = detail.value;
    if (d == null) return;
    await Get.toNamed(
      AppRoutes.reviews,
      arguments: {'productId': d.id, 'productName': d.name},
    );
    loadReviews();
  }

  Future<void> writeReview() async {
    final d = detail.value;
    if (d == null) return;
    if (!await requireLogin()) return;
    final result = await Get.toNamed(
      AppRoutes.writeReview,
      arguments: {'productId': d.id, 'productName': d.name},
    );
    if (result is ReviewModel) loadReviews();
  }

  void onSelectColor(int index) {
    final d = detail.value;
    if (d == null) return;
    if (index < 0 || index >= d.variants.length) return;
    selectedColorIndex.value = index;
    final image = d.variants[index].image.trim();
    selectedColorImage.value = image.isEmpty ? null : image;
  }

  List<ProductStorageOption> get storageOptions {
    final d = detail.value;
    if (d == null || d.configs.length < 2) return const [];
    return d.configs
        .map(
          (c) => ProductStorageOption(
            label: c.configName.trim().isEmpty ? d.name : c.configName,
            price: c.price,
          ),
        )
        .toList();
  }

  int get selectedStorageIndex {
    final d = detail.value;
    if (d == null) return 0;
    final i = d.configs.indexWhere((c) => c.selected);
    if (i >= 0) return i;
    final byId = d.configs.indexWhere((c) => c.productId == d.id);
    return byId >= 0 ? byId : 0;
  }

  List<ProductColorOption> get colorOptions {
    final d = detail.value;
    if (d == null || d.variants.isEmpty) return const [];
    return d.variants
        .map(
          (v) => ProductColorOption(
            name: v.color,
            image: v.image,
            price: v.price > 0 ? v.price : d.price,
            outOfStock: v.stockQuantity != null && v.stockQuantity! <= 0,
          ),
        )
        .toList();
  }

  ProductDetailVariant? get selectedVariant {
    final d = detail.value;
    if (d == null || d.variants.isEmpty) return null;
    final i = selectedColorIndex.value;
    return (i >= 0 && i < d.variants.length) ? d.variants[i] : d.variants.first;
  }

  double get displayPrice {
    final d = detail.value;
    if (d == null) return 0;
    final v = selectedVariant;
    if (v != null && v.price > 0) return v.price;
    return d.price;
  }

  /// List price shown struck-through when it is above [displayPrice].
  double? get originalPrice {
    final d = detail.value;
    if (d == null) return null;
    final v = selectedVariant;
    final list = (v != null && v.listPrice > 0) ? v.listPrice : d.listPrice;
    return list > displayPrice ? list : null;
  }

  /// Rounded discount percent for the badge (0 = no badge).
  int get discountPercent {
    final d = detail.value;
    if (d == null) return 0;
    final v = selectedVariant;
    if (v != null && v.price > 0 && v.listPrice > v.price) {
      return ((v.listPrice - v.price) * 100 / v.listPrice).round();
    }
    if (v != null && v.price > 0) return 0;
    return d.discountPercent > 0 ? d.discountPercent.round() : 0;
  }

  /// Stock of the selected SKU (or of the product when it has no SKU).
  int? get selectedStock {
    final d = detail.value;
    if (d == null) return null;
    final v = selectedVariant;
    return v != null ? v.stockQuantity : d.stockQuantity;
  }

  ProductStockState get stockState {
    final stock = selectedStock;
    if (stock == null) return ProductStockState.unknown;
    if (stock <= 0) return ProductStockState.outOfStock;
    if (stock <= lowStockThreshold) return ProductStockState.low;
    return ProductStockState.inStock;
  }

  /// False only when stock is known to be 0; unknown stock keeps buying on.
  bool get canPurchase => stockState != ProductStockState.outOfStock;

  Future<bool> _addCurrentToCart() async {
    final d = detail.value;
    if (d == null || !canPurchase) return false;
    if (!Get.isRegistered<CartScreenController>()) return false;
    final error = await Get.find<CartScreenController>().addToCart(
      productId: d.id,
      sku: selectedVariant?.sku ?? '',
    );
    if (error != null) {
      SnackBarService.showSnackBar(error.message);
      return false;
    }
    return true;
  }

  Future<void> addToCart() async {
    if (await _addCurrentToCart()) {
      SnackBarService.showSnackBar('productDetail.addedToCart'.tr());
    }
  }

  Future<void> buyNow() async {
    if (!await _addCurrentToCart()) return;
    if (Get.isRegistered<TabScreenController>()) {
      Get.find<TabScreenController>().updatePage(3);
    }
    Get.back();
  }

  /// Selects the first in-stock colour (first colour when none is known).
  void _resetColorSelection(ProductDetailModel d) {
    if (d.variants.isEmpty) {
      selectedColorIndex.value = 0;
      selectedColorImage.value = null;
      return;
    }
    final inStock = d.variants.indexWhere(
      (v) => v.stockQuantity == null || v.stockQuantity! > 0,
    );
    final index = inStock >= 0 ? inStock : 0;
    selectedColorIndex.value = index;
    final image = d.variants[index].image.trim();
    selectedColorImage.value = image.isEmpty ? null : image;
  }
}
