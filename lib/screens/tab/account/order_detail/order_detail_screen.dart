import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/utils/price_format.dart';
import 'package:ecommerce_app/components/checkout/price_summary_card.dart';
import 'package:ecommerce_app/components/general/empty_state.dart';
import 'package:ecommerce_app/components/order/order_component.dart';
import 'package:ecommerce_app/components/order/order_thumbnail.dart';
import 'package:ecommerce_app/components/order/shipment_tracking_sheet.dart';
import 'package:ecommerce_app/components/order/status_pill.dart';
import 'package:ecommerce_app/components/order/timeline_stepper.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/data/service/order_service.dart';
import 'package:ecommerce_app/model/order/order.dart';
import 'package:ecommerce_app/screens/tab/account/order_detail/order_detail_screen_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Detail of one order: status, dates, timeline, shipment (provider and
/// tracking), address, note, items, amounts, actions.
class OrderDetailScreen extends GetView<OrderDetailScreenController> {
  const OrderDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.surfaceMuted,
      appBar: AppBar(
        backgroundColor: colors.surface,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          tooltip: tr('common.back'),
          onPressed: () => Navigator.of(context).maybePop(),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: colors.textPrimary,
          ),
        ),
        title: Text(
          tr('order.detailTitle'),
          style: context.appText.headlineSmall?.copyWith(
            color: colors.textPrimary,
          ),
        ),
      ),
      body: Obx(() {
        final loading = controller.isLoading.value;
        final error = controller.errorMessage.value;
        final order = controller.order.value;
        final address = controller.address.value;
        if (loading && order == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (error != null || order == null) {
          return EmptyState(
            icon: Icons.cloud_off_rounded,
            title: tr('order.errorLoadDetail'),
            message: error,
            actionLabel: tr('common.retry'),
            onAction: controller.load,
          );
        }
        return RefreshIndicator(
          onRefresh: () => controller.load(silent: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              _StatusHeader(order: order),
              const SizedBox(height: 12),
              _Section(
                title: tr('order.timelineTitle'),
                child: order.timeline.isEmpty
                    ? Text(
                        tr('order.timelineEmpty'),
                        style: context.appText.bodyMedium?.copyWith(
                          color: colors.textMuted,
                        ),
                      )
                    : TimelineStepper(
                        steps: order.timeline.reversed
                            .map(
                              (e) => TimelineStep(
                                title: OrderStatusStyle.label(e.status),
                                subtitle: e.message,
                                at: e.at,
                              ),
                            )
                            .toList(),
                      ),
              ),
              const SizedBox(height: 12),
              if (order.shippingProvider.isNotEmpty || order.hasTracking) ...[
                _Section(
                  title: tr('order.shipmentTitle'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (order.shippingProvider.isNotEmpty)
                        _InfoRow(
                          label: tr('order.shippingProvider'),
                          value: order.shippingProvider,
                        ),
                      if (order.hasTracking) ...[
                        const SizedBox(height: 8),
                        _InfoRow(
                          label: tr('order.trackingCode'),
                          value: order.trackingCode,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: AppSizes.minTouchTarget,
                          child: OutlinedButton.icon(
                            onPressed: () => ShipmentTrackingSheet.show(
                              context,
                              order.trackingCode,
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.textPrimary,
                              side: BorderSide(color: colors.borderStrong),
                              shape: RoundedRectangleBorder(
                                borderRadius: AppRadii.mdAll,
                              ),
                            ),
                            icon: Icon(
                              Icons.local_shipping_outlined,
                              size: AppSizes.iconSm,
                              color: colors.textPrimary,
                            ),
                            label: Text(
                              tr('order.trackShipment'),
                              style: context.appText.titleSmall?.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              _Section(
                title: tr('order.addressTitle'),
                child: address == null
                    ? Text(
                        tr('order.addressUnavailable'),
                        style: context.appText.bodyMedium?.copyWith(
                          color: colors.textMuted,
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${address.recipientName} | ${address.phone}',
                            style: context.appText.titleSmall?.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            address.fullAddress,
                            style: context.appText.bodyMedium?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 12),
              if (order.note.isNotEmpty) ...[
                _Section(
                  title: tr('order.noteTitle'),
                  child: Text(
                    order.note,
                    style: context.appText.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              _Section(
                title: tr(
                  'order.itemsTitle',
                  namedArgs: {'count': '${order.itemCount}'},
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < order.items.length; i++) ...[
                      if (i > 0) Divider(height: 24, color: colors.border),
                      _ItemRow(item: order.items[i]),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              PriceSummaryCard(
                subtotal: order.subtotal,
                discount: order.discount,
                shippingFee: order.shippingFee,
                total: order.total,
                itemCount: order.itemCount,
              ),
              const SizedBox(height: 12),
              _Section(
                title: tr('order.paymentTitle'),
                child: Column(
                  children: [
                    _InfoRow(
                      label: tr('order.paymentMethod'),
                      value: order.paymentMethod == PaymentMethodCode.online
                          ? tr('order.methodOnline')
                          : (order.paymentMethod == PaymentMethodCode.cod
                                ? tr('order.methodCod')
                                : order.paymentMethod),
                    ),
                    const SizedBox(height: 8),
                    _InfoRow(
                      label: tr('order.paymentStatus'),
                      value: paymentStatusLabel(order.paymentStatus),
                      valueColor: order.paymentStatus == 'PAID'
                          ? colors.successText
                          : colors.warningText,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      }),
      bottomNavigationBar: Obx(() {
        final order = controller.order.value;
        final busy = controller.isActing.value;
        if (order == null) return const SizedBox.shrink();
        return _ActionBar(order: order, busy: busy);
      }),
    );
  }
}

class _StatusHeader extends StatelessWidget {
  const _StatusHeader({required this.order});

  final OrderDetail order;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hint = OrderStatusStyle.hint(order.status);
    final createdAt = order.createdAt;
    final updatedAt = order.updatedAt;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusPill(status: order.status, large: true),
          if (hint.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              hint,
              style: context.appText.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('order.codeLabel', namedArgs: {
                        'code': order.shortCode,
                      }),
                      style: context.appText.titleMedium?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      order.id,
                      style: context.appText.labelMedium?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: tr('order.copyId'),
                constraints: const BoxConstraints(
                  minWidth: AppSizes.minTouchTarget,
                  minHeight: AppSizes.minTouchTarget,
                ),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: order.id));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(tr('order.copied'))),
                  );
                },
                icon: Icon(
                  Icons.copy_rounded,
                  size: AppSizes.iconSm,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
          if (createdAt != null) ...[
            const SizedBox(height: 8),
            _InfoRow(
              label: tr('order.createdAt'),
              value: formatOrderDate(context, createdAt),
            ),
          ],
          if (updatedAt != null) ...[
            const SizedBox(height: 4),
            _InfoRow(
              label: tr('order.updatedAt'),
              value: formatOrderDate(context, updatedAt),
            ),
          ],
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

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
            title,
            style: context.appText.titleMedium?.copyWith(
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});

  final OrderItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OrderThumbnail(url: item.thumbnail),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.productName.isEmpty ? item.sku : item.productName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.appText.titleSmall?.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              if (item.variantLabel.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  item.variantLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.appText.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 2),
              Text(
                tr('order.skuLabel', namedArgs: {'sku': item.sku}),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.appText.labelMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${formatPrice(item.unitPrice)} x ${item.quantity}',
                      style: context.appText.bodySmall?.copyWith(
                        color: colors.textSecondary,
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
      children: [
        Expanded(
          child: Text(
            label,
            style: context.appText.bodyMedium?.copyWith(color: colors.textMuted),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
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

class _ActionBar extends GetView<OrderDetailScreenController> {
  const _ActionBar({required this.order, required this.busy});

  final OrderDetail order;
  final bool busy;

  Future<void> _confirmCancel(BuildContext context) async {
    final colors = context.appColors;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('order.cancelConfirmTitle')),
        content: Text(tr('order.cancelConfirmMessage')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              tr('order.keepOrder'),
              style: TextStyle(color: colors.textPrimary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              tr('order.cancelOrder'),
              style: TextStyle(color: colors.dangerText),
            ),
          ),
        ],
      ),
    );
    if (ok == true) await controller.cancelOrder();
  }

  /// One reviewable item opens the form directly; several show a picker.
  Future<void> _pickReviewItem(BuildContext context) async {
    final items = <String, OrderItem>{};
    for (final item in order.items) {
      if (item.productId.isNotEmpty) {
        items.putIfAbsent(item.productId, () => item);
      }
    }
    if (items.length <= 1) {
      await controller.writeReview(items.isEmpty ? null : items.values.first);
      return;
    }
    final colors = context.appColors;
    final picked = await showModalBottomSheet<OrderItem>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTop),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                tr('review.pickProductTitle'),
                style: ctx.appText.titleMedium?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final item in items.values)
              ListTile(
                minTileHeight: AppSizes.minTouchTarget,
                leading: Icon(
                  Icons.rate_review_outlined,
                  color: colors.textSecondary,
                ),
                title: Text(
                  item.productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: ctx.appText.bodyMedium?.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: colors.textMuted,
                ),
                onTap: () => Navigator.of(ctx).pop(item),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked != null) await controller.writeReview(picked);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final status = order.status;
    final buttons = <Widget>[];

    Widget outlined(String text, VoidCallback onTap, {Color? color}) =>
        Expanded(
          child: SizedBox(
            height: AppSizes.minTouchTarget,
            child: OutlinedButton(
              onPressed: busy ? null : onTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: color ?? colors.textPrimary,
                side: BorderSide(color: colors.borderStrong),
                shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
              ),
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.appText.titleSmall?.copyWith(
                  color: color ?? colors.textPrimary,
                ),
              ),
            ),
          ),
        );

    Widget filled(String text, VoidCallback onTap) => Expanded(
      child: SizedBox(
        height: AppSizes.minTouchTarget,
        child: FilledButton(
          onPressed: busy ? null : onTap,
          style: FilledButton.styleFrom(
            backgroundColor: colors.accent,
            foregroundColor: colors.onAccent,
            shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
          ),
          child: busy
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.onAccent,
                  ),
                )
              : Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.appText.titleSmall?.copyWith(
                    color: colors.onAccent,
                  ),
                ),
        ),
      ),
    );

    if (OrderStatus.canCancel(status)) {
      buttons.add(
        outlined(
          tr('order.cancelOrder'),
          () => _confirmCancel(context),
          color: colors.dangerText,
        ),
      );
    }
    if (status == OrderStatus.delivered) {
      buttons.add(outlined(tr('order.writeReview'), () => _pickReviewItem(context)));
    }
    if (OrderStatus.canConfirmReceived(status)) {
      buttons.add(filled(tr('order.confirmReceived'), controller.confirmReceived));
    } else if (order.items.isNotEmpty) {
      buttons.add(filled(tr('order.buyAgain'), controller.buyAgain));
    }
    if (buttons.isEmpty) return const SizedBox.shrink();

    final children = <Widget>[];
    for (var i = 0; i < buttons.length; i++) {
      if (i > 0) children.add(const SizedBox(width: 12));
      children.add(buttons[i]);
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        boxShadow: AppShadows.bar(colors.shadow),
      ),
      child: SafeArea(top: false, child: Row(children: children)),
    );
  }
}
