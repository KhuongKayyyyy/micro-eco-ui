import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/utils/price_format.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:flutter/material.dart';

/// Order amounts: subtotal, voucher discount, shipping fee and total (VND).
class PriceSummaryCard extends StatelessWidget {
  const PriceSummaryCard({
    super.key,
    required this.subtotal,
    required this.discount,
    required this.shippingFee,
    required this.total,
    this.itemCount,
  });

  final num subtotal;
  final num discount;
  final num shippingFee;
  final num total;
  final int? itemCount;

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
          Text(
            tr('checkout.summaryTitle'),
            style: context.appText.titleMedium?.copyWith(
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _Row(
            label: itemCount == null
                ? tr('checkout.subtotal')
                : tr(
                    'checkout.subtotalWithCount',
                    namedArgs: {'count': '$itemCount'},
                  ),
            value: formatPrice(subtotal),
          ),
          const SizedBox(height: 8),
          _Row(
            label: tr('checkout.voucherDiscount'),
            value: discount > 0 ? '-${formatPrice(discount)}' : formatPrice(0),
            valueColor: discount > 0 ? colors.successText : null,
          ),
          const SizedBox(height: 8),
          _Row(
            label: tr('checkout.shippingFee'),
            value: formatPrice(shippingFee),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: colors.border),
          ),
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
              Text(
                formatPrice(total),
                style: context.appText.titleLarge?.copyWith(
                  color: colors.price,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: context.appText.bodyMedium?.copyWith(color: colors.textMuted),
          ),
        ),
        Text(
          value,
          style: context.appText.bodyMedium?.copyWith(
            color: valueColor ?? colors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
