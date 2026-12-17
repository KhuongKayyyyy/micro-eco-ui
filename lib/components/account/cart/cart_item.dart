import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/model/cart/cart_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class CartItemComponent extends StatelessWidget {
  final CartModel cart;
  final VoidCallback? onDelete;
  final VoidCallback? onSimilarProduct;
  final VoidCallback? onIncreaseQty;
  final VoidCallback? onDecreaseQty;

  const CartItemComponent({
    super.key,
    required this.cart,
    this.onDelete,
    this.onSimilarProduct,
    this.onIncreaseQty,
    this.onDecreaseQty,
  });

  String _formatPrice(double price) {
    return '\$ ${NumberFormat('#,###').format(price)}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasSimilar = onSimilarProduct != null;
    return Slidable(
      key: ValueKey(cart.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: hasSimilar ? 0.45 : 0.25,
        children: [
          if (hasSimilar)
            SlidableAction(
              onPressed: (_) => onSimilarProduct?.call(),
              backgroundColor: colors.info,
              foregroundColor: colors.onAccent,
              label: tr('cartScreen.similarProduct'),
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(AppRadii.lg),
              ),
            ),
          SlidableAction(
            onPressed: (_) => onDelete?.call(),
            backgroundColor: colors.danger,
            foregroundColor: colors.onBadgeDiscount,
            icon: Icons.delete_outline_rounded,
            label: tr('cartScreen.remove'),
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(AppRadii.lg),
            ),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadii.lgAll,
          border: Border.all(color: colors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: AppRadii.mdAll,
              child: _CartImage(imagePath: cart.image),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppText(
                          text: cart.name,
                          style: context.appText.titleMedium,
                          color: colors.textPrimary,
                          maxLines: 1,
                        ),
                      ),
                      IconButton(
                        onPressed: onDelete,
                        tooltip: tr('cartScreen.remove'),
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
                  AppText(
                    text: cart.description,
                    style: context.appText.bodyMedium,
                    color: colors.textMuted,
                    maxLines: 1,
                  ),
                  const SizedBox(height: 8),
                  AppText(
                    text: _formatPrice(cart.price),
                    style: context.appText.headlineMedium,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _QuantityStepper(
                      quantity: cart.quantity,
                      onIncrease: onIncreaseQty,
                      onDecrease: onDecreaseQty,
                    ),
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

/// Decrease / quantity / increase controls. Each button has a 48dp hit area,
/// a tooltip, and the decrease button is disabled at quantity 1 (use the
/// delete action to remove an item).
class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.quantity,
    this.onIncrease,
    this.onDecrease,
  });

  final int quantity;
  final VoidCallback? onIncrease;
  final VoidCallback? onDecrease;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _QtyButton(
          icon: Icons.remove_rounded,
          tooltip: tr('cartScreen.decreaseQty'),
          onTap: quantity > 1 ? onDecrease : null,
        ),
        Semantics(
          liveRegion: true,
          label: tr(
            'cartScreen.quantityLabel',
            namedArgs: {'count': '$quantity'},
          ),
          excludeSemantics: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 36),
            child: AnimatedSwitcher(
              duration: AppMotion.duration(context, AppMotion.fast),
              switchInCurve: AppMotion.curve,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.8, end: 1).animate(animation),
                  child: child,
                ),
              ),
              child: AppText(
                key: ValueKey(quantity),
                text: '$quantity',
                textAlign: TextAlign.center,
                style: context.appText.headlineMedium,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          ),
        ),
        _QtyButton(
          icon: Icons.add_rounded,
          tooltip: tr('cartScreen.increaseQty'),
          onTap: onIncrease,
        ),
      ],
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.tooltip, this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final enabled = onTap != null;
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      constraints: const BoxConstraints(
        minWidth: AppSizes.minTouchTarget,
        minHeight: AppSizes.minTouchTarget,
      ),
      padding: EdgeInsets.zero,
      icon: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: AppRadii.smAll,
          border: Border.all(color: colors.borderStrong),
          color: colors.surface,
        ),
        child: Icon(
          icon,
          color: enabled ? colors.textPrimary : colors.borderStrong,
          size: AppSizes.iconMd,
        ),
      ),
    );
  }
}

class _CartImage extends StatelessWidget {
  const _CartImage({required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    final isRemote =
        imagePath.startsWith('http://') || imagePath.startsWith('https://');
    final imageWidget = isRemote
        ? Image.network(imagePath, fit: BoxFit.cover)
        : Image.asset(imagePath, fit: BoxFit.cover);

    return SizedBox(width: 96, height: 96, child: imageWidget);
  }
}
