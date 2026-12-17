import 'package:ecommerce_app/common/services/recent_search_store.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/search_service.dart';
import 'package:ecommerce_app/model/product/product_model.dart';
import 'package:flutter/widgets.dart' show ScrollController;
import 'package:get/get.dart';

class SearchResultsController extends GetxController {
  static const int pageSize = 20;

  final keyword = ''.obs;
  final sort = SearchSort.popular.obs;
  final products = <ProductModel>[].obs;
  final totalElements = 0.obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final loadError = RxnString();
  final loadMoreFailed = false.obs;

  /// Recent keywords shown as suggestions on the empty state.
  final suggestions = <String>[].obs;

  final scrollController = ScrollController();

  int _page = 0;
  bool _isLastPage = true;
  int _seq = 0;

  bool get hasMore => !_isLastPage && products.length < totalElements.value;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    keyword.value = arg is String ? arg.trim() : '';
    fetch();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  Future<void> fetch() async {
    final seq = ++_seq;
    isLoading.value = true;
    loadError.value = null;
    loadMoreFailed.value = false;
    _page = 0;
    try {
      final result = await SearchService.searchProducts(
        keyword: keyword.value,
        sort: sort.value,
        page: 0,
        size: pageSize,
      );
      if (seq != _seq) return;
      products.assignAll(result.items);
      totalElements.value = result.totalElements;
      _isLastPage = result.isLastPage;
      if (result.items.isEmpty) await _loadSuggestions();
    } catch (e) {
      if (seq != _seq) return;
      products.clear();
      totalElements.value = 0;
      loadError.value = AppException.from(e).message;
    } finally {
      if (seq == _seq) isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || !hasMore) return;
    final seq = _seq;
    isLoadingMore.value = true;
    loadMoreFailed.value = false;
    try {
      final result = await SearchService.searchProducts(
        keyword: keyword.value,
        sort: sort.value,
        page: _page + 1,
        size: pageSize,
      );
      if (seq != _seq) return;
      _page += 1;
      final known = products.map((e) => e.id).toSet();
      products.addAll(result.items.where((e) => known.add(e.id)));
      totalElements.value = result.totalElements;
      _isLastPage = result.isLastPage || result.items.isEmpty;
    } catch (_) {
      if (seq == _seq) loadMoreFailed.value = true;
    } finally {
      isLoadingMore.value = false;
    }
  }

  void changeSort(SearchSort value) {
    if (sort.value == value) return;
    sort.value = value;
    if (scrollController.hasClients) scrollController.jumpTo(0);
    fetch();
  }

  Future<void> _loadSuggestions() async {
    try {
      final recent = await RecentSearchStore.load();
      suggestions.assignAll(
        recent
            .where((e) => e.toLowerCase() != keyword.value.toLowerCase())
            .take(6),
      );
    } catch (_) {
      suggestions.clear();
    }
  }

  /// Searches [value] again from the empty state.
  Future<void> searchAgain(String value) async {
    final q = value.trim();
    if (q.isEmpty) return;
    try {
      await RecentSearchStore.add(q);
    } catch (_) {}
    keyword.value = q;
    fetch();
  }

  /// Back to the overlay with the current keyword in the input.
  void editKeyword() => Get.back();

  void goToProductDetail(String productId) {
    Get.toNamed(AppRoutes.productDetail, parameters: {'productId': productId});
  }
}
