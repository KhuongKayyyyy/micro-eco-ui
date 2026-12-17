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

/// `GET shipping/fee-estimate`. The backend estimate does not depend on the
/// provider, so one estimate applies to every provider tile.
class ShippingFeeEstimate {
  const ShippingFeeEstimate({
    required this.shippingFee,
    required this.currency,
    required this.estimatedDays,
  });

  final num shippingFee;
  final String currency;
  final int? estimatedDays;

  factory ShippingFeeEstimate.fromJson(Map<String, dynamic> json) {
    final fee = json['shippingFee'];
    final days = json['estimatedDays'];
    return ShippingFeeEstimate(
      shippingFee: fee is num ? fee : num.tryParse('${fee ?? ''}') ?? 0,
      currency: json['currency']?.toString() ?? 'VND',
      estimatedDays: days is num ? days.toInt() : int.tryParse('${days ?? ''}'),
    );
  }
}
