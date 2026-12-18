import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/utils/price_format.dart';
import 'package:ecommerce_app/components/checkout/address_picker_sheet.dart';
import 'package:ecommerce_app/components/checkout/payment_method_tile.dart';
import 'package:ecommerce_app/components/checkout/price_summary_card.dart';
import 'package:ecommerce_app/components/checkout/step_header.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/data/service/order_service.dart';
import 'package:ecommerce_app/model/checkout/checkout_preview_model.dart';
import 'package:ecommerce_app/screens/checkout/checkout_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Two-step checkout: 1 Info (items, customer, address, shipping, note),
/// 2 Payment (voucher, payment method, summary, place order).
class CheckoutScreen extends GetView<CheckoutScreenController> {
  const CheckoutScreen({super.key});

  void _onBack() {
    if (controller.handleBack()) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        backgroundColor: colors.surfaceMuted,
        appBar: AppBar(
          backgroundColor: colors.surface,
          scrolledUnderElevation: 0,
          centerTitle: true,
          leading: IconButton(
            tooltip: tr('common.back'),
            onPressed: _onBack,
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: colors.textPrimary,
            ),
          ),
          title: Text(
            tr('checkout.title'),
            style: context.appText.headlineSmall?.copyWith(
              color: colors.textPrimary,
            ),
          ),
        ),
        body: Obx(() {
          final loading = controller.isLoading.value;
          final error = controller.errorMessage.value;
          final step = controller.step.value;
          if (loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (error != null) {
            return _ErrorView(message: error, onRetry: controller.load);
          }
          return Column(
            children: [
              StepHeader(
                labels: [tr('checkout.stepInfo'), tr('checkout.stepPayment')],
                currentIndex: step,
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: AppMotion.duration(context, AppMotion.medium),
                  switchInCurve: AppMotion.curve,
                  child: step == CheckoutScreenController.stepInfo
                      ? _InfoStep(
                          key: const ValueKey('info'),
                          controller: controller,
                        )
                      : _PaymentStep(
                          key: const ValueKey('payment'),
                          controller: controller,
                        ),
                ),
              ),
              _BottomBar(controller: controller, step: step),
            ],
          );
        }),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: colors.textSecondary),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.appText.bodyLarge?.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(120, AppSizes.minTouchTarget),
                foregroundColor: colors.textPrimary,
              ),
              child: Text(tr('common.retry')),
            ),
          ],
        ),
      ),
    );
  }
}

