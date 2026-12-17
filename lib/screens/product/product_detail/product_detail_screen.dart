import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/compare_controller.dart';
import 'package:ecommerce_app/common/utils/price_format.dart';
import 'package:ecommerce_app/components/base/base_screen.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/components/general/back_to_top_scope.dart';
import 'package:ecommerce_app/components/general/global_app_bar.dart';
import 'package:ecommerce_app/components/product/compare_tray.dart';
import 'package:ecommerce_app/model/product/compare_model.dart';
import 'package:ecommerce_app/model/product/product_detail_model.dart';
import 'package:ecommerce_app/screens/product/product_detail/components/product_detail_header.dart';
import 'package:ecommerce_app/screens/product/product_detail/components/product_rating_section.dart';
import 'package:ecommerce_app/screens/product/product_detail/components/purchase_widgets.dart';
import 'package:ecommerce_app/screens/product/product_detail/components/product_technical_info_table.dart';
import 'package:ecommerce_app/screens/product/product_detail/components/product_variant_section.dart';
import 'package:ecommerce_app/screens/product/product_detail/product_detail_screen_controller.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProductDetailScreen extends BaseScreen<ProductDetailScreenController> {
  const ProductDetailScreen({super.key});

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final error = controller.errorMessage.value;
      if (error != null) {
        return ProductMessageState(
          message: error,
          actionLabel: context.tr('common.retry'),
          onAction: controller.retry,
        );
      }

      final detail = controller.detail.value;
      if (detail == null) {
        return ProductMessageState(
          message: context.tr('productDetail.noData'),
          actionLabel: context.tr('common.retry'),
          onAction: controller.retry,
        );
      }

      return BackToTopScope(
        controller: controller.scrollController,
        child: SingleChildScrollView(
          controller: controller.scrollController,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Builder(
                builder: (context) {
                  final compare = Get.find<CompareController>();
                  return Obx(() {
                    final inCompare = compare.items.any(
                      (e) => e.productId == detail.id,
                    );
                    return ProductDetailHeader(
                      detail: detail,
                      selectedColorImage: controller.selectedColorImage.value,
                      isInCompare: inCompare,
                      onSpecsTap: () =>
                          controller.scrollToSection(controller.specsKey),
                      onCompareTap: () => compare.toggle(_compareItem(detail)),
                    );
                  });
                },
              ),
              const SizedBox(height: 8),
              ProductPriceStockBlock(
                price: controller.displayPrice,
                originalPrice: controller.originalPrice,
                discountPercent: controller.discountPercent,
                stockState: controller.stockState,
                stock: controller.selectedStock,
                warrantyMonths: detail.warrantyMonths,
              ),
              const SizedBox(height: 14),
              ProductVariantSection(
                storageOptions: controller.storageOptions,
                selectedStorageIndex: controller.selectedStorageIndex,
                onStorageTap: (index) {
                  controller.onSelectConfig(index);
                },
                colorOptions: controller.colorOptions,
                selectedColorIndex: controller.selectedColorIndex.value,
                onColorTap: controller.onSelectColor,
              ),
              const SizedBox(height: 14),
              ProductSectionTabs(
                labels: [
                  context.tr('productDetail.tabDescription'),
                  context.tr('productDetail.tabSpecs'),
                  context.tr('productDetail.tabReviews'),
                ],
                onTaps: [
                  () => controller.scrollToSection(controller.descriptionKey),
                  () => controller.scrollToSection(controller.specsKey),
                  () => controller.scrollToSection(controller.reviewsKey),
                ],
              ),
              const SizedBox(height: 14),
              if (detail.description.trim().isNotEmpty) ...[
                KeyedSubtree(
                  key: controller.descriptionKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        text: context.tr('productDetail.tabDescription'),
                        style: context.appText.titleMedium,
                        fontWeight: FontWeight.w700,
                        color: context.appColors.textPrimary,
                      ),
                      const SizedBox(height: 6),
                      AppText(
                        text: detail.description,
                        style: context.appText.bodyMedium,
                        color: context.appColors.textSecondary,
                        textAlign: TextAlign.left,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ] else
                SizedBox.shrink(key: controller.descriptionKey),
              KeyedSubtree(
                key: controller.specsKey,
                child: ProductTechnicalInfoTable(attributes: detail.attributes),
              ),
              const SizedBox(height: 14),
              KeyedSubtree(
                key: controller.reviewsKey,
                child: Obx(() {
                  final reviews = controller.reviews.toList();
                  final reviewsLoading = controller.reviewsLoading.value;
                  return ProductRatingSection(
                    averageRating: detail.averageRating,
                    totalReviews: detail.totalReviews,
                    reviews: reviews,
                    reviewsLoading: reviewsLoading,
                    onSeeAll: controller.openAllReviews,
                    onWrite: controller.writeReview,
                  );
                }),
              ),
            ],
          ),
        ),
      );
    });
  }

  CompareTrayItem _compareItem(ProductDetailModel detail) {
    return CompareTrayItem(
      productId: detail.id,
      name: detail.name,
      image: detail.images.isNotEmpty ? detail.images.first : '',
      price: controller.displayPrice,
      categoryId: detail.category?.id,
    );
  }

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context) {
    return GlobalAppBar(title: context.tr('productDetail.title'));
  }

  @override
  Widget? buildBottomNavigationBar(BuildContext context) {
    return Obx(() {
      final detail = controller.detail.value;
      // Read the selection on every branch so this Obx always subscribes.
      controller.selectedColorIndex.value;
      if (detail == null) return const SizedBox.shrink();
      final canPurchase = controller.canPurchase;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Compare tray sits above the sticky purchase bar.
          const CompareTray(safeAreaBottom: false),
          SafeArea(
            top: false,
            child: Container(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
          decoration: BoxDecoration(
            color: context.appColors.surface,
            border: Border(top: BorderSide(color: context.appColors.border)),
            borderRadius: AppRadii.sheetTop,
            boxShadow: AppShadows.bar(context.appColors.shadow),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      text: formatPrice(controller.displayPrice),
                      style: context.appText.titleLarge,
                      fontWeight: FontWeight.w700,
                      color: context.appColors.price,
                      maxLines: 1,
                    ),
                    if (controller.originalPrice != null)
                      AppText(
                        text: formatPrice(controller.originalPrice!),
                        style: context.appText.labelMedium,
                        fontWeight: FontWeight.w500,
                        color: context.appColors.textMuted,
                        textDecoration: TextDecoration.lineThrough,
                        maxLines: 1,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              PurchaseIconButton(
                icon: Icons.add_shopping_cart_outlined,
                tooltip: canPurchase
                    ? context.tr('productDetail.addToCart')
                    : context.tr('productDetail.outOfStock'),
                onTap: canPurchase ? controller.addToCart : null,
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 140,
                child: PurchaseFilledButton(
                  text: canPurchase
                      ? context.tr('productDetail.buyNow')
                      : context.tr('productDetail.outOfStock'),
                  onTap: canPurchase ? controller.buyNow : null,
                ),
              ),
            ],
          ),
            ),
          ),
        ],
      );
    });
  }
}

