import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/utils/price_format.dart';
import 'package:ecommerce_app/components/base/base_screen.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/components/general/back_to_top_scope.dart';
import 'package:ecommerce_app/components/general/global_app_bar.dart';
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
              ProductDetailHeader(
                detail: detail,
                selectedColorImage: controller.selectedColorImage.value,
              ),
              const SizedBox(height: 14),
              ProductVariantSection(
                storageOptions: controller.storageOptions,
                selectedStorageIndex: controller.selectedStorageIndex.value,
                onStorageTap: (index) {
                  controller.onSelectStorage(index);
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
                child: const ProductRatingSection(),
              ),
            ],
          ),
        ),
      );
    });
  }

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context) {
    return GlobalAppBar(title: context.tr('productDetail.title'));
  }

  @override
  Widget? buildBottomNavigationBar(BuildContext context) {
    return Obx(() {
      final detail = controller.detail.value;
      if (detail == null) return const SizedBox.shrink();
      return SafeArea(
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
                tooltip: context.tr('productDetail.addToCart'),
                onTap: controller.addToCart,
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 140,
                child: PurchaseFilledButton(
                  text: context.tr('productDetail.buyNow'),
                  onTap: controller.buyNow,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
