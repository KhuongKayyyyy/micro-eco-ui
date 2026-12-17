import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/model/order/order.dart';
import 'package:flutter/material.dart';

/// Colour and label helpers for backend order statuses.
class OrderStatusStyle {
  OrderStatusStyle._();

  static String label(String status) {
    final key = 'orderStatus.$status';
    final text = tr(key);
    return text == key ? status : text;
  }

  /// Short explanation shown under the status on the detail screen.
  static String hint(String status) {
    final key = 'orderStatus.hint.$status';
    final text = tr(key);
    return text == key ? '' : text;
  }

  static Color foreground(BuildContext context, String status) {
    final colors = context.appColors;
    switch (status) {
      case OrderStatus.pendingPayment:
        return colors.warningText;
      case OrderStatus.paid:
      case OrderStatus.packing:
      case OrderStatus.shipping:
        return colors.info;
      case OrderStatus.delivered:
        return colors.successText;
      case OrderStatus.canceled:
      case OrderStatus.refundPending:
      case OrderStatus.refunded:
        return colors.dangerText;
      default:
        return colors.textSecondary;
    }
  }

  static IconData icon(String status) {
    switch (status) {
      case OrderStatus.pendingPayment:
        return Icons.hourglass_top_rounded;
      case OrderStatus.paid:
      case OrderStatus.packing:
        return Icons.inventory_2_outlined;
      case OrderStatus.shipping:
        return Icons.local_shipping_outlined;
      case OrderStatus.delivered:
        return Icons.check_circle_outline_rounded;
      case OrderStatus.refundPending:
      case OrderStatus.refunded:
        return Icons.currency_exchange_rounded;
      case OrderStatus.canceled:
        return Icons.cancel_outlined;
      default:
        return Icons.receipt_long_outlined;
    }
  }
}

/// Rounded status chip. [large] is used in the detail header.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status, this.large = false});

  final String status;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final color = OrderStatusStyle.foreground(context, status);
    final style = large ? context.appText.titleSmall : context.appText.labelMedium;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 12 : 10,
        vertical: large ? 6 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            OrderStatusStyle.icon(status),
            size: large ? 18 : 14,
            color: color,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              OrderStatusStyle.label(status),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
