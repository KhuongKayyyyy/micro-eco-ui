import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/components/order/timeline_stepper.dart';
import 'package:ecommerce_app/constants/app_design_tokens.dart';
import 'package:ecommerce_app/constants/app_semantic_colors.dart';
import 'package:ecommerce_app/data/dio/error/api_exception.dart';
import 'package:ecommerce_app/data/service/shipping_service.dart';
import 'package:ecommerce_app/model/checkout/shipping_models.dart';
import 'package:flutter/material.dart';

/// Bottom sheet with the carrier events of one shipment
/// (`GET shipping/tracking/{trackingCode}`), newest first.
class ShipmentTrackingSheet extends StatefulWidget {
  const ShipmentTrackingSheet({super.key, required this.trackingCode});

  final String trackingCode;

  static Future<void> show(BuildContext context, String trackingCode) {
    final colors = context.appColors;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTop),
      builder: (_) => ShipmentTrackingSheet(trackingCode: trackingCode),
    );
  }

  @override
  State<ShipmentTrackingSheet> createState() => _ShipmentTrackingSheetState();
}

class _ShipmentTrackingSheetState extends State<ShipmentTrackingSheet> {
  late Future<ShipmentTracking> _future;

  @override
  void initState() {
    super.initState();
    _future = ShippingService.track(widget.trackingCode);
  }

  void _retry() {
    setState(() {
      _future = ShippingService.track(widget.trackingCode);
    });
  }

  String _statusLabel(String status) {
    final key = 'order.shipmentStatus.$status';
    final text = tr(key);
    return text == key ? status : text;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.75;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 4, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      tr('order.trackingTitle'),
                      style: context.appText.titleMedium?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: tr('checkout.close'),
                    constraints: const BoxConstraints(
                      minWidth: AppSizes.minTouchTarget,
                      minHeight: AppSizes.minTouchTarget,
                    ),
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(Icons.close_rounded, color: colors.textPrimary),
                  ),
                ],
              ),
            ),
            Flexible(
              child: FutureBuilder<ShipmentTracking>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snapshot.hasError || snapshot.data == null) {
                    final error = snapshot.error;
                    return _ErrorBody(
                      message: error is AppException
                          ? error.message
                          : tr('order.trackingError'),
                      onRetry: _retry,
                    );
                  }
                  final tracking = snapshot.data!;
                  final eta = tracking.eta;
                  return ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    children: [
                      Text(
                        tr('order.trackingCodeLabel', namedArgs: {
                          'code': tracking.trackingCode.isEmpty
                              ? widget.trackingCode
                              : tracking.trackingCode,
                        }),
                        style: context.appText.bodyMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _statusLabel(tracking.status),
                        style: context.appText.titleSmall?.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      if (eta != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          tr('order.trackingEta', namedArgs: {
                            'date': DateFormat(
                              'dd/MM/yyyy',
                              context.locale.toString(),
                            ).format(eta),
                          }),
                          style: context.appText.bodySmall?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      if (tracking.events.isEmpty)
                        Text(
                          tr('order.timelineEmpty'),
                          style: context.appText.bodyMedium?.copyWith(
                            color: colors.textMuted,
                          ),
                        )
                      else
                        TimelineStepper(
                          steps: tracking.events.reversed
                              .map(
                                (e) => TimelineStep(
                                  title: _statusLabel(e.status),
                                  subtitle: e.message,
                                  at: e.at,
                                ),
                              )
                              .toList(),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.appText.bodyMedium?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: AppSizes.minTouchTarget,
            child: OutlinedButton(
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.textPrimary,
                side: BorderSide(color: colors.borderStrong),
                shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
              ),
              child: Text(
                tr('common.retry'),
                style: context.appText.titleSmall?.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
