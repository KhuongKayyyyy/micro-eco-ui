/// Shipping DTOs (shippingService `ShippingService` inner classes). The
/// backend sends `LocalDate` / `LocalDateTime` without a zone; they are
/// parsed as device-local time.
library;

import 'package:ecommerce_app/model/order/order.dart';

/// `GET shipping/providers` item.
class ShippingProviderModel {
  const ShippingProviderModel({
    required this.code,
    required this.serviceLevel,
    required this.name,
  });

  final String code;
  final String serviceLevel;
  final String name;

  factory ShippingProviderModel.fromJson(Map<String, dynamic> json) {
    return ShippingProviderModel(
      code: json['code']?.toString() ?? '',
      serviceLevel: json['serviceLevel']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }
}

num _num(dynamic v) => v is num ? v : num.tryParse('${v ?? ''}') ?? 0;

/// `GET shipping/fee-estimate?providerCode=`. The fee and ETA depend on the
/// provider (GHN / GHTK / VNP), the weight and the city / urban district.
class ShippingFeeEstimate {
  const ShippingFeeEstimate({
    required this.shippingFee,
    required this.currency,
    required this.estimatedDays,
    this.providerCode = '',
    this.baseFee = 0,
    this.weightFee = 0,
    this.locationFee = 0,
  });

  final num shippingFee;
  final String currency;
  final int? estimatedDays;

  /// Provider the estimate was computed for (GHN when none was sent).
  final String providerCode;
  final num baseFee;
  final num weightFee;
  final num locationFee;

  factory ShippingFeeEstimate.fromJson(Map<String, dynamic> json) {
    final days = json['estimatedDays'];
    return ShippingFeeEstimate(
      shippingFee: _num(json['shippingFee']),
      currency: json['currency']?.toString() ?? 'VND',
      estimatedDays: days is num ? days.toInt() : int.tryParse('${days ?? ''}'),
      providerCode: json['providerCode']?.toString().toUpperCase() ?? '',
      baseFee: _num(json['baseFee']),
      weightFee: _num(json['weightFee']),
      locationFee: _num(json['locationFee']),
    );
  }
}

/// `GET shipping/tracking/{trackingCode}` (`TrackingResponse`).
class ShipmentTracking {
  const ShipmentTracking({
    required this.orderId,
    required this.trackingCode,
    required this.provider,
    required this.status,
    this.eta,
    this.events = const [],
  });

  final String orderId;
  final String trackingCode;
  final String provider;

  /// CREATED, PACKING, SHIPPING, DELIVERED or CANCELED.
  final String status;
  final DateTime? eta;
  final List<OrderTimelineEvent> events;

  factory ShipmentTracking.fromJson(Map<String, dynamic> json) {
    final eta = json['eta'];
    return ShipmentTracking(
      orderId: json['orderId']?.toString() ?? '',
      trackingCode: json['trackingCode']?.toString() ?? '',
      provider: json['provider']?.toString() ?? '',
      status: json['status']?.toString().toUpperCase() ?? '',
      eta: eta == null ? null : DateTime.tryParse(eta.toString()),
      events: OrderTimelineEvent.listFrom(json['events']),
    );
  }
}
