import 'package:ecommerce_app/constants/api_path.dart';
import 'package:ecommerce_app/constants/app_config.dart';
import 'package:ecommerce_app/constants/app_env.dart';
import 'package:ecommerce_app/data/dio/dio_service.dart';
import 'package:ecommerce_app/model/product/favorite_product.dart';
import 'package:ecommerce_app/data/service/product_category_service.dart';
import 'package:ecommerce_app/model/product/compare_model.dart';
import 'package:ecommerce_app/model/product/product_detail_model.dart';
import 'package:ecommerce_app/model/product/product_catergory.dart';
import 'package:ecommerce_app/model/product/product_model.dart';
import 'package:decimal/decimal.dart';
import 'package:get/get.dart';

class ProductSearchResult {
  final List<ProductModel> items;
  final int totalElements;
  final bool isLastPage;

  ProductSearchResult({
    required this.items,
    required this.totalElements,
    required this.isLastPage,
  });
}

class ProductService {
  static List<FavoriteProduct> getFavoriteProducts() {
    return FavoriteProduct.mockFavoriteProducts.toList();
    // return [];
  }

  static Future<List<ProductCategory>> getProductCategories() async {
    if (kUseMockData) {
      try {
        return await ProductCategoryService.getRootProductCategories();
      } catch (_) {
        await Future.delayed(const Duration(seconds: 2));
        return ProductCategory.electronicsRootCategories.toList();
      }
    }
    return ProductCategoryService.getRootProductCategories();
  }

  static Future<List<ProductModel>> getProducts(String categoryId) async {
    await Future.delayed(const Duration(seconds: 2));
    return ProductModel.mockProducts.toList();
  }

  static Future<ProductSearchResult> searchProduct({
    String? categoryId,
    String? brandId,
    String? keyword,
    Decimal? minPrice,
    Decimal? maxPrice,
    bool? available,
    int? page,
    int? size,
    String? sortBy,
    String? sortDirection,
    Map<String, String>? attributeQuery,
  }) async {
    final params = <String, dynamic>{
      if (categoryId != null && categoryId.trim().isNotEmpty)
        'categoryId': categoryId.trim(),
      if (brandId != null && brandId.trim().isNotEmpty)
        'brandId': brandId.trim(),
      if (keyword != null && keyword.trim().isNotEmpty)
        'keyword': keyword.trim(),
      if (minPrice != null) 'minPrice': minPrice.toString(),
      if (maxPrice != null) 'maxPrice': maxPrice.toString(),
      if (available != null) 'available': available,
      if (page != null) 'page': page,
      if (size != null) 'size': size,
      if (sortBy != null && sortBy.trim().isNotEmpty) 'sortBy': sortBy.trim(),
      if (sortDirection != null && sortDirection.trim().isNotEmpty)
        'sortDirection': sortDirection.trim(),
    };

    if (attributeQuery != null) {
      attributeQuery.forEach((key, value) {
        final k = key.trim();
        final v = value.trim();
        if (k.isEmpty || v.isEmpty) return;
        params[k] = v;
      });
    }

    final response = await Get.find<DioService>().get<Map<String, dynamic>>(
      baseUrl: AppEnv.apiBaseUrl,
      path: ApiPath.productSearch,
      parameters: params.isEmpty ? null : params,
    );

    final content = response['content'];
    final items = content is List
        ? content
              .whereType<Map<String, dynamic>>()
              .map(ProductModel.fromJson)
              .toList()
        : <ProductModel>[];

    final total = response['totalElements'];
    final totalElements = total is num
        ? total.toInt()
        : int.tryParse(total?.toString() ?? '') ?? items.length;
    final last = response['last'] == true;

    return ProductSearchResult(
      items: items,
      totalElements: totalElements,
      isLastPage: last,
    );
  }

  static Future<double> getHighestPrice({
    String? categoryId,
    String? brandId,
  }) async {
    final params = <String, dynamic>{};
    if (categoryId != null && categoryId.trim().isNotEmpty) {
      params['categoryId'] = categoryId.trim();
    }
    if (brandId != null && brandId.trim().isNotEmpty) {
      params['brandId'] = brandId.trim();
    }

    final response = await Get.find<DioService>().get<dynamic>(
      baseUrl: AppEnv.apiBaseUrl,
      path: ApiPath.productHighestPrice,
      parameters: params.isEmpty ? null : params,
    );

    // Be defensive: backend may return number or a wrapped object.
    if (response == null) return 0;
    if (response is num) return response.toDouble();
    if (response is Map) {
      final candidates = const ['maxPrice', 'highestPrice', 'value'];
      for (final key in candidates) {
        final v = response[key];
        if (v is num) return v.toDouble();
        if (v is String) return double.tryParse(v) ?? 0;
      }
    }

    return 0;
  }

  static Future<ProductDetailModel> getProductDetailById(String id) async {
    final safeId = id.trim();
    if (safeId.isEmpty) {
      throw Exception('Product id is empty');
    }

    final response = await Get.find<DioService>().get<Map<String, dynamic>>(
      baseUrl: AppEnv.apiBaseUrl,
      path: ApiPath.fill(ApiPath.productDetailById, {'id': safeId}),
    );

    return ProductDetailModel.fromJson(response);
  }

  /// `GET api/v1/products/compare?ids=a,b`. Unknown ids are dropped by the
  /// backend and the order is not guaranteed, so callers reorder by id.
  static Future<List<CompareProduct>> compareProducts(List<String> ids) async {
    final clean = ids.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (clean.isEmpty) return const [];

    final response = await Get.find<DioService>().get<Map<String, dynamic>>(
      baseUrl: AppEnv.apiBaseUrl,
      path: ApiPath.productCompare,
      parameters: {'ids': clean.join(',')},
    );

    return CompareProduct.listFromResponse(response);
  }
}
