import 'package:ecommerce_app/constants/api_path.dart';
import 'package:ecommerce_app/constants/app_config.dart';
import 'package:ecommerce_app/constants/app_env.dart';
import 'package:ecommerce_app/data/dio/dio_service.dart';
import 'package:ecommerce_app/model/product/product_catergory.dart';
import 'package:get/get.dart';

class ProductCategoryService {
  static Future<List<ProductCategory>> getRootProductCategories() async {
    final response = await Get.find<DioService>().get<List<dynamic>>(
      baseUrl: AppEnv.apiBaseUrl,
      path: ApiPath.rootProductCategories,
    );
    return response
        .map((e) => ProductCategory.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// All categories (roots and sub-categories, with `parentId`).
  static Future<List<ProductCategory>> getAllProductCategories() async {
    final response = await Get.find<DioService>().get<List<dynamic>>(
      baseUrl: AppEnv.apiBaseUrl,
      path: ApiPath.productCategories,
    );
    return response
        .whereType<Map>()
        .map((e) => ProductCategory.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Future<ProductCategory?> getCategoryById(String id) async {
    final normalizedId = id.trim();
    if (normalizedId.isEmpty) return null;

    try {
      final response = await Get.find<DioService>().get<Map<String, dynamic>>(
        baseUrl: AppEnv.apiBaseUrl,
        path: ApiPath.fill(ApiPath.productCategoryById, {'id': normalizedId}),
      );
      return ProductCategory.fromJson(response);
    } catch (_) {
      if (!kUseMockData) return null;
      return ProductCategory.productCategories.firstWhereOrNull(
        (e) => e.id == normalizedId,
      );
    }
  }
}
