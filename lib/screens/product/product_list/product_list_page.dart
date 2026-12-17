import 'package:ecommerce_app/components/base/base_screen.dart';
import 'package:ecommerce_app/components/general/app_button.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/components/general/back_to_top_scope.dart';
import 'package:ecommerce_app/components/product/compare_tray.dart';
import 'package:ecommerce_app/components/product/product_item.dart';
import 'package:ecommerce_app/model/product/product_model.dart';
import 'package:ecommerce_app/screens/product/product_detail/components/purchase_widgets.dart';
import 'package:ecommerce_app/screens/product/product_list/components/brand_in_category_list.dart';
import 'package:ecommerce_app/screens/product/product_list/components/filter_list.dart';
import 'package:ecommerce_app/screens/product/product_list/article_webview_page.dart';
import 'package:ecommerce_app/screens/product/product_list/components/article_list.dart';
import 'package:ecommerce_app/screens/product/product_list/components/criteria_list.dart';
import 'package:ecommerce_app/screens/product/product_list/components/faq_section.dart';
import 'package:ecommerce_app/screens/product/product_list/components/filter_pop_up.dart';
import 'package:ecommerce_app/screens/product/product_list/components/price_filter_pop_up.dart';
import 'package:ecommerce_app/screens/product/product_list/components/product_banner.dart';
import 'package:ecommerce_app/screens/product/product_list/components/usage_need_list.dart';
import 'package:ecommerce_app/screens/product/product_list/product_list_page_controller.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ProductListPage extends BaseScreen<ProductListPageController> {
  const ProductListPage({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context) {
    return AppBar(
      title: AppText(
        text: tr('productList.title'),
        style: context.appText.titleLarge,
        fontWeight: FontWeight.w700,
      ),
      centerTitle: true,
    );
  }

  /// Compare tray sits under the content, above the tab bar.
  @override
  Widget? buildBottomNavigationBar(BuildContext context) {
    return const CompareTray();
  }

  @override
  Widget buildBody(BuildContext context) {
    return Obx(
      () => BackToTopScope(
        controller: controller.scrollController,
        child: CustomScrollView(
          controller: controller.scrollController,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ProductBanner(
                      imageUrls: [
                        'https://cdn2.cellphones.com.vn/insecure/rs:fill:595:100/q:100/plain/https://dashboard.cellphones.com.vn/storage/Group2085661017.png',
                        'https://cdn2.cellphones.com.vn/insecure/rs:fill:595:100/q:100/plain/https://dashboard.cellphones.com.vn/storage/oppo-find-n6-open-cate.png',
                        'https://cdn2.cellphones.com.vn/insecure/rs:fill:595:100/q:100/plain/https://dashboard.cellphones.com.vn/storage/595x100_iPhone17ProMax_03.2026.png',
                        'https://cdn2.cellphones.com.vn/insecure/rs:fill:595:100/q:100/plain/https://dashboard.cellphones.com.vn/storage/x8d-cate.png',
                        'https://cdn2.cellphones.com.vn/insecure/rs:fill:595:100/q:100/plain/https://dashboard.cellphones.com.vn/storage/595x100_iPhone17ProMax_03.2026.png',
                        'https://cdn2.cellphones.com.vn/insecure/rs:fill:595:100/q:100/plain/https://dashboard.cellphones.com.vn/storage/samsung-galaxy-a37-cate.png',
                        'https://cdn2.cellphones.com.vn/insecure/rs:fill:595:100/q:100/plain/https://dashboard.cellphones.com.vn/storage/595x100_open_iPhone%2017e.png',
                        'https://cdn2.cellphones.com.vn/insecure/rs:fill:595:100/q:100/plain/https://dashboard.cellphones.com.vn/storage/Xiaomi17ultra_cate.png',
                      ],
                    ),
                    AppText(
                      text: controller.currentHeaderLabel,
                      style: context.appText.displaySmall,
                      fontWeight: FontWeight.w700,
                      color: context.appColors.textPrimary,
                      textAlign: TextAlign.left,
                    ),
                    if (!controller.hasSelectedBrand)
                      const BrandInCategoryList(),
                    const SizedBox(height: 12),
                    UsageNeedList(
                      selected:
                          controller.appliedAttributes[ProductFilterQueryKeys
                              .usageNeeds] ??
                          const [],
                      onToggle: controller.toggleUsageNeed,
                    ),
                    const SizedBox(height: 12),
                    CriteriaList(
                      isByPriceSelected:
                          controller.minPrice.value != null &&
                          controller.maxPrice.value != null,
                      isReadySelected: controller.availableOnly.value,
                      onByPriceTap: () async {
                        final range = await Get.bottomSheet<PriceRange>(
                          PriceFilterPopUp(
                            categoryId: controller.categoryId.value,
                            brandId: controller.brandId.value,
                            initialMinPrice: controller.minPrice.value,
                            initialMaxPrice: controller.maxPrice.value,
                          ),
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          enterBottomSheetDuration: AppMotion.duration(
                            context,
                            AppMotion.medium,
                          ),
                          exitBottomSheetDuration: AppMotion.duration(
                            context,
                            AppMotion.fast,
                          ),
                        );

                        if (range != null) {
                          // Apply only price range here. Keep sort direction as-is.
                          controller.applyPriceRange(
                            range,
                            controller.priceSortState.value,
                          );
                        }
                      },
                      onReadyTap: controller.toggleAvailableOnly,
                    ),
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _PinnedHeaderDelegate(
                height: _filterBarHeight,
                child: FilterList(
                  initialValue: controller.selectedFilter.value,
                  hasActiveFilters: controller.showFilterBarBadge,
                  onFilterTap: () async {
                    controller.selectFilterTabOnly();
                    await Get.bottomSheet<void>(
                      FilterPopUp(
                        categoryId: controller.categoryId.value,
                        brandId: controller.brandId.value,
                        initialMinPrice: controller.minPrice.value,
                        initialMaxPrice: controller.maxPrice.value,
                        initialAvailableOnly: controller.availableOnly.value,
                        initialAttributes: controller.appliedAttributesSnapshot,
                        onApply: controller.applyFilterSheet,
                      ),
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      enterBottomSheetDuration: AppMotion.duration(
                        context,
                        AppMotion.medium,
                      ),
                      exitBottomSheetDuration: AppMotion.duration(
                        context,
                        AppMotion.fast,
                      ),
                    );
                  },
                  onChanged: controller.onSelectFilter,
                ),
              ),
            ),
            if (controller.isLoading.value)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                sliver: Skeletonizer.sliver(
                  enabled: true,
                  child: SliverGrid(
                    gridDelegate: productGridDelegate(context),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final product =
                          ProductModel.mockProducts[index %
                              ProductModel.mockProducts.length];
                      return ProductItem(product: product);
                    }, childCount: 6),
                  ),
                ),
              )
            else if (controller.products.isEmpty &&
                controller.loadError.value != null)
              SliverToBoxAdapter(
                child: ProductMessageState(
                  message: controller.loadError.value!,
                  actionLabel: tr('common.retry'),
                  onAction: () => controller.fetchProducts(reset: true),
                ),
              )
            else if (controller.products.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: AppText(
                    text: tr('productList.noProducts'),
                    style: context.appText.bodyMedium,
                    color: context.appColors.textSecondary,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                sliver: SliverGrid(
                  gridDelegate: productGridDelegate(context),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final product = controller.products[index];
                    return ProductItem(
                      product: product,
                      enableCompare: true,
                      onTap: () => controller.goToProductDetail(product.id),
                    );
                  }, childCount: controller.products.length),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!controller.isLoading.value &&
                        controller.hasMoreProducts) ...[
                      const SizedBox(height: 14),
                      AppButton(
                        text: controller.isLoadingMore.value
                            ? 'Loading...'
                            : 'See ${controller.remainingProductsCount} more products',
                        onTap: controller.isLoadingMore.value
                            ? () {}
                            : controller.loadMoreProducts,
                        disabled: controller.isLoadingMore.value,
                        borderRadius: 10,
                        height: 44,
                        color: context.appColors.surface,
                        disableColor: context.appColors.border,
                        textColor: context.appColors.accent,
                        disableTextColor: context.appColors.textMuted,
                        border: Border.all(
                          color: context.appColors.borderStrong,
                        ),
                        style: context.appText.bodyMedium,
                        fontWeight: FontWeight.w600,
                      ),
                    ],
                    const SizedBox(height: 20),
                    if (controller.isLoadingArticles.value)
                      Skeletonizer(
                        enabled: true,
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: 4,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.86,
                              ),
                          itemBuilder: (context, index) => Container(
                            decoration: BoxDecoration(
                              color: context.appColors.surface,
                              borderRadius: AppRadii.mdAll,
                            ),
                            height: 180,
                          ),
                        ),
                      )
                    else
                      ArticleList(
                        articles: controller.articles,
                        onSeeAllTap: () {
                          Get.to(
                            () => const ArticleWebViewPage(
                              url: 'https://cellphones.com.vn/sforum',
                              title: 'Sforum',
                            ),
                          );
                        },
                        onArticleTap: (article) {
                          final link = article.link.trim();
                          if (link.isEmpty) return;
                          final uri = Uri.tryParse(link);
                          if (uri == null) return;
                          Get.to(
                            () => ArticleWebViewPage(
                              url: uri.toString(),
                              title: article.name,
                            ),
                          );
                        },
                      ),
                    const SizedBox(height: 24),
                    const FaqSection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const double _filterBarHeight = 47;

  // Fixed card height that grows with the text scale to avoid overflow.
  // Shared with SearchResultsScreen.
  static SliverGridDelegate productGridDelegate(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final itemWidth = (width - 32 - 12) / 2;
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      mainAxisExtent: itemWidth / 0.5 + 150 * (textScale - 1),
    );
  }
}

class _PinnedHeaderDelegate extends SliverPersistentHeaderDelegate {
  _PinnedHeaderDelegate({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(height: height, child: child);
  }

  @override
  bool shouldRebuild(covariant _PinnedHeaderDelegate oldDelegate) => true;
}
