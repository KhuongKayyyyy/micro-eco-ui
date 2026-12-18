import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/utils/price_format.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/components/general/quantity_stepper.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/model/cart/cart_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class CartItemComponent extends StatelessWidget {
  final CartItemModel item;
  final VoidCallback? onDelete;
  final VoidCallback? onToggleSelect;
  final VoidCallback? onIncreaseQty;
  final VoidCallback? onDecreaseQty;

  const CartItemComponent({
    super.key,
    required this.item,
    this.onDelete,
    this.onToggleSelect,
    this.onIncreaseQty,
    this.onDecreaseQty,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final soldOut = item.soldOut;
    return Slidable(
      key: ValueKey(item.itemId),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25,
        children: [
          SlidableAction(
            onPressed: (_) => onDelete?.call(),
            backgroundColor: colors.danger,
            foregroundColor: colors.onBadgeDiscount,
            icon: Icons.delete_outline_rounded,
            label: tr('cart.remove'),
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(AppRadii.lg),
            ),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(4, 10, 8, 10),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadii.lgAll,
          border: Border.all(color: colors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: AppSizes.minTouchTarget,
              height: AppSizes.minTouchTarget,
              child: Tooltip(
                message: tr('cart.select'),
                child: Checkbox(
                  value: soldOut ? false : item.selected,
                  onChanged: soldOut ? null : (_) => onToggleSelect?.call(),
                  activeColor: colors.accent,
                  checkColor: colors.onAccent,
                ),
              ),
            ),
            Opacity(
              opacity: soldOut ? 0.5 : 1,
              child: ClipRRect(
                borderRadius: AppRadii.mdAll,
                child: _CartImage(url: item.thumbnail),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    text: item.name,
                    style: context.appText.titleMedium,
                    color: soldOut ? colors.textMuted : colors.textPrimary,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 4),
                  if (soldOut)
                    AppText(
                      text: tr('cart.soldOut'),
                      style: context.appText.bodyMedium,
                      fontWeight: FontWeight.w700,
                      color: colors.dangerText,
                    )
                  else ...[
                    AppText(
                      text: formatPrice(item.unitPrice),
                      style: context.appText.titleMedium,
                      fontWeight: FontWeight.w800,
                      color: colors.price,
                    ),
                    if (item.quantity > 1)
                      AppText(
                        text: formatPrice(item.lineTotal),
                        style: context.appText.bodyMedium,
                        color: colors.textMuted,
                      ),
                    if (item.exceedsStock)
                      AppText(
                        text: tr('cart.onlyLeft', namedArgs: {
                          'count': '${item.availableQuantity}',
                        }),
                        style: context.appText.bodySmall,
                        color: colors.warningText,
                      ),
                  ],
                  Row(
                    children: [
                      if (!soldOut)
                        QuantityStepper(
                          quantity: item.quantity,
                          onIncrease: onIncreaseQty,
                          onDecrease: onDecreaseQty,
                        ),
                      const Spacer(),
                      IconButton(
                        onPressed: onDelete,
                        tooltip: tr('cart.remove'),
                        constraints: const BoxConstraints(
                          minWidth: AppSizes.minTouchTarget,
                          minHeight: AppSizes.minTouchTarget,
                        ),
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: colors.danger,
                          size: AppSizes.iconMd,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartImage extends StatelessWidget {
  const _CartImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final placeholder = ColoredBox(
      color: colors.surfaceMuted,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: colors.textMuted,
        size: AppSizes.iconMd,
      ),
    );
    return SizedBox(
      width: 80,
      height: 80,
      child: url.isEmpty
          ? placeholder
          : Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => placeholder,
            ),
    );
  }
}
