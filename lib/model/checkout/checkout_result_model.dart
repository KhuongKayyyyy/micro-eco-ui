num _toNum(dynamic value) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value) ?? 0;
  return 0;
}

/// `POST orders/checkout` -> `CheckoutResponse`. Prices are computed by the
/// backend from the product service.
class CheckoutResultModel {
  const CheckoutResultModel({
    required this.orderId,
    required this.status,
    required this.total,
    required this.subtotal,
    required this.shippingFee,
    required this.discount,
    required this.paymentStatus,
    required this.shippingStatus,
    this.note = '',
  });

  final String orderId;
  final String status;
  final num total;
  final num subtotal;
  final num shippingFee;
  final num discount;
  final String paymentStatus;
  final String shippingStatus;
  final String note;

  factory CheckoutResultModel.fromJson(Map<String, dynamic> json) {
    return CheckoutResultModel(
      orderId: json['orderId']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      total: _toNum(json['total']),
      subtotal: _toNum(json['subtotal']),
      shippingFee: _toNum(json['shippingFee']),
      discount: _toNum(json['discount']),
      paymentStatus: json['paymentStatus']?.toString() ?? '',
      shippingStatus: json['shippingStatus']?.toString() ?? '',
      note: json['note']?.toString() ?? '',
    );
  }
}

/// `POST payments/intents` and `.../confirm`. [id] is `paymentIntentId` for
/// an intent and `paymentId` for the confirmed payment.
class PaymentIntentModel {
  const PaymentIntentModel({required this.id, required this.status});

  final String id;
  final String status;

  factory PaymentIntentModel.fromJson(Map<String, dynamic> json) {
    return PaymentIntentModel(
      id: (json['paymentIntentId'] ?? json['paymentId'])?.toString() ?? '',
      status: json['status']?.toString().toUpperCase() ?? '',
    );
  }

  /// The confirm call returns a PAID payment and sets the order
  /// `paymentStatus` to PAID on the backend; callers re-read the order for
  /// the real state.
  bool get isSuccessful => status == 'AUTHORIZED' || status == 'PAID';
}
