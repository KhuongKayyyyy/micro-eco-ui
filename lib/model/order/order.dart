/// Order models for `orders` endpoints (orderService `OrderService` inner
/// classes). The backend sends `LocalDateTime` values without a zone; they are
/// parsed as device-local time.

num _num(dynamic v) => v is num ? v : num.tryParse(v?.toString() ?? '') ?? 0;

String _text(dynamic v) => v?.toString().trim() ?? '';

DateTime? _date(dynamic v) =>
    v == null ? null : DateTime.tryParse(v.toString())?.toLocal();

/// Backend `OrderStatus` values plus the tab groups of My Orders.
class OrderStatus {
  OrderStatus._();

  static const String pendingPayment = 'PENDING_PAYMENT';
  static const String paid = 'PAID';
  static const String packing = 'PACKING';
  static const String shipping = 'SHIPPING';
  static const String delivered = 'DELIVERED';
  static const String canceled = 'CANCELED';
  static const String refundPending = 'REFUND_PENDING';
  static const String refunded = 'REFUNDED';

  static const List<String> all = [
    pendingPayment,
    paid,
    packing,
    shipping,
    delivered,
    canceled,
    refundPending,
    refunded,
  ];

  /// The customer may cancel before the order is packed (UI rule; the
  /// backend does not check the state).
  static bool canCancel(String status) =>
      status == pendingPayment || status == paid;

  /// Receipt can be confirmed while the order is on its way.
  static bool canConfirmReceived(String status) => status == shipping;
}

/// One row of `GET orders` (`OrderSummaryResponse`). No date or items.
class OrderSummary {
  const OrderSummary({
    required this.id,
    required this.status,
    required this.total,
    required this.paymentStatus,
    required this.shippingStatus,
  });

  final String id;
  final String status;
  final num total;
  final String paymentStatus;
  final String shippingStatus;

  /// First 8 characters of the UUID, uppercase.
  String get shortCode => shortOrderCode(id);

  factory OrderSummary.fromJson(Map<String, dynamic> json) => OrderSummary(
    id: _text(json['id']),
    status: _text(json['status']).toUpperCase(),
    total: _num(json['total']),
    paymentStatus: _text(json['paymentStatus']).toUpperCase(),
    shippingStatus: _text(json['shippingStatus']).toUpperCase(),
  );
}

String shortOrderCode(String id) {
  final clean = id.replaceAll('-', '');
  return (clean.length > 8 ? clean.substring(0, 8) : clean).toUpperCase();
}

/// `OrderItemRecord`. No thumbnail or variant label in the backend record.
class OrderItem {
  const OrderItem({
    required this.productId,
    required this.sku,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  final String productId;
  final String sku;
  final String productName;
  final int quantity;
  final num unitPrice;
  final num lineTotal;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final quantity = _num(json['quantity']).toInt();
    final unitPrice = _num(json['unitPrice']);
    return OrderItem(
      productId: _text(json['productId']),
      sku: _text(json['sku']),
      productName: _text(json['productName']),
      quantity: quantity,
      unitPrice: unitPrice,
      lineTotal: json['lineTotal'] == null
          ? unitPrice * quantity
          : _num(json['lineTotal']),
    );
  }
}

/// `TimelineEventResponse` / shipping `ShipmentEventResponse`.
class OrderTimelineEvent {
  const OrderTimelineEvent({
    required this.status,
    required this.message,
    required this.at,
  });

  final String status;
  final String message;
  final DateTime? at;

  factory OrderTimelineEvent.fromJson(Map<String, dynamic> json) =>
      OrderTimelineEvent(
        status: _text(json['status']).toUpperCase(),
        message: _text(json['message']),
        at: _date(json['at']),
      );

  static List<OrderTimelineEvent> listFrom(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => OrderTimelineEvent.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}

/// `GET orders/{orderId}` (`OrderResponse`).
class OrderDetail {
  const OrderDetail({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.shippingFee,
    required this.discount,
    required this.total,
    required this.shippingAddressId,
    required this.paymentMethod,
    required this.status,
    required this.paymentStatus,
    required this.shippingStatus,
    required this.timeline,
  });

  final String id;
  final List<OrderItem> items;
  final num subtotal;
  final num shippingFee;
  final num discount;
  final num total;
  final String shippingAddressId;
  final String paymentMethod;
  final String status;
  final String paymentStatus;
  final String shippingStatus;
  final List<OrderTimelineEvent> timeline;

  String get shortCode => shortOrderCode(id);

  int get itemCount => items.fold(0, (sum, e) => sum + e.quantity);

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return OrderDetail(
      id: _text(json['id']),
      items: rawItems is List
          ? rawItems
                .whereType<Map>()
                .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const [],
      subtotal: _num(json['subtotal']),
      shippingFee: _num(json['shippingFee']),
      discount: _num(json['discount']),
      total: _num(json['total']),
      shippingAddressId: _text(json['shippingAddressId']),
      paymentMethod: _text(json['paymentMethod']).toUpperCase(),
      status: _text(json['status']).toUpperCase(),
      paymentStatus: _text(json['paymentStatus']).toUpperCase(),
      shippingStatus: _text(json['shippingStatus']).toUpperCase(),
      timeline: OrderTimelineEvent.listFrom(json['timeline']),
    );
  }
}
