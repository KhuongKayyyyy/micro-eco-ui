import 'package:ecommerce_app/components/base/base_screen.dart';
import 'package:ecommerce_app/components/account/cart/cart_item.dart';
import 'package:ecommerce_app/components/general/app_text.dart';
import 'package:ecommerce_app/components/general/empty_state.dart';
import 'package:ecommerce_app/common/utils/price_format.dart';
import 'package:ecommerce_app/model/cart/cart_model.dart';
import 'package:ecommerce_app/screens/tab/cart/cart_screen_controller.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

class CartScreen extends BaseScreen<CartScreenController> {
  const CartScreen({super.key});

  @override
  PreferredSizeWidget? buildAppBar(BuildContext context) {
    return AppBar(
      centerTitle: true,
      title: AppText(
        text: context.tr('cart.title'),
        style: context.appText.headlineMedium,
        fontWeight: FontWeight.w800,
        color: context.appColors.textPrimary,
      ),
      leading: IconButton(
        onPressed: () => Get.back(),
        tooltip: tr('common.back'),
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
      ),
      actions: [
        IconButton(
          onPressed: () {},
          tooltip: tr('common.notifications'),
          icon: const Icon(
            Icons.notifications_none_outlined,
            color: Colors.black,
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(
          height: 1,
          thickness: 1,
          color: context.appColors.border,
        ),
      ),
    );
  }

  @override
  Widget buildBody(BuildContext context) {
    return Obx(() {
      final cart = controller.cart.value;
      if (controller.isLoading.value && cart == null) {
        return const _CartSkeleton();
      }
      if (controller.errorMessage.value != null && cart == null) {
        return EmptyState(
          icon: Icons.error_outline_rounded,
          title: tr('cart.errorTitle'),
          message: controller.errorMessage.value,
          actionLabel: tr('common.retry'),
          onAction: controller.fetchCart,
        );
      }
      if (cart == null || cart.isEmpty) {
        return EmptyState(
          icon: Icons.shopping_cart_outlined,
          title: tr('cart.emptyTitle'),
          message: tr('cart.emptySubtitle'),
          actionLabel: tr('cart.seeMoreProducts'),
          onAction: controller.continueShopping,
        );
      }
      return Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => controller.fetchCart(silent: true),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                children: [
                  _SelectAllHeader(
                    cart: cart,
                    onToggle: controller.toggleSelectAll,
                  ),
                  for (final item in cart.items) ...[
                    const SizedBox(height: 12),
                    CartItemComponent(
                      key: ValueKey(item.itemId),
                      item: item,
                      onDelete: () => controller.removeItem(item),
                      onToggleSelect: () => controller.toggleSelect(item),
                      onIncreaseQty: () =>
                          controller.updateQuantity(item, item.quantity + 1),
                      onDecreaseQty: () =>
                          controller.updateQuantity(item, item.quantity - 1),
                    ),
                  ],
                  const SizedBox(height: 12),
                  _VoucherSection(controller: controller, cart: cart),
                ],
              ),
            ),
          ),
          _CheckoutFooter(cart: cart, onBuy: controller.checkout),
        ],
      );
    });
  }
}

class _SelectAllHeader extends StatelessWidget {
  const _SelectAllHeader({required this.cart, required this.onToggle});

  final CartModel cart;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final canSelect = cart.selectableItems.isNotEmpty;
    return Row(
      children: [
        SizedBox(
          width: AppSizes.minTouchTarget,
          height: AppSizes.minTouchTarget,
          child: Tooltip(
            message: tr('cart.selectAll'),
            child: Checkbox(
              value: canSelect && cart.allSelected,
              onChanged: canSelect ? (_) => onToggle() : null,
              activeColor: colors.accent,
              checkColor: colors.onAccent,
            ),
          ),
        ),
        Expanded(
          child: AppText(
            text: tr('cart.selectAll'),
            style: context.appText.titleMedium,
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
          ),
        ),
        AppText(
          text: tr('cart.itemCount', namedArgs: {'count': '${cart.totalItems}'}),
          style: context.appText.bodyMedium,
          color: colors.textMuted,
        ),
      ],
    );
  }
}

class _VoucherSection extends StatelessWidget {
  const _VoucherSection({required this.controller, required this.cart});

