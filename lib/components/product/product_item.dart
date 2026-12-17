import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/utils/price_format.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/model/product/product_model.dart';
import 'package:flutter/material.dart';

class ProductItem extends StatelessWidget {
  const ProductItem({
    super.key,
    required this.product,
    this.isFavorite = false,
    this.onFavoriteTap,
    this.onTap,
  });

  final ProductModel product;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;
  final VoidCallback? onTap;

  bool get _hasDiscount =>
      product.discountPrice > 0 && product.discountPrice < product.price;

  double get _displayPrice =>
      _hasDiscount ? product.discountPrice : product.price;

  int get _discountPercent => _hasDiscount
      ? ((1 - product.discountPrice / product.price) * 100).round()
      : 0;

  String get _promoText => (product.promoText ?? '').trim();

  Widget _buildImage(BuildContext context, String path) {
    final placeholder = Container(color: context.appColors.surfaceMuted);
    final isNetwork = path.startsWith('http://') || path.startsWith('https://');
    if (isNetwork) {
      return Image.network(
        path,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => placeholder,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return placeholder;
        },
      );
    }
    return Image.asset(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => placeholder,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final text = context.appText;
    final isOutOfStock = product.price == 0;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.lgAll,
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadii.lgAll,
          boxShadow: AppShadows.raised(colors.shadow),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The image takes the remaining height of the grid cell so the
              // card never overflows when name/price text grows.
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: AppRadii.mdAll,
                        child: Container(
                          color: colors.surfaceMuted,
                          padding: const EdgeInsets.all(10),
                          child: Center(
                            child: _buildImage(context, product.image),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _discountPercent > 0
                              ? colors.badgeDiscount
                              : colors.infoBg,
                          borderRadius: AppRadii.smAll,
                        ),
                        child: AppText(
                          text: _discountPercent > 0
                              ? '-$_discountPercent%'
                              : context.tr('productList.taxLabel'),
                          style: text.labelSmall,
                          fontWeight: FontWeight.w700,
                          color: _discountPercent > 0
                              ? colors.onBadgeDiscount
                              : colors.info,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: IconButton(
                        constraints: const BoxConstraints(
                          minWidth: AppSizes.minTouchTarget,
                          minHeight: AppSizes.minTouchTarget,
                        ),
                        padding: EdgeInsets.zero,
                        tooltip: context.tr(
                          isFavorite
                              ? 'productList.removeFavorite'
                              : 'productList.addFavorite',
                        ),
                        onPressed: onFavoriteTap,
                        icon: Container(
                          height: 32,
                          width: 32,
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: AppRadii.mdAll,
                            boxShadow: AppShadows.card(colors.shadow),
                          ),
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            size: AppSizes.iconSm,
                            color: colors.danger,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              AppText(
                text: product.name,
                style: text.titleMedium,
                color: colors.textPrimary,
                maxLines: 2,
              ),
              const SizedBox(height: 6),
              if (isOutOfStock)
                AppText(
                  text: context.tr('productList.outOfStock'),
                  style: text.bodySmall,
                  fontWeight: FontWeight.w700,
                  color: colors.textMuted,
                )
              else if (_hasDiscount)
                Row(
                  children: [
                    AppText(
                      text: formatPrice(_displayPrice),
                      style: text.bodySmall,
                      fontWeight: FontWeight.w700,
                      color: colors.price,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AppText(
                        text: formatPrice(product.price),
                        style: text.labelSmall,
                        fontWeight: FontWeight.w500,
                        color: colors.textMuted,
                        textDecoration: TextDecoration.lineThrough,
                        maxLines: 1,
                      ),
                    ),
                  ],
                )
              else
                AppText(
                  text: formatPrice(_displayPrice),
                  style: text.bodySmall,
                  fontWeight: FontWeight.w700,
                  color: colors.price,
                ),
              if (product.rating > 0 && product.reviewsCount > 0) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.star_rounded, size: 14, color: colors.star),
                    const SizedBox(width: 2),
                    Expanded(
                      child: AppText(
                        text:
                            '${product.rating.toStringAsFixed(1)} (${product.reviewsCount})',
                        style: text.labelSmall,
                        fontWeight: FontWeight.w500,
                        color: colors.textSecondary,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ],
              if (isOutOfStock || _promoText.isNotEmpty) ...[
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.promoBg,
                    borderRadius: AppRadii.smAll,
                  ),
                  child: AppText(
                    text: isOutOfStock
                        ? context.tr('productList.contactToBuy')
                        : _promoText,
                    style: text.labelSmall,
                    color: colors.promoFg,
                    maxLines: 2,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
