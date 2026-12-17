import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:flutter/material.dart';

/// Decrease / quantity / increase controls. Each button has a 48dp hit area
/// and a tooltip; the decrease button is disabled at [min] (use a delete action
/// to remove an item).
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    this.onIncrease,
    this.onDecrease,
    this.min = 1,
  });

  final int quantity;
  final VoidCallback? onIncrease;
  final VoidCallback? onDecrease;
  final int min;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _QtyButton(
          icon: Icons.remove_rounded,
          tooltip: tr('cart.decreaseQty'),
          onTap: quantity > min ? onDecrease : null,
        ),
        Semantics(
          liveRegion: true,
          label: tr('cart.quantityLabel', namedArgs: {'count': '$quantity'}),
          excludeSemantics: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 28),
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
              child: Text(
                '$quantity',
                key: ValueKey(quantity),
                textAlign: TextAlign.center,
                style: context.appText.titleMedium?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
        _QtyButton(
          icon: Icons.add_rounded,
          tooltip: tr('cart.increaseQty'),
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
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          borderRadius: AppRadii.smAll,
          border: Border.all(color: colors.borderStrong),
          color: colors.surface,
        ),
        child: Icon(
          icon,
          color: enabled ? colors.textPrimary : colors.borderStrong,
          size: AppSizes.iconSm,
        ),
      ),
    );
  }
}
