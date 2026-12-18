/// Order models for `orders` endpoints (orderService `OrderService` inner
/// classes). The backend sends `LocalDateTime` values without a zone; they are
/// parsed as device-local time.
library;

num _num(dynamic v) => v is num ? v : num.tryParse(v?.toString() ?? '') ?? 0;

String _text(dynamic v) => v?.toString().trim() ?? '';

/// Accepts an ISO string or a Jackson array `[y, m, d, h, min, s, ns]`.
DateTime? parseBackendDate(dynamic v) {
  if (v == null) return null;
  if (v is List && v.length >= 3) {
    int at(int i) => i < v.length ? _num(v[i]).toInt() : 0;
    return DateTime(at(0), at(1), at(2), at(3), at(4), at(5));
  }
  return DateTime.tryParse(v.toString())?.toLocal();
}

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

  /// Same rule as the backend: cancel only from PENDING_PAYMENT or PAID
  /// (otherwise 409 `INVALID_ORDER_STATE`).
  static bool canCancel(String status) =>
      status == pendingPayment || status == paid;

  /// Same rule as the backend: confirm receipt only from SHIPPING.
  static bool canConfirmReceived(String status) => status == shipping;
}

/// `OrderSummaryResponse.firstItem`.
class OrderFirstItem {
  const OrderFirstItem({
    required this.productId,
    required this.sku,
    required this.productName,
    required this.thumbnail,
  });

  final String productId;
  final String sku;
  final String productName;
  final String thumbnail;

  static OrderFirstItem? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    return OrderFirstItem(
      productId: _text(raw['productId']),
      sku: _text(raw['sku']),
      productName: _text(raw['productName']),
      thumbnail: _text(raw['thumbnail']),
    );
  }
}

/// One row of `GET orders` (`OrderSummaryResponse`), newest first.
class OrderSummary {
  const OrderSummary({
    required this.id,
    required this.status,
    required this.total,
    required this.paymentStatus,
    required this.shippingStatus,
    this.createdAt,
    this.itemCount = 0,
    this.firstItem,
  });

  final String id;
  final String status;
  final num total;
  final String paymentStatus;
  final String shippingStatus;
  final DateTime? createdAt;

  /// Total units across all lines.
  final int itemCount;
  final OrderFirstItem? firstItem;

  /// First 8 characters of the UUID, uppercase.
  String get shortCode => shortOrderCode(id);

  /// Units not shown by [firstItem] ("+n products"); 0 when unknown.
  int get otherUnits => firstItem == null || itemCount <= 1 ? 0 : itemCount - 1;

  factory OrderSummary.fromJson(Map<String, dynamic> json) => OrderSummary(
    id: _text(json['id']),
    status: _text(json['status']).toUpperCase(),
    total: _num(json['total']),
    paymentStatus: _text(json['paymentStatus']).toUpperCase(),
    shippingStatus: _text(json['shippingStatus']).toUpperCase(),
    createdAt: parseBackendDate(json['createdAt']),
    itemCount: _num(json['itemCount']).toInt(),
    firstItem: OrderFirstItem.fromJson(json['firstItem']),
  );

  /// Parses a plain list or a page object `{content: [...]}`.
  static List<OrderSummary> listFrom(dynamic data) {
    final raw = data is Map ? data['content'] : data;
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => OrderSummary.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}

String shortOrderCode(String id) {
  final clean = id.replaceAll('-', '');
  return (clean.length > 8 ? clean.substring(0, 8) : clean).toUpperCase();
}

/// `OrderItemRecord`. [thumbnail] and [variantLabel] are copied from the
/// product at checkout (empty on older orders).
class OrderItem {
  const OrderItem({
    required this.productId,
    required this.sku,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    this.thumbnail = '',
    this.variantLabel = '',
  });

  final String productId;
  final String sku;
  final String productName;
  final int quantity;
  final num unitPrice;
  final num lineTotal;
  final String thumbnail;

  /// e.g. "256GB / Black".
  final String variantLabel;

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
      thumbnail: _text(json['thumbnail']),
      variantLabel: _text(json['variantLabel']),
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
        at: parseBackendDate(json['at']),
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
    this.note = '',
    this.trackingCode = '',
    this.shippingProvider = '',
    this.createdAt,
    this.updatedAt,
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
  final String note;

  /// Set once a shipment exists (COD: at checkout; online: after payment).
  final String trackingCode;

  /// GHN, GHTK or VNP.
  final String shippingProvider;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get shortCode => shortOrderCode(id);

  int get itemCount => items.fold(0, (sum, e) => sum + e.quantity);

  bool get hasTracking => trackingCode.isNotEmpty;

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
      note: _text(json['note']),
      trackingCode: _text(json['trackingCode']),
      shippingProvider: _text(json['shippingProvider']).toUpperCase(),
      createdAt: parseBackendDate(json['createdAt']),
      updatedAt: parseBackendDate(json['updatedAt']),
    );
  }
}
