import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:get/get.dart';
import 'package:ecommerce_app/screens/tab/tab_controller.dart';
import 'package:ecommerce_app/data/service/product_service.dart';
import 'package:ecommerce_app/model/product/product_catergory.dart';
import 'package:ecommerce_app/model/product/product_model.dart';

class HomeScreenController extends GetxController {
  static const int railPageSize = 10;

  final isLoadingCategories = true.obs;
  final categories = <ProductCategory>[].obs;

  /// Products per root category id. A missing key means "still loading".
  final railProducts = <String, List<ProductModel>>{}.obs;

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
    try {
      final result = await ProductService.getProductCategories();
      categories.assignAll(result);
    } catch (_) {
      categories.clear();
    } finally {
      isLoadingCategories.value = false;
    }
  }

  Future<void> fetchRails() async {
    railProducts.clear();
    await Future.wait(categories.map(_fetchRail));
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
    } catch (_) {
      items = ProductModel.mockProducts.toList();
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
