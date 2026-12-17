import 'package:ecommerce_app/constants/app_config.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:get/get.dart';
import 'package:ecommerce_app/screens/tab/tab_controller.dart';
import 'package:ecommerce_app/data/service/product_service.dart';
import 'package:ecommerce_app/model/product/product_catergory.dart';
import 'package:ecommerce_app/model/product/product_model.dart';

class HomeScreenController extends GetxController {
  static const int railPageSize = 10;

  final isLoadingCategories = true.obs;
  final categories = <ProductCategory>[].obs;

  /// Localized error of the last categories load; null when it succeeded.
  final categoriesError = RxnString();

  /// Products per root category id. A missing key means "still loading".
  final railProducts = <String, List<ProductModel>>{}.obs;

  /// Localized error per root category id for rails that failed to load.
  final railErrors = <String, String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadHome();
  }

  Future<void> loadHome() async {
    await fetchProductCategories();
    await fetchRails();
  }

  Future<void> fetchProductCategories() async {
    isLoadingCategories.value = true;
    categoriesError.value = null;
    try {
      final result = await ProductService.getProductCategories();
      categories.assignAll(result);
    } catch (e) {
      categories.clear();
      categoriesError.value = AppException.from(e).message;
    } finally {
      isLoadingCategories.value = false;
    }
  }

  Future<void> fetchRails() async {
    railProducts.clear();
    railErrors.clear();
    await Future.wait(categories.map(_fetchRail));
  }

  /// Reloads a single rail after it failed.
  Future<void> retryRail(ProductCategory category) async {
    railProducts.remove(category.id);
    railErrors.remove(category.id);
    await _fetchRail(category);
  }

  Future<void> _fetchRail(ProductCategory category) async {
    List<ProductModel> items;
    try {
      final result = await ProductService.searchProduct(
        categoryId: category.id,
        page: 0,
        size: railPageSize,
      );
      items = result.items;
    } catch (e) {
      if (kUseMockData) {
        items = ProductModel.mockProducts.toList();
      } else {
        items = <ProductModel>[];
        railErrors[category.id] = AppException.from(e).message;
      }
    }
    railProducts[category.id] = items;
  }

  bool isRailLoading(String categoryId) =>
      !railProducts.containsKey(categoryId);

  void goToProductDetail(String productId) {
    Get.toNamed(AppRoutes.productDetail, parameters: {'productId': productId});
  }

  void navigateToNotificationScreen() {
    final tabController = Get.find<TabScreenController>();
    Get.toNamed(
      AppRoutes.notification,
      id: tabController.navigatorIdForTab(TabType.home),
    );
  }
}