/// White rounded section with a title.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: context.appText.titleMedium?.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _FieldError extends StatelessWidget {
  const _FieldError(this.text);

  final String? text;

  @override
  Widget build(BuildContext context) {
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Semantics(
        liveRegion: true,
        child: Text(
          text!,
          style: context.appText.bodySmall?.copyWith(
            color: context.appColors.dangerText,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step 1: Info
// ---------------------------------------------------------------------------

class _InfoStep extends StatelessWidget {
  const _InfoStep({super.key, required this.controller});

  final CheckoutScreenController controller;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _ItemsSection(controller: controller),
        const SizedBox(height: 12),
        _CustomerSection(controller: controller),
        const SizedBox(height: 12),
        _AddressSection(controller: controller),
        const SizedBox(height: 12),
        _ShippingSection(controller: controller),
        const SizedBox(height: 12),
        _NoteSection(controller: controller),
      ],
    );
  }
}

class _ItemsSection extends StatelessWidget {
  const _ItemsSection({required this.controller});

  final CheckoutScreenController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Obx(() {
      final items = controller.preview.value?.items ?? const [];
      final expanded = controller.itemsExpanded.value;
      final visible = expanded ? items : items.take(1).toList();
      final hidden = items.length - visible.length;
      return _Section(
        title: tr(
          'checkout.itemsTitle',
          namedArgs: {'count': '${items.length}'},
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in visible) _ItemRow(item: item),
            if (items.length > 1)
              TextButton.icon(
                onPressed: controller.toggleItems,
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(AppSizes.minTouchTarget),
                  foregroundColor: colors.textSecondary,
                ),
                icon: Icon(
                  expanded ? Icons.expand_less : Icons.expand_more,
                  size: AppSizes.iconMd,
                ),
                label: Text(
                  expanded
                      ? tr('checkout.collapseItems')
                      : tr(
                          'checkout.showMoreItems',
                          namedArgs: {'count': '$hidden'},
                        ),
                  style: context.appText.labelLarge?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});

  final CheckoutPreviewItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: AppRadii.smAll,
            child: Container(
              width: 64,
              height: 64,
              color: colors.surfaceMuted,
              child: item.thumbnail.isEmpty
                  ? Icon(Icons.image_outlined, color: colors.textSecondary)
                  : Image.network(
                      item.thumbnail,
                      fit: BoxFit.contain,
                      semanticLabel: item.name,
                      errorBuilder: (context, error, stack) => Icon(
                        Icons.image_outlined,
                        color: colors.textSecondary,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.appText.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tr(
                          'checkout.quantity',
                          namedArgs: {'count': '${item.quantity}'},
                        ),
                        style: context.appText.bodySmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ),
                    Text(
                      formatPrice(item.lineTotal),
                      style: context.appText.titleSmall?.copyWith(
                        color: colors.price,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerSection extends StatelessWidget {
  const _CustomerSection({required this.controller});

  final CheckoutScreenController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Obx(() {
      final profile = controller.profile.value;
      Widget line(String label, String? value) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 96,
              child: Text(
                label,
                style: context.appText.bodySmall?.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ),
            Expanded(
              child: Text(
                (value == null || value.isEmpty) ? '-' : value,
                style: context.appText.bodyMedium?.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      );
      return _Section(
        title: tr('checkout.customerTitle'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            line(tr('checkout.customerName'), profile?.fullName),
            line(tr('checkout.customerPhone'), profile?.phone),
            line(tr('checkout.customerEmail'), profile?.email),
          ],
        ),
      );
    });
  }
}

class _AddressSection extends StatelessWidget {
  const _AddressSection({required this.controller});

  final CheckoutScreenController controller;

  void _openPicker() {
    AddressPickerSheet.show(
      addresses: controller.addresses,
      selectedId: controller.selectedAddressId,
      isBusy: controller.isSavingAddress,
      onSelect: controller.selectAddress,
      onAddNew: controller.addAddress,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Obx(() {
      controller.addresses.length;
      final selectedId = controller.selectedAddressId.value;
      final error = controller.addressError.value;
      final address = selectedId == null ? null : controller.selectedAddress;
      return _Section(
        title: tr('checkout.addressTitle'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadii.mdAll,
                side: BorderSide(
                  color: error != null ? colors.danger : colors.border,
                ),
              ),
              child: InkWell(
                borderRadius: AppRadii.mdAll,
                onTap: _openPicker,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSizes.minTouchTarget + 8,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          color: colors.textPrimary,
                          size: AppSizes.iconMd,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: address == null
                              ? Text(
                                  tr('checkout.chooseAddress'),
                                  style: context.appText.bodyMedium?.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      [
                                        address.recipientName,
                                        address.phone,
                                      ].where((e) => e.isNotEmpty).join(' | '),
                                      style: context.appText.titleSmall
                                          ?.copyWith(color: colors.textPrimary),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      address.fullAddress,
                                      style: context.appText.bodySmall
                                          ?.copyWith(
                                            color: colors.textSecondary,
                                          ),
                                    ),
                                  ],
                                ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: colors.textSecondary,
                          semanticLabel: tr('checkout.changeAddress'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            _FieldError(error),
          ],
        ),
      );
    });
  }
}

class _ShippingSection extends StatelessWidget {
  const _ShippingSection({required this.controller});

  final CheckoutScreenController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Obx(() {
      final providers = controller.providers.toList();
      final selected = controller.selectedProviderCode.value;
      // Read the map so the tiles rebuild when per-provider estimates arrive.
      final estimates = Map.of(controller.feeEstimates);
      final loadingFee = controller.isLoadingFee.value;
      final error = controller.providerError.value;
      final hasAddress = controller.selectedAddressId.value != null;

      String? subtitle(String code) {
        if (!hasAddress) return tr('checkout.feeNeedsAddress');
        if (loadingFee) return tr('checkout.feeLoading');
        final estimate = estimates[code];
        if (estimate == null) return tr('checkout.feeUnavailable');
        final days = estimate.estimatedDays;
        if (days == null) return null;
        return tr('checkout.eta', namedArgs: {'days': '$days'});
      }

      return _Section(
        title: tr('checkout.shippingTitle'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (providers.isEmpty)
              Text(
                tr('checkout.noProviders'),
                style: context.appText.bodyMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
            for (final provider in providers) ...[
              PaymentMethodTile(
                title: provider.name.isEmpty ? provider.code : provider.name,
                subtitle: subtitle(provider.code),
                icon: Icons.local_shipping_outlined,
                selected: provider.code == selected,
                onTap: () => controller.selectProvider(provider.code),
                trailing: hasAddress &&
                        !loadingFee &&
                        estimates[provider.code] != null
                    ? Text(
                        formatPrice(estimates[provider.code]!.shippingFee),
                        style: context.appText.titleSmall?.copyWith(
                          color: colors.textPrimary,
                        ),
                      )
                    : null,
              ),
              const SizedBox(height: 8),
            ],
            _FieldError(error),
          ],
        ),
      );
    });
  }
}

class _NoteSection extends StatelessWidget {
  const _NoteSection({required this.controller});

  final CheckoutScreenController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return _Section(
      title: tr('checkout.noteTitle'),
      child: TextField(
        controller: controller.noteController,
        minLines: 2,
        maxLines: 4,
        maxLength: 500,
        style: context.appText.bodyMedium?.copyWith(color: colors.textPrimary),
        decoration: InputDecoration(
          hintText: tr('checkout.noteHint'),
          hintStyle: context.appText.bodyMedium?.copyWith(
            color: colors.textMuted,
          ),
          contentPadding: const EdgeInsets.all(12),
          border: OutlineInputBorder(
            borderRadius: AppRadii.smAll,
            borderSide: BorderSide(color: colors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadii.smAll,
            borderSide: BorderSide(color: colors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: AppRadii.smAll,
            borderSide: BorderSide(color: colors.borderStrong),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Step 2: Payment
// ---------------------------------------------------------------------------

class _PaymentStep extends StatelessWidget {
  const _PaymentStep({super.key, required this.controller});

  final CheckoutScreenController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Obx(() {
      final code = controller.voucherCode.value;
      final discount = controller.voucherDiscount;
      final method = controller.paymentMethod.value;
      controller.feeEstimate.value;
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Section(
            title: tr('checkout.voucherTitle'),
            child: Row(
              children: [
                Icon(
                  Icons.confirmation_number_outlined,
                  color: colors.textPrimary,
                  size: AppSizes.iconMd,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    code == null
                        ? tr('checkout.noVoucher')
                        : tr('checkout.voucherApplied', namedArgs: {'code': code}),
                    style: context.appText.bodyMedium?.copyWith(
                      color: code == null
                          ? colors.textMuted
                          : colors.textPrimary,
                    ),
                  ),
                ),
                if (code != null && discount > 0)
                  Text(
                    '-${formatPrice(discount)}',
                    style: context.appText.titleSmall?.copyWith(
                      color: colors.successText,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Section(
            title: tr('checkout.paymentMethodTitle'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PaymentMethodTile(
                  title: tr('checkout.methodCod'),
                  subtitle: tr('checkout.methodCodHint'),
                  icon: Icons.payments_outlined,
                  selected: method == PaymentMethodCode.cod,
                  onTap: () =>
                      controller.selectPaymentMethod(PaymentMethodCode.cod),
                ),
                const SizedBox(height: 8),
                PaymentMethodTile(
                  title: tr('checkout.methodOnline'),
                  subtitle: tr('checkout.methodOnlineHint'),
                  icon: Icons.credit_card_outlined,
                  selected: method == PaymentMethodCode.online,
                  onTap: () =>
                      controller.selectPaymentMethod(PaymentMethodCode.online),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          PriceSummaryCard(
            subtotal: controller.subtotal,
            discount: discount,
            shippingFee: controller.shippingFee,
            total: controller.total,
            itemCount: controller.preview.value?.totalQuantity,
          ),
          const SizedBox(height: 12),
          Text(
            tr('checkout.terms'),
            style: context.appText.bodySmall?.copyWith(color: colors.textMuted),
          ),
        ],
      );
    });
  }
}

// ---------------------------------------------------------------------------
// Sticky bottom bar
// ---------------------------------------------------------------------------

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.controller, required this.step});

  final CheckoutScreenController controller;
  final int step;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        boxShadow: AppShadows.bar(colors.shadow),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Obx(() {
            final placing = controller.isPlacingOrder.value;
            controller.feeEstimate.value;
            final isInfo = step == CheckoutScreenController.stepInfo;
            final label = isInfo
                ? tr('checkout.continue')
                : tr('checkout.placeOrder');
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tr('checkout.total'),
                        style: context.appText.titleMedium?.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        formatPrice(controller.total),
                        style: context.appText.titleLarge?.copyWith(
                          color: colors.price,
                          fontWeight: FontWeight.w800,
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
                    onPressed: placing
                        ? null
                        : (isInfo
                              ? controller.continueToPayment
                              : controller.placeOrder),
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.accent,
                      foregroundColor: colors.onAccent,
                      disabledBackgroundColor: colors.surfaceMuted,
                      disabledForegroundColor: colors.textSecondary,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadii.mdAll,
                      ),
                    ),
                    child: placing
                        ? SizedBox(
                            width: AppSizes.iconMd,
                            height: AppSizes.iconMd,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: colors.textSecondary,
                              semanticsLabel: tr('checkout.placingOrder'),
                            ),
                          )
                        : Text(
                            label,
                            // Text styles carry their own colour.
                            style: context.appText.titleMedium?.copyWith(
                              color: colors.onAccent,
                            ),
                          ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
