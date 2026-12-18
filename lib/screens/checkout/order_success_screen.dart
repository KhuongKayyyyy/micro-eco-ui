import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/navigation_payload_store.dart';
import 'package:ecommerce_app/common/utils/price_format.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/data/service/order_service.dart';
import 'package:ecommerce_app/screens/checkout/checkout_screen_controller.dart';
import 'package:ecommerce_app/screens/tab/tab_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Shown after a successful checkout. Back (or either button) returns to the
/// tabs, never to the checkout screen.
class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key});

  static const int _accountTabIndex = 4;

  void _backToTabs() {
    Get.until((route) => route.settings.name == AppRoutes.tabScreen);
  }

  void _continueShopping() {
    _backToTabs();
    if (Get.isRegistered<TabScreenController>()) {
      Get.find<TabScreenController>().updatePage(0);
    }
  }

  /// Opens the new order's detail on the Account tab (falls back to the
  /// order list when the id is unknown).
  void _viewOrder(String? orderId) {
    _backToTabs();
    if (!Get.isRegistered<TabScreenController>()) return;
    final tabs = Get.find<TabScreenController>();
    tabs.updatePage(_accountTabIndex);
    final id = (orderId ?? '').trim();
    final route = id.isEmpty ? AppRoutes.myOrders : AppRoutes.orderDetail;
    final params = id.isEmpty ? null : {'orderId': id};
    if (params != null) {
      Get.find<NavigationPayloadStore>().save(route, params);
    }
    Get.toNamed(
      route,
      id: tabs.tabNavigatorIds[_accountTabIndex],
      parameters: params,
      preventDuplicates: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final args = Get.arguments;
    final result = args is OrderSuccessArgs ? args : null;
    final paid = result?.paymentStatus == 'PAID';
    final failed = result?.paymentStatus == 'FAILED';
    final online = result?.paymentMethod == PaymentMethodCode.online;
    final paymentText = paid
        ? tr('orderSuccess.paymentPaid')
        : failed
        ? tr('order.payment.FAILED')
        : (online
              ? tr('orderSuccess.paymentPendingOnline')
              : tr('orderSuccess.paymentCod'));

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToTabs();
      },
      child: Scaffold(
        backgroundColor: colors.surface,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.success.withValues(alpha: 0.12),
                  ),
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 64,
                    color: colors.success,
                    semanticLabel: tr('orderSuccess.title'),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  tr('orderSuccess.title'),
                  textAlign: TextAlign.center,
                  style: context.appText.displaySmall?.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tr('orderSuccess.subtitle'),
                  textAlign: TextAlign.center,
                  style: context.appText.bodyLarge?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surfaceMuted,
                    borderRadius: AppRadii.mdAll,
                  ),
                  child: Column(
                    children: [
                      _InfoRow(
                        label: tr('orderSuccess.orderCode'),
                        value: result?.orderId ?? '-',
                      ),
                      const SizedBox(height: 8),
                      _InfoRow(
                        label: tr('orderSuccess.total'),
                        value: formatPrice(result?.total ?? 0),
                        valueColor: colors.price,
                      ),
                      const SizedBox(height: 8),
                      _InfoRow(
                        label: tr('orderSuccess.payment'),
                        value: paymentText,
                        valueColor: paid
                            ? colors.successText
                            : (failed ? colors.dangerText : colors.warningText),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    onPressed: () => _viewOrder(result?.orderId),
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.accent,
                      foregroundColor: colors.onAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadii.mdAll,
                      ),
                    ),
                    child: Text(
                      tr('orderSuccess.viewOrder'),
                      style: context.appText.titleMedium?.copyWith(
                        color: colors.onAccent,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton(
                    onPressed: _continueShopping,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.textPrimary,
                      side: BorderSide(color: colors.borderStrong),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadii.mdAll,
                      ),
                    ),
                    child: Text(
                      tr('orderSuccess.continueShopping'),
                      style: context.appText.titleMedium?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.appText.bodyMedium?.copyWith(color: colors.textMuted),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SelectableText(
            value,
            textAlign: TextAlign.end,
            style: context.appText.titleSmall?.copyWith(
              color: valueColor ?? colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
