import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/components/general/back_to_top_scope.dart';
import 'package:ecommerce_app/components/general/empty_state.dart';
import 'package:ecommerce_app/components/product/compare_tray.dart';
import 'package:ecommerce_app/components/product/product_item.dart';
import 'package:ecommerce_app/components/search/search_widgets.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/data/service/search_service.dart';
import 'package:ecommerce_app/model/product/product_model.dart';
import 'package:ecommerce_app/screens/product/product_list/product_list_page.dart';
import 'package:ecommerce_app/screens/search/search_results_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:skeletonizer/skeletonizer.dart';

/// Keyword search results: count, sort chips, ProductItem grid, load more.
class SearchResultsScreen extends GetView<SearchResultsController> {
  const SearchResultsScreen({super.key});

  static const Map<SearchSort, String> _sortKeys = {
    SearchSort.popular: 'search.sortPopular',
    SearchSort.priceAsc: 'search.sortPriceAsc',
    SearchSort.priceDesc: 'search.sortPriceDesc',
    SearchSort.newest: 'search.sortNewest',
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          tooltip: context.tr('common.back'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        titleSpacing: 0,
        title: Obx(
          () => Semantics(
            button: true,
            label: context.tr('search.editKeyword'),
            child: InkWell(
              onTap: controller.editKeyword,
              borderRadius: AppRadii.mdAll,
              child: Container(
                height: AppSizes.minTouchTarget,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: colors.surfaceMuted,
                  borderRadius: AppRadii.mdAll,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: AppSizes.iconMd,
                      color: colors.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AppText(
                        text: controller.keyword.value,
                        style: context.appText.bodyLarge,
                        color: colors.textPrimary,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const CompareTray(),
      body: SafeArea(
        top: false,
        child: BackToTopScope(
          controller: controller.scrollController,
          child: Obx(() {
            final loading = controller.isLoading.value;
            final error = controller.loadError.value;
            final items = controller.products.toList();
            final total = controller.totalElements.value;
            final selectedSort = controller.sort.value;
            final loadingMore = controller.isLoadingMore.value;
            final loadMoreFailed = controller.loadMoreFailed.value;
            final suggestions = controller.suggestions.toList();
            final keyword = controller.keyword.value;

            return CustomScrollView(
              controller: controller.scrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: AppSizes.minTouchTarget + 12,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                      children: [
                        for (final s in SearchSort.values)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(context.tr(_sortKeys[s]!)),
                              selected: selectedSort == s,
                              onSelected: loading
                                  ? null
                                  : (_) => controller.changeSort(s),
                              materialTapTargetSize:
                                  MaterialTapTargetSize.padded,
                              showCheckmark: false,
                              selectedColor: colors.accent,
                              backgroundColor: colors.surface,
                              side: BorderSide(
                                color: selectedSort == s
                                    ? colors.accent
                                    : colors.borderStrong,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: AppRadii.lgAll,
                              ),
                              labelStyle: context.appText.labelLarge?.copyWith(
                                color: selectedSort == s
                                    ? colors.onAccent
                                    : colors.textPrimary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (!loading && error == null && items.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: Semantics(
                        liveRegion: true,
                        child: AppText(
                          text: context.tr(
                            'search.resultCount',
                            namedArgs: {'count': '$total', 'keyword': keyword},
                          ),
                          style: context.appText.bodyMedium,
                          color: colors.textSecondary,
                          maxLines: 2,
                        ),
                      ),
                    ),
                  ),
                if (loading)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    sliver: Skeletonizer.sliver(
                      enabled: true,
                      child: SliverGrid(
                        gridDelegate: ProductListPage.productGridDelegate(
                          context,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => ProductItem(
                            product:
                                ProductModel.mockProducts[index %
                                    ProductModel.mockProducts.length],
                          ),
                          childCount: 6,
                        ),
                      ),
                    ),
                  )
                else if (error != null)
                  SliverFillRemaining(
                    hasScrollBody: true,
                    child: EmptyState(
                      icon: Icons.cloud_off_rounded,
                      title: context.tr('search.errorTitle'),
                      message: error,
                      actionLabel: context.tr('common.retry'),
                      onAction: controller.fetch,
                    ),
                  )
                else if (items.isEmpty) ...[
                  if (suggestions.isNotEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              text: context.tr('search.trySuggestions'),
                              style: context.appText.titleSmall,
                              color: colors.textPrimary,
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final k in suggestions)
                                  KeywordChip(
                                    label: k,
                                    icon: Icons.history_rounded,
                                    onTap: () => controller.searchAgain(k),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  SliverFillRemaining(
                    hasScrollBody: true,
                    child: EmptyState(
                      icon: Icons.search_off_rounded,
                      title: context.tr(
                        'search.noResultsTitle',
                        namedArgs: {'keyword': keyword},
                      ),
                      message: context.tr('search.noResultsMessage'),
                      actionLabel: context.tr('search.editKeyword'),
                      onAction: controller.editKeyword,
                    ),
                  ),
                ]
                else ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    sliver: SliverGrid(
                      gridDelegate: ProductListPage.productGridDelegate(
                        context,
                      ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final product = items[index];
                        return ProductItem(
                          product: product,
                          enableCompare: true,
                          onTap: () =>
                              controller.goToProductDetail(product.id),
                        );
                      }, childCount: items.length),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    sliver: SliverToBoxAdapter(
                      child: !controller.hasMore
                          ? const SizedBox.shrink()
                          : Center(
                              child: SizedBox(
                                height: AppSizes.minTouchTarget,
                                child: OutlinedButton(
                                  onPressed: loadingMore
                                      ? null
                                      : controller.loadMore,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: colors.accent,
                                    side: BorderSide(
                                      color: colors.borderStrong,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: AppRadii.mdAll,
                                    ),
                                  ),
                                  child: loadingMore
                                      ? SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: colors.accent,
                                          ),
                                        )
                                      : Text(
                                          context.tr(
                                            loadMoreFailed
                                                ? 'search.loadMoreRetry'
                                                : 'search.loadMore',
                                            namedArgs: {
                                              'count':
                                                  '${(total - items.length).clamp(0, total)}',
                                            },
                                          ),
                                        ),
                                ),
                              ),
                            ),
                    ),
                  ),
                ],
              ],
            );
          }),
        ),
      ),
    );
  }
}
