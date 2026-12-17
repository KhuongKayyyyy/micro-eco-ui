import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/base/base_screen.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/components/general/global_app_bar.dart';
import 'package:ecommerce_app/components/general/global_search_bar.dart';
import 'package:ecommerce_app/components/product/product_category_item.dart';
import 'package:ecommerce_app/components/product/product_item.dart';
import 'package:ecommerce_app/common/utils/app_navigator_utils.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/model/product/product_catergory.dart';
import 'package:ecommerce_app/model/product/product_model.dart';
import 'package:ecommerce_app/screens/product/product_detail/components/purchase_widgets.dart';
import 'package:ecommerce_app/screens/product/product_list/components/product_banner.dart';
import 'package:ecommerce_app/screens/tab/home/home_screen_controller.dart';
import 'package:ecommerce_app/screens/tab/tab_controller.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Trans;
import 'package:skeletonizer/skeletonizer.dart';

class HomeScreen extends BaseScreen<HomeScreenController> {
  const HomeScreen({super.key});

  static const double _railItemWidth = 160;
  static const double _railHeight = 310;
  // Approximate height of the text area in a card; grows with the text scale.
  static const double _railTextExtra = 150;

  static const List<String> _bannerImages = [
    'https://cdn2.cellphones.com.vn/insecure/rs:fill:595:100/q:100/plain/https://dashboard.cellphones.com.vn/storage/Group2085661017.png',
    'https://cdn2.cellphones.com.vn/insecure/rs:fill:595:100/q:100/plain/https://dashboard.cellphones.com.vn/storage/oppo-find-n6-open-cate.png',
    'https://cdn2.cellphones.com.vn/insecure/rs:fill:595:100/q:100/plain/https://dashboard.cellphones.com.vn/storage/595x100_iPhone17ProMax_03.2026.png',
    'https://cdn2.cellphones.com.vn/insecure/rs:fill:595:100/q:100/plain/https://dashboard.cellphones.com.vn/storage/samsung-galaxy-a37-cate.png',
  ];

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(56),
      child: GlobalAppBar(
        title: context.tr("home.title"),
        tabType: TabType.home,
      ),
    );
  }

  @override
  Widget buildBody(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        buildHomeSearchBar(context),
        const Padding(
          padding: EdgeInsets.fromLTRB(10, 10, 10, 0),
          child: ProductBanner(imageUrls: _bannerImages, height: 100),
        ),
        buildProductCategories(context),
        buildRails(context),
      ],
    );
  }

  Widget buildHomeSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          Expanded(
            child: GlobalSearchBar(
              hintText: context.tr('home.searchHint'),
              // Root navigator: the overlay covers the bottom tab bar.
              onTap: () => Get.toNamed(AppRoutes.search),
            ),
          ),
          Container(
            width: 50,
            height: 50,
            margin: const EdgeInsets.only(left: 10),
            decoration: BoxDecoration(
              color: context.appColors.accent,
              borderRadius: AppRadii.mdAll,
            ),
            child: Icon(
              Icons.filter_list_rounded,
              color: context.appColors.onAccent,
            ),
          ),
        ],
      ),
    );
  }

  void _openCategory(BuildContext context, ProductCategory category) {
    AppNavigatorUtils.goToScreen(
      context,
      AppRoutes.productList,
      parameters: {'categoryId': category.id, 'categoryName': category.name},
    );
  }

  Widget buildProductCategories(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      margin: const EdgeInsets.only(top: 10),
      child: SizedBox(
        height: 40,
        child: Obx(() {
          if (controller.isLoadingCategories.value) {
            return ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              itemCount: 4,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, __) => const _CategoryChipSkeleton(width: 90),
            );
          }

          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.zero,
            itemCount: controller.categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final category = controller.categories[index];
              return ProductCategoryItem(
                category: category,
                onTap: () => _openCategory(context, category),
              );
            },
          );
        }),
      ),
    );
  }

  Widget buildRails(BuildContext context) {
    return Obx(() {
      if (controller.isLoadingCategories.value) {
        return _buildRailSection(
          context,
          title: '',
          loading: true,
          products: ProductModel.mockProducts,
        );
      }

      final categoriesError = controller.categoriesError.value;
      if (categoriesError != null) {
        return ProductMessageState(
          message: categoriesError,
          actionLabel: context.tr('common.retry'),
          onAction: controller.loadHome,
        );
      }

      // Touch the observables so the rails rebuild when a rail finishes loading.
      final loaded = controller.railProducts;
      final errors = controller.railErrors;

      return Column(
        children: [
          for (final category in controller.categories)
            _buildRailSection(
              context,
              title: category.name,
              loading: controller.isRailLoading(category.id),
              products: loaded[category.id] ?? ProductModel.mockProducts,
              error: errors[category.id],
              onRetry: () => controller.retryRail(category),
              onSeeAll: () => _openCategory(context, category),
            ),
        ],
      );
    });
  }

  Widget _buildRailSection(
    BuildContext context, {
    required String title,
    required bool loading,
    required List<ProductModel> products,
    String? error,
    VoidCallback? onRetry,
    VoidCallback? onSeeAll,
  }) {
    final header = Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: AppText(
              text: loading && title.isEmpty
                  ? 'home.loadingCategory'.tr()
                  : title,
              style: context.appText.titleLarge,
              fontWeight: FontWeight.w700,
              color: context.appColors.textPrimary,
              maxLines: 1,
            ),
          ),
          if (onSeeAll != null)
            InkWell(
              onTap: onSeeAll,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Align(
                  alignment: Alignment.centerRight,
                  widthFactor: 1,
                  child: AppText(
                    text: context.tr('home.viewAll'),
                    style: context.appText.bodySmall,
                    fontWeight: FontWeight.w600,
                    color: context.appColors.accent,
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    Widget rail;
    if (loading) {
      rail = _buildRailList(context, products: products, onTap: null);
    } else if (error != null && onRetry != null) {
      rail = ProductMessageState(
        message: error,
        actionLabel: context.tr('common.retry'),
        onAction: onRetry,
      );
    } else if (products.isEmpty) {
      rail = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: AppText(
          text: context.tr('home.noProducts'),
          style: context.appText.bodyMedium,
          color: context.appColors.textSecondary,
        ),
      );
    } else {
      rail = _buildRailList(
        context,
        products: products,
        onTap: (product) => controller.goToProductDetail(product.id),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Skeletonizer(enabled: loading, child: header),
        Skeletonizer(enabled: loading, child: rail),
      ],
    );
  }

  Widget _buildRailList(
    BuildContext context, {
    required List<ProductModel> products,
    required ValueChanged<ProductModel>? onTap,
  }) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      height: _railHeight + _railTextExtra * (textScale - 1),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: products.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final product = products[index];
          return SizedBox(
            width: _railItemWidth,
            child: ProductItem(
              product: product,
              onTap: onTap == null ? null : () => onTap(product),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryChipSkeleton extends StatelessWidget {
  const _CategoryChipSkeleton({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: context.appColors.surfaceMuted,
          borderRadius: AppRadii.lgAll,
        ),
      ),
    );
  }
}
