import 'package:ecommerce_app/common/utils/vietnamese_search_normalize.dart';
import 'package:ecommerce_app/constants/api_path.dart';
import 'package:ecommerce_app/constants/app_env.dart';
import 'package:ecommerce_app/data/dio/dio_service.dart';
import 'package:ecommerce_app/data/service/product_service.dart';
import 'package:ecommerce_app/model/product/product_model.dart';
import 'package:get/get.dart';

/// One row of the "Suggested products" block.
class SearchSuggestProduct {
  final String id;
  final String name;
  final String image;
  final double? price;
  final double? listPrice;
  final String sku;

  const SearchSuggestProduct({
    required this.id,
    required this.name,
    required this.image,
    this.price,
    this.listPrice,
    this.sku = '',
  });
}

/// Sort options of the search results screen.
enum SearchSort { popular, priceAsc, priceDesc, newest }

double? _toDouble(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '');

/// Sorts keyword matches on the client (fallback path only). Items without a
/// price (sold out / contact) always go last for the price sorts.
List<ProductModel> sortSearchMatches(
  List<ProductModel> items,
  SearchSort sort,
) {
  final list = List<ProductModel>.of(items);
  int byPrice(ProductModel a, ProductModel b, {required bool asc}) {
    final ap = a.price <= 0, bp = b.price <= 0;
    if (ap != bp) return ap ? 1 : -1;
    return asc ? a.price.compareTo(b.price) : b.price.compareTo(a.price);
  }

  switch (sort) {
    case SearchSort.priceAsc:
      list.sort((a, b) => byPrice(a, b, asc: true));
    case SearchSort.priceDesc:
      list.sort((a, b) => byPrice(a, b, asc: false));
    case SearchSort.newest:
      // Mongo ObjectIds grow with creation time.
      list.sort((a, b) => b.id.compareTo(a.id));
    case SearchSort.popular:
      break;
  }
  return list;
}

/// Search endpoints.
///
/// Backend facts (verified in micro-eco-be):
/// - `products/search?keyword=` (productService) matches name and
///   description, case- and accent-insensitive, with paging and
///   `sortBy` in {id, name, price}. This is the main results path.
/// - `products/suggest?keyword=` returns up to 10 products with id, text,
///   thumbnail, price, listPrice and the cheapest sku.
/// - `search/*` (searchService) serves keyword suggestions and trending
///   keywords.
/// - `GET products` (full catalog) is only used as an offline fallback when
///   `products/search` fails.
class SearchService {
  static List<ProductModel>? _catalogCache;
  static DateTime? _catalogLoadedAt;
  static const Duration _catalogTtl = Duration(minutes: 5);

  static DioService get _dio => Get.find<DioService>();

  /// Product suggestions (with price) from productService.
  static Future<List<SearchSuggestProduct>> suggestProducts(
    String keyword,
  ) async {
    final q = keyword.trim();
    if (q.isEmpty) return const [];
    final response = await _dio.get<Map<String, dynamic>>(
      baseUrl: AppEnv.apiBaseUrl,
      path: ApiPath.productSuggest,
      parameters: {'keyword': q},
    );
    final raw = response['suggestions'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .where((e) => (e['type'] ?? 'PRODUCT').toString() == 'PRODUCT')
        .map((e) {
          return SearchSuggestProduct(
            id: (e['id'] ?? '').toString(),
            name: (e['text'] ?? '').toString(),
            image: (e['thumbnail'] ?? '').toString(),
            price: _toDouble(e['price']),
            listPrice: _toDouble(e['listPrice']),
            sku: (e['sku'] ?? '').toString(),
          );
        })
        .where((e) => e.id.isNotEmpty && e.name.isNotEmpty)
        .take(10)
        .toList();
  }

  /// Keyword suggestions from searchService (empty when the index is empty).
  static Future<List<String>> suggestKeywords(String keyword) async {
    final q = keyword.trim();
    if (q.isEmpty) return const [];
    final response = await _dio.get<Map<String, dynamic>>(
      baseUrl: AppEnv.apiBaseUrl,
      path: ApiPath.searchSuggest,
      parameters: {'keyword': q},
    );
    final raw = response['suggestions'];
    if (raw is! List) return const [];
    return raw
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toSet()
        .toList();
  }

  /// Most searched keywords (searchService). May be empty.
  static Future<List<String>> trendingKeywords() async {
    final response = await _dio.get<Map<String, dynamic>>(
      baseUrl: AppEnv.apiBaseUrl,
      path: ApiPath.searchTrendingKeywords,
    );
    final raw = response['items'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => (e['keyword'] ?? '').toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  /// All product summaries, cached for a few minutes (fallback only).
  static Future<List<ProductModel>> loadCatalog() async {
    final cached = _catalogCache;
    final loadedAt = _catalogLoadedAt;
    if (cached != null &&
        loadedAt != null &&
        DateTime.now().difference(loadedAt) < _catalogTtl) {
      return cached;
    }
    final response = await _dio.get<List<dynamic>>(
      baseUrl: AppEnv.apiBaseUrl,
      path: ApiPath.products,
    );
    final list = response
        .whereType<Map>()
        .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
        .where((e) => e.id.isNotEmpty)
        .toList();
    _catalogCache = list;
    _catalogLoadedAt = DateTime.now();
    return list;
  }

  /// Keyword search through `products/search?keyword=` (server-side paging
  /// and sort). Only when that call fails does it fall back to an
  /// accent-insensitive match on the cached catalog, sorted on the client.
  static Future<ProductSearchResult> searchProducts({
    required String keyword,
    required SearchSort sort,
    required int page,
    required int size,
  }) async {
    final q = keyword.trim();
    final sortBy = switch (sort) {
      SearchSort.priceAsc || SearchSort.priceDesc => 'price',
      SearchSort.newest => 'id',
      SearchSort.popular => null,
    };
    final sortDirection = switch (sort) {
      SearchSort.priceAsc => 'asc',
      SearchSort.priceDesc || SearchSort.newest => 'desc',
      SearchSort.popular => null,
    };

    try {
      return await ProductService.searchProduct(
        keyword: q,
        page: page,
        size: size,
        sortBy: sortBy,
        sortDirection: sortDirection,
      );
    } catch (_) {
      // productService search failed: use the catalog fallback below.
      return _searchCatalog(q, sort: sort, page: page, size: size);
    }
  }

  static Future<ProductSearchResult> _searchCatalog(
    String keyword, {
    required SearchSort sort,
    required int page,
    required int size,
  }) async {
    final catalog = await loadCatalog();
    final tokens = normalizeVietnameseForSearch(
      keyword,
    ).split(' ').where((e) => e.isNotEmpty).toList();
    final matches = sortSearchMatches(catalog.where((p) {
      final text = normalizeVietnameseForSearch('${p.name} ${p.description}');
      return tokens.every(text.contains);
    }).toList(), sort);

    final start = page * size;
    final pageItems = start >= matches.length
        ? <ProductModel>[]
        : matches.sublist(start, (start + size).clamp(0, matches.length));
    return ProductSearchResult(
      items: pageItems,
      totalElements: matches.length,
      isLastPage: start + size >= matches.length,
    );
  }
}
