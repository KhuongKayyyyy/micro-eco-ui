import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/common/utils/price_format.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:flutter/material.dart';

/// One configuration tile (label = backend `configName`).
class ProductStorageOption {
  const ProductStorageOption({required this.label, required this.price});

  final String label;
  final double price;
}

class ProductColorOption {
  const ProductColorOption({
    required this.name,
    required this.image,
    required this.price,
    required this.outOfStock,
  });

  final String name;
  final String image;
  final double price;

  /// Stock is known to be 0: the tile looks disabled but stays selectable.
  final bool outOfStock;
}

class ProductVariantSection extends StatelessWidget {
  const ProductVariantSection({
    super.key,
    required this.storageOptions,
    required this.selectedStorageIndex,
    required this.onStorageTap,
    required this.colorOptions,
    required this.selectedColorIndex,
    required this.onColorTap,
  });

  final List<ProductStorageOption> storageOptions;
  final int selectedStorageIndex;
  final ValueChanged<int> onStorageTap;
  final List<ProductColorOption> colorOptions;
  final int selectedColorIndex;
  final ValueChanged<int> onColorTap;

  @override
  Widget build(BuildContext context) {
    if (storageOptions.isEmpty && colorOptions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (storageOptions.isNotEmpty) ...[
          AppText(
            text: context.tr('productDetail.storageVariants'),
            style: context.appText.bodySmall,
            fontWeight: FontWeight.w800,
            color: context.appColors.textPrimary,
          ),
          const SizedBox(height: 7),
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 7.0;
              final itemWidth = (constraints.maxWidth - (spacing * 2)) / 3;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (int i = 0; i < storageOptions.length; i++)
                    SizedBox(
                      width: itemWidth,
                      child: _StorageItem(
                        label: storageOptions[i].label,
                        price: storageOptions[i].price,
                        selected: i == selectedStorageIndex,
                        onTap: () => onStorageTap(i),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
        ],
        if (colorOptions.isNotEmpty) ...[
          AppText(
            text: context.tr('productDetail.colorVariants'),
            style: context.appText.bodySmall,
            fontWeight: FontWeight.w800,
            color: context.appColors.textPrimary,
          ),
          const SizedBox(height: 7),
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 7.0;
              final itemWidth = (constraints.maxWidth - spacing) / 2;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (int i = 0; i < colorOptions.length; i++)
                    SizedBox(
                      width: itemWidth,
                      child: _ColorItem(
                        option: colorOptions[i],
                        selected: i == selectedColorIndex,
                        onTap: () => onColorTap(i),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }
}

class _StorageItem extends StatelessWidget {
  const _StorageItem({
    required this.label,
    required this.price,
    required this.selected,
    this.onTap,
  });

  final String label;
  final double price;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.mdAll,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: AppMotion.duration(context, AppMotion.fast),
              curve: AppMotion.curve,
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.appColors.surface,
                borderRadius: AppRadii.mdAll,
                border: Border.all(
                  color: selected
                      ? context.appColors.danger
                      : context.appColors.borderStrong,
                  width: selected ? 2 : 1.2,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppText(
                    text: label,
                    style: context.appText.bodyMedium,
                    fontWeight: FontWeight.w700,
                    color: context.appColors.textPrimary,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                  ),
                  if (price > 0)
                    AppText(
                      text: formatPrice(price),
                      style: context.appText.labelSmall,
                      fontWeight: FontWeight.w500,
                      color: context.appColors.textSecondary,
                      maxLines: 1,
                    ),
                ],
              ),
            ),
            Positioned(
              top: -2,
              right: -2,
              child: AnimatedScale(
                scale: selected ? 1 : 0,
                duration: AppMotion.duration(context, AppMotion.fast),
                curve: AppMotion.curve,
                child: Container(
                  width: 17,
                  height: 17,
                  decoration: BoxDecoration(
                    color: context.appColors.danger,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(10),
                      bottomLeft: Radius.circular(8),
                    ),
                  ),
                  child: Icon(
                    Icons.check,
                    color: context.appColors.onAccent,
                    size: 11,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorItem extends StatelessWidget {
  const _ColorItem({required this.option, required this.selected, this.onTap});

  final ProductColorOption option;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final muted = option.outOfStock;
    final colors = context.appColors;
    return Semantics(
      button: true,
      selected: selected,
      label: muted
          ? '${option.name}, ${context.tr('productDetail.outOfStock')}'
          : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.mdAll,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: AppMotion.duration(context, AppMotion.fast),
              curve: AppMotion.curve,
              padding: const EdgeInsets.fromLTRB(7, 7, 7, 7),
              decoration: BoxDecoration(
                color: muted ? colors.surfaceMuted : colors.surface,
                borderRadius: AppRadii.mdAll,
                border: Border.all(
                  color: selected ? colors.danger : colors.border,
                  width: selected ? 2 : 1.2,
                ),
              ),
              child: Row(
                children: [
                  Opacity(
                    opacity: muted ? 0.45 : 1,
                    child: ClipRRect(
                    borderRadius: AppRadii.smAll,
                    child: Image.network(
                      option.image,
                      width: 31,
                      height: 31,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 31,
                        height: 31,
                        color: context.appColors.surfaceMuted,
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: context.appColors.textMuted,
                          size: 14,
                        ),
                      ),
                    ),
                  ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          text: option.name,
                          style: context.appText.labelMedium,
                          fontWeight: FontWeight.w700,
                          color: muted
                              ? colors.textMuted
                              : colors.textPrimary,
                          maxLines: 1,
                        ),
                        const SizedBox(height: 1),
                        AppText(
                          text: muted
                              ? context.tr('productDetail.outOfStock')
                              : formatPrice(option.price),
                          style: context.appText.labelMedium,
                          fontWeight: FontWeight.w500,
                          color: muted
                              ? colors.textMuted
                              : colors.textSecondary,
                          maxLines: 1,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: -2,
              right: -2,
              child: AnimatedScale(
                scale: selected ? 1 : 0,
                duration: AppMotion.duration(context, AppMotion.fast),
                curve: AppMotion.curve,
                child: Container(
                  width: 17,
                  height: 17,
                  decoration: BoxDecoration(
                    color: context.appColors.danger,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(8),
                      bottomLeft: Radius.circular(8),
                    ),
                  ),
                  child: Icon(
                    Icons.check,
                    color: context.appColors.onAccent,
                    size: 11,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