/// Price row (sale price, struck list price, -X% badge), stock label and
/// warranty chip for the selected configuration and colour.
class ProductPriceStockBlock extends StatelessWidget {
  const ProductPriceStockBlock({
    super.key,
    required this.price,
    required this.originalPrice,
    required this.discountPercent,
    required this.stockState,
    required this.stock,
    required this.warrantyMonths,
  });

  final double price;
  final double? originalPrice;
  final int discountPercent;
  final ProductStockState stockState;
  final int? stock;
  final int warrantyMonths;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final text = context.appText;

    String? stockLabel;
    Color stockColor = colors.successText;
    IconData stockIcon = Icons.check_circle_outline_rounded;
    switch (stockState) {
      case ProductStockState.inStock:
        stockLabel = context.tr('productDetail.inStock');
      case ProductStockState.low:
        stockLabel = context.tr(
          'productDetail.lowStock',
          namedArgs: {'count': '${stock ?? 0}'},
        );
        stockColor = colors.warningText;
        stockIcon = Icons.error_outline_rounded;
      case ProductStockState.outOfStock:
        stockLabel = context.tr('productDetail.outOfStock');
        stockColor = colors.dangerText;
        stockIcon = Icons.remove_shopping_cart_outlined;
      case ProductStockState.unknown:
        stockLabel = null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            AppText(
              text: formatPrice(price),
              style: text.titleLarge,
              fontWeight: FontWeight.w700,
              color: colors.price,
              maxLines: 1,
            ),
            if (originalPrice != null)
              AppText(
                text: formatPrice(originalPrice!),
                style: text.labelMedium,
                fontWeight: FontWeight.w500,
                color: colors.textMuted,
                textDecoration: TextDecoration.lineThrough,
                maxLines: 1,
              ),
            if (discountPercent > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.badgeDiscount,
                  borderRadius: AppRadii.smAll,
                ),
                child: AppText(
                  text: '-$discountPercent%',
                  style: text.labelSmall,
                  fontWeight: FontWeight.w700,
                  color: colors.onBadgeDiscount,
                ),
              ),
          ],
        ),
        if (stockLabel != null || warrantyMonths > 0) ...[
          const SizedBox(height: 6),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              if (stockLabel != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(stockIcon, size: AppSizes.iconSm, color: stockColor),
                    const SizedBox(width: 4),
                    AppText(
                      text: stockLabel,
                      style: text.labelMedium,
                      fontWeight: FontWeight.w600,
                      color: stockColor,
                    ),
                  ],
                ),
              if (warrantyMonths > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: colors.infoBg,
                    borderRadius: AppRadii.smAll,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        size: AppSizes.iconSm,
                        color: colors.info,
                      ),
                      const SizedBox(width: 4),
                      AppText(
                        text: context.tr(
                          'productDetail.warrantyMonths',
                          namedArgs: {'count': '$warrantyMonths'},
                        ),
                        style: text.labelSmall,
                        fontWeight: FontWeight.w600,
                        color: colors.info,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
