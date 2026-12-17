import 'package:ecommerce_app/common/services/recent_search_store.dart';
import 'package:ecommerce_app/common/utils/vietnamese_search_normalize.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/service/product_category_service.dart';
import 'package:ecommerce_app/data/service/search_service.dart';
import 'package:ecommerce_app/model/product/product_catergory.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class SearchOverlayController extends GetxController {
  static const Duration debounceDelay = Duration(milliseconds: 300);
  static const int maxSuggestedCategories = 6;

  final textController = TextEditingController();
  final focusNode = FocusNode();

  /// Current input (trimmed on use).
  final query = ''.obs;

  /// Query whose suggestions are shown (set after the debounce).
  final activeQuery = ''.obs;

  final recentSearches = <String>[].obs;
  final trending = <String>[].obs;
  final isLoadingTrending = true.obs;

  final rootCategories = <ProductCategory>[].obs;
  final allCategories = <ProductCategory>[].obs;
  final isLoadingCategories = true.obs;

  final keywordSuggestions = <String>[].obs;
  final isLoadingKeywords = false.obs;
  final productSuggestions = <SearchSuggestProduct>[].obs;
  final isLoadingProducts = false.obs;

  /// True when the product suggestions request failed.
  final productsFailed = false.obs;

  int _requestSeq = 0;
  Worker? _debounceWorker;

  bool get hasQuery => query.value.trim().isNotEmpty;

  /// Root and sub categories whose name matches the active query
  /// (accent-insensitive).
  List<ProductCategory> get suggestedCategories {
    final q = activeQuery.value.trim();
    if (q.isEmpty) return const [];
    final source = allCategories.isNotEmpty ? allCategories : rootCategories;
    return source
        .where((c) => matchesVietnameseSearch(c.name, q))
        .take(maxSuggestedCategories)
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    final initial = Get.arguments;
    if (initial is String && initial.trim().isNotEmpty) {
      textController.text = initial;
      query.value = initial;
      activeQuery.value = initial.trim();
    }
    _debounceWorker = debounce<String>(
      query,
      (value) => _loadSuggestions(value.trim()),
      time: debounceDelay,
    );
    _loadRecent();
    _loadTrending();
    _loadCategories();
    if (activeQuery.value.isNotEmpty) _loadSuggestions(activeQuery.value);
  }

  @override
  void onClose() {
    _debounceWorker?.dispose();
    textController.dispose();
    focusNode.dispose();
    super.onClose();
  }

  void onChanged(String value) {
    query.value = value;
    if (value.trim().isEmpty) {
      _requestSeq++;
      activeQuery.value = '';
      keywordSuggestions.clear();
      productSuggestions.clear();
      isLoadingKeywords.value = false;
      isLoadingProducts.value = false;
      productsFailed.value = false;
    } else {
      // Show the skeletons right away; the request starts after the debounce.
      isLoadingKeywords.value = true;
      isLoadingProducts.value = true;
    }
  }

  void clearInput() {
    textController.clear();
    onChanged('');
    focusNode.requestFocus();
  }

  Future<void> _loadRecent() async {
    try {
      recentSearches.assignAll(await RecentSearchStore.load());
    } catch (_) {
      recentSearches.clear();
    }
  }

  Future<void> _loadTrending() async {
    isLoadingTrending.value = true;
    try {
      trending.assignAll(await SearchService.trendingKeywords());
    } catch (_) {
      // Optional block: hidden when the service is down or empty.
      trending.clear();
    } finally {
      isLoadingTrending.value = false;
    }
  }

  Future<void> _loadCategories() async {
    isLoadingCategories.value = true;
    try {
      final roots = await ProductCategoryService.getRootProductCategories();
      rootCategories.assignAll(roots);
    } catch (_) {
      rootCategories.clear();
    } finally {
      isLoadingCategories.value = false;
    }
    try {
      allCategories.assignAll(
        await ProductCategoryService.getAllProductCategories(),
      );
    } catch (_) {
      allCategories.clear();
    }
  }

  Future<void> _loadSuggestions(String q) async {
    if (q.isEmpty) return;
    final seq = ++_requestSeq;
    activeQuery.value = q;
    isLoadingKeywords.value = true;
    isLoadingProducts.value = true;
    productsFailed.value = false;

    final productsFuture = SearchService.suggestProducts(q);
    final keywordsFuture = SearchService.suggestKeywords(
      q,
    ).catchError((_) => <String>[]);

    try {
      final products = await productsFuture;
      if (seq != _requestSeq) return;
      productSuggestions.assignAll(products);
    } catch (_) {
      if (seq != _requestSeq) return;
      productSuggestions.clear();
      productsFailed.value = true;
    } finally {
      if (seq == _requestSeq) isLoadingProducts.value = false;
    }

    final keywords = await keywordsFuture;
    if (seq != _requestSeq) return;
    // searchService index can be empty: fall back to product names.
    final merged = <String>[
      ...keywords,
      ...productSuggestions.map((e) => e.name),
    ];
    final seen = <String>{};
    keywordSuggestions.assignAll(
      merged.where((e) => seen.add(e.toLowerCase())).take(8),
    );
    isLoadingKeywords.value = false;
  }

  /// Retries the suggestions of the current query.
  void retrySuggestions() => _loadSuggestions(query.value.trim());

  Future<void> submit([String? keyword]) async {
    final value = (keyword ?? textController.text).trim();
    if (value.isEmpty) return;
    focusNode.unfocus();
    try {
      recentSearches.assignAll(await RecentSearchStore.add(value));
    } catch (_) {
      // Saving history is best effort.
    }
    Get.toNamed(AppRoutes.searchResults, arguments: value);
  }

  Future<void> removeRecent(String keyword) async {
    recentSearches.remove(keyword);
    try {
      recentSearches.assignAll(await RecentSearchStore.remove(keyword));
    } catch (_) {}
  }

  Future<void> clearRecent() async {
    recentSearches.clear();
    try {
      await RecentSearchStore.clear();
    } catch (_) {}
  }

  void openCategory(ProductCategory category) {
    focusNode.unfocus();
    Get.toNamed(
      AppRoutes.productList,
      parameters: {'categoryId': category.id, 'categoryName': category.name},
      preventDuplicates: false,
    );
  }

  void openProduct(String productId) {
    focusNode.unfocus();
    Get.toNamed(AppRoutes.productDetail, parameters: {'productId': productId});
  }
}
