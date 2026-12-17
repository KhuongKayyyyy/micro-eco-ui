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

  const SearchSuggestProduct({
    required this.id,
    required this.name,
    required this.image,
    this.price,
  });
}

/// Sort options of the search results screen.
enum SearchSort { popular, priceAsc, priceDesc, newest }

/// Search endpoints.
///
/// Backend facts (verified in micro-eco-be):
/// - `products/search` (productService) has NO keyword parameter.
/// - `products/suggest?keyword=` returns up to 10 products whose name
///   contains the keyword (case-insensitive regex); items have id, text and
///   thumbnail but no price.
/// - `search/*` (searchService) reads the `search_documents` index which is
///   only filled through internal index endpoints, so it may be empty.
/// - `GET products` returns every product summary (id, image, name, price);
///   it is used as a fallback catalog for keyword results and prices.
class SearchService {
  static List<ProductModel>? _catalogCache;
  static DateTime? _catalogLoadedAt;
  static const Duration _catalogTtl = Duration(minutes: 5);

  static DioService get _dio => Get.find<DioService>();

  /// Product name suggestions from productService.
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

    Map<String, double> prices = const {};
    try {
      final catalog = await loadCatalog();
      prices = {for (final p in catalog) p.id: p.price};
    } catch (_) {
      // Prices are optional on suggestion rows.
    }

    return raw
        .whereType<Map>()
        .where((e) => (e['type'] ?? 'PRODUCT').toString() == 'PRODUCT')
        .map((e) {
          final id = (e['id'] ?? '').toString();
          return SearchSuggestProduct(
            id: id,
            name: (e['text'] ?? '').toString(),
            image: (e['thumbnail'] ?? '').toString(),
            price: prices[id],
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

  /// All product summaries, cached for a few minutes.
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

  /// Keyword search. Uses searchService first; when its index returns no
  /// result for the first page, falls back to an accent-insensitive match on
  /// the product catalog (sorted and paged on the client).
  static Future<ProductSearchResult> searchProducts({
    required String keyword,
    required SearchSort sort,
    required int page,
    required int size,
  }) async {
    final q = keyword.trim();
    final sortBy = switch (sort) {
      SearchSort.priceAsc || SearchSort.priceDesc => 'price',
      SearchSort.popular || SearchSort.newest => null,
    };
    final sortDirection = switch (sort) {
      SearchSort.priceAsc => 'asc',
      SearchSort.priceDesc || SearchSort.newest => 'desc',
      SearchSort.popular => null,
    };

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        baseUrl: AppEnv.apiBaseUrl,
        path: ApiPath.searchProducts,
        parameters: {
          'keyword': q,
          'page': page,
          'size': size,
          if (sortBy != null) 'sortBy': sortBy,
          if (sortDirection != null) 'sortDirection': sortDirection,
        },
      );
      final raw = response['items'];
      final items = raw is List
          ? raw
                .whereType<Map>()
                .map(
                  (e) => ProductModel.fromJson({
                    'id': e['productId'],
                    'name': e['name'],
                    'image': e['thumbnail'],
                    'price': e['price'],
                    'brand': e['brandName'],
                    'category': e['categoryName'],
                  }),
                )
                .where((e) => e.id.isNotEmpty)
                .toList()
          : <ProductModel>[];
      final total = response['total'];
      final totalElements = total is num ? total.toInt() : items.length;
      if (totalElements > 0 || page > 0) {
        return ProductSearchResult(
          items: items,
          totalElements: totalElements,
          isLastPage: (page + 1) * size >= totalElements,
        );
      }
    } catch (_) {
      // searchService down or unreachable: use the catalog fallback below.
    }

    return _searchCatalog(q, sort: sort, page: page, size: size);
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
    final matches = catalog.where((p) {
      final text = normalizeVietnameseForSearch('${p.name} ${p.description}');
      return tokens.every(text.contains);
    }).toList();

    switch (sort) {
      case SearchSort.priceAsc:
        // Items without a price (sold out / contact) go last.
        matches.sort((a, b) {
          final ap = a.price <= 0, bp = b.price <= 0;
          if (ap != bp) return ap ? 1 : -1;
          return a.price.compareTo(b.price);
        });
      case SearchSort.priceDesc:
        matches.sort((a, b) => b.price.compareTo(a.price));
      case SearchSort.newest:
        // Mongo ObjectIds grow with creation time.
        matches.sort((a, b) => b.id.compareTo(a.id));
      case SearchSort.popular:
        break;
    }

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
