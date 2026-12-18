import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/utils/price_format.dart';
import 'package:ecommerce_app/components/order/order_thumbnail.dart';
import 'package:ecommerce_app/components/order/status_pill.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/model/order/order.dart';
import 'package:flutter/material.dart';

/// Payment status label (`order.payment.<STATUS>`), raw value as fallback.
String paymentStatusLabel(String status) {
  final key = 'order.payment.$status';
  final text = tr(key);
  return text == key ? status : text;
}

/// Local date and time of an order, e.g. "14:05 18/12/2026".
String formatOrderDate(BuildContext context, DateTime at) =>
    DateFormat('HH:mm dd/MM/yyyy', context.locale.toString()).format(at);

/// One row of My Orders: code, status, date, first item (thumbnail + name,
/// "+n products"), payment status and total. Tap opens detail.
class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, required this.onTap});

  final OrderSummary order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final paid = order.paymentStatus == 'PAID';
    final first = order.firstItem;
    final createdAt = order.createdAt;
    return Semantics(
      button: true,
      label: tr('order.cardSemantics', namedArgs: {
        'code': order.shortCode,
        'status': OrderStatusStyle.label(order.status),
        'total': formatPrice(order.total),
      }),
      excludeSemantics: true,
      child: Material(
        color: colors.surface,
        borderRadius: AppRadii.mdAll,
        child: InkWell(
          borderRadius: AppRadii.mdAll,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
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
                        tr('order.codeLabel', namedArgs: {
                          'code': order.shortCode,
                        }),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.appText.titleMedium?.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(child: StatusPill(status: order.status)),
                  ],
                ),
                if (createdAt != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    formatOrderDate(context, createdAt),
                    style: context.appText.labelMedium?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
                if (first != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      OrderThumbnail(url: first.thumbnail, size: 48),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              first.productName.isEmpty
                                  ? first.sku
                                  : first.productName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.appText.bodyMedium?.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                            if (order.otherUnits > 0) ...[
                              const SizedBox(height: 2),
                              Text(
                                tr('order.moreProducts', namedArgs: {
                                  'count': '${order.otherUnits}',
                                }),
                                style: context.appText.labelMedium?.copyWith(
                                  color: colors.textMuted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        paymentStatusLabel(order.paymentStatus),
                        style: context.appText.bodySmall?.copyWith(
                          color: paid ? colors.successText : colors.textMuted,
                        ),
                      ),
                    ),
                    Text(
                      formatPrice(order.total),
                      style: context.appText.titleMedium?.copyWith(
                        color: colors.price,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: AppSizes.iconMd,
                      color: colors.textMuted,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