  final CartScreenController controller;
  final CartModel cart;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final applied = cart.voucherCode;
    return Obx(() {
      // Read the observables up front: when a voucher is applied the chip
      // branch below uses none of them, and GetX throws on an Obx that
      // subscribes to nothing.
      final voucherError = controller.voucherError.value;
      final isApplying = controller.isApplyingVoucher.value;
      return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (applied != null && applied.isNotEmpty)
            Row(
              children: [
                Icon(
                  Icons.local_offer_outlined,
                  color: colors.successText,
                  size: AppSizes.iconMd,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: InputChip(
                    label: Text(
                      tr('cart.voucherApplied', namedArgs: {'code': applied}),
                      style: context.appText.bodyMedium?.copyWith(
                        color: colors.successText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    backgroundColor: colors.surfaceMuted,
                    side: BorderSide.none,
                    deleteIcon: const Icon(Icons.close_rounded, size: 18),
                    deleteIconColor: colors.successText,
                    deleteButtonTooltipMessage: tr('cart.removeVoucher'),
                    onDeleted: controller.removeVoucher,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                  ),
                ),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: controller.voucherInput,
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => controller.applyVoucher(),
                    style: context.appText.bodyMedium?.copyWith(
                      color: colors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: tr('cart.voucherHint'),
                      errorText: voucherError,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: AppRadii.mdAll,
                        borderSide: BorderSide(color: colors.borderStrong),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: AppSizes.minTouchTarget,
                  child: FilledButton(
                    onPressed: controller.isApplyingVoucher.value
                        ? null
                        : controller.applyVoucher,
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.accent,
                      foregroundColor: colors.onAccent,
                      disabledBackgroundColor: colors.surfaceMuted,
                      disabledForegroundColor: colors.textSecondary,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadii.mdAll,
                      ),
                    ),
                    child: Text(
                      tr('cart.voucherApply'),
                      style: context.appText.titleMedium?.copyWith(
                        color: isApplying
                            ? colors.textSecondary
                            : colors.onAccent,
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
    });
  }
}

class _CheckoutFooter extends StatelessWidget {
  const _CheckoutFooter({required this.cart, required this.onBuy});

  final CartModel cart;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final count = cart.selectedQuantity;
    final hasVoucher = cart.voucherDiscount > 0;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        boxShadow: AppShadows.bar(colors.shadow),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SummaryRow(
                label: tr('cart.subtotal'),
                value: formatPrice(cart.subtotal),
              ),
              if (hasVoucher) ...[
                const SizedBox(height: 6),
                _SummaryRow(
                  label: tr('cart.voucherDiscount'),
                  value: '-${formatPrice(cart.voucherDiscount)}',
                  valueColor: colors.successText,
                ),
              ],
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: AppText(
                      text: tr('cart.total'),
                      style: context.appText.titleLarge,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  Semantics(
                    liveRegion: true,
                    child: AnimatedSwitcher(
                      duration: AppMotion.duration(context, AppMotion.fast),
                      switchInCurve: AppMotion.curve,
                      transitionBuilder: (child, animation) =>
                          FadeTransition(opacity: animation, child: child),
                      child: AppText(
                        key: ValueKey(cart.total),
                        text: formatPrice(cart.total),
                        style: context.appText.titleLarge,
                        fontWeight: FontWeight.w800,
                        color: colors.price,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: count > 0 ? onBuy : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.accent,
                    foregroundColor: colors.onAccent,
                    disabledBackgroundColor: colors.surfaceMuted,
                    disabledForegroundColor: colors.textSecondary,
                    shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
                  ),
                  child: Text(
                    tr('cart.buyNow', namedArgs: {'count': '$count'}),
                    style: context.appText.titleMedium?.copyWith(
                      color: count > 0 ? colors.onAccent : colors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AppText(
            text: label,
            style: context.appText.bodyMedium,
            fontWeight: FontWeight.w500,
            color: context.appColors.textMuted,
          ),
        ),
        AppText(
          text: value,
          style: context.appText.bodyMedium,
          fontWeight: FontWeight.w600,
          color: valueColor ?? context.appColors.textPrimary,
        ),
      ],
    );
  }
}

class _CartSkeleton extends StatelessWidget {
  const _CartSkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        children: const [
          _CartSkeletonItem(),
          SizedBox(height: 12),
          _CartSkeletonItem(),
          SizedBox(height: 12),
          _CartSkeletonItem(),
        ],
      ),
    );
  }
}

class _CartSkeletonItem extends StatelessWidget {
  const _CartSkeletonItem();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: context.appColors.border),
      ),
      child: Row(
        children: [
          Container(width: 96, height: 96, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 18,
                  width: double.infinity,
                  color: Colors.white,
                ),
                const SizedBox(height: 8),
                Container(height: 14, width: 90, color: Colors.white),
                const SizedBox(height: 18),
                Container(height: 20, width: 90, color: Colors.white),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
