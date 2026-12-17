import 'package:ecommerce_app/common/utils/price_format.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:flutter/material.dart';

/// Rounded keyword chip used by the search overlay and the results empty
/// state. Optional [onRemove] shows a trailing close button.
class KeywordChip extends StatelessWidget {
  const KeywordChip({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.onRemove,
    this.removeTooltip,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final VoidCallback? onRemove;
  final String? removeTooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.surfaceMuted,
      borderRadius: AppRadii.lgAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.lgAll,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.minTouchTarget,
            maxWidth: 280,
          ),
          child: Padding(
            padding: EdgeInsets.only(left: 14, right: onRemove == null ? 14 : 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: AppSizes.iconSm, color: colors.textMuted),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: AppText(
                    text: label,
                    style: context.appText.bodyMedium,
                    color: colors.textPrimary,
                    maxLines: 1,
                  ),
                ),
                if (onRemove != null)
                  IconButton(
                    onPressed: onRemove,
                    tooltip: removeTooltip,
                    constraints: const BoxConstraints(
                      minWidth: AppSizes.minTouchTarget,
                      minHeight: AppSizes.minTouchTarget,
                    ),
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.close_rounded,
                      size: AppSizes.iconSm,
                      color: colors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Category tile of the 2-column grid: image + name.
class SearchCategoryTile extends StatelessWidget {
  const SearchCategoryTile({
    super.key,
    required this.name,
    required this.image,
    required this.onTap,
  });

  final String name;
  final String image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final placeholder = Icon(
      Icons.category_outlined,
      size: AppSizes.iconMd,
      color: colors.textMuted,
    );
    return Material(
      color: colors.surface,
      borderRadius: AppRadii.mdAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.mdAll,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: AppRadii.mdAll,
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: image.startsWith('http')
                    ? Image.network(
                        image,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => placeholder,
                      )
                    : placeholder,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppText(
                  text: name,
                  style: context.appText.bodyMedium,
                  color: colors.textPrimary,
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Product suggestion row: thumbnail, 2-line name and price.
class SuggestProductRow extends StatelessWidget {
  const SuggestProductRow({
    super.key,
    required this.name,
    required this.image,
    required this.onTap,
    this.price,
    this.listPrice,
  });

  final String name;
  final String image;
  final double? price;
  final double? listPrice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final text = context.appText;
    final placeholder = Container(color: colors.surfaceMuted);
    final hasPrice = price != null && price! > 0;
    final hasListPrice =
        hasPrice && listPrice != null && listPrice! > price!;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: AppRadii.smAll,
              child: Container(
                width: 56,
                height: 56,
                color: colors.surfaceMuted,
                padding: const EdgeInsets.all(4),
                child: image.startsWith('http')
                    ? Image.network(
                        image,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => placeholder,
                      )
                    : placeholder,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    text: name,
                    style: text.bodyMedium,
                    color: colors.textPrimary,
                    maxLines: 2,
                  ),
                  if (hasPrice) ...[
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        AppText(
                          text: formatPrice(price!),
                          style: text.bodySmall,
                          fontWeight: FontWeight.w700,
                          color: colors.price,
                        ),
                        if (hasListPrice)
                          AppText(
                            text: formatPrice(listPrice!),
                            style: text.labelSmall,
                            color: colors.textMuted,
                            textDecoration: TextDecoration.lineThrough,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
