num _toNum(dynamic value) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value) ?? 0;
  return 0;
}

/// One selected cart line in `cart/preview-checkout`. Amounts are VND.
class CheckoutPreviewItem {
  const CheckoutPreviewItem({
    required this.productId,
    required this.sku,
    required this.name,
    required this.thumbnail,
    required this.unitPrice,
    required this.quantity,
    required this.lineTotal,
  });

  final String productId;
  final String sku;
  final String name;
  final String thumbnail;
  final num unitPrice;
  final int quantity;
  final num lineTotal;

  factory CheckoutPreviewItem.fromJson(Map<String, dynamic> json) {
    final unitPrice = _toNum(json['unitPrice']);
    final quantity = _toNum(json['quantity']).toInt();
    return CheckoutPreviewItem(
      productId: json['productId']?.toString() ?? '',
      sku: json['sku']?.toString() ?? '',
      name: json['productName']?.toString() ?? '',
      thumbnail: json['thumbnail']?.toString() ?? '',
      unitPrice: unitPrice,
      quantity: quantity,
      lineTotal: json['lineTotal'] == null
          ? unitPrice * quantity
          : _toNum(json['lineTotal']),
    );
  }
}

/// `GET cart/preview-checkout`: the ticked cart rows with server totals.
/// The backend `shippingFee` is a fixed mock (30000) and `shippingAddress`
/// is a placeholder, so the UI uses its own fee estimate and address list.
class CheckoutPreviewModel {
  const CheckoutPreviewModel({
    required this.cartId,
    required this.items,
    required this.subtotal,
    required this.voucherDiscount,
    required this.shippingFee,
    required this.total,
    this.shippingAddressId,
  });

  final String cartId;
  final List<CheckoutPreviewItem> items;
  final num subtotal;
  final num voucherDiscount;
  final num shippingFee;
  final num total;
  final String? shippingAddressId;

  factory CheckoutPreviewModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final address = json['shippingAddress'];
    final addressId = address is Map ? address['addressId']?.toString() : null;
    return CheckoutPreviewModel(
      cartId: json['cartId']?.toString() ?? '',
      items: rawItems is List
          ? rawItems
                .whereType<Map>()
                .map(
                  (e) => CheckoutPreviewItem.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList()
          : <CheckoutPreviewItem>[],
      subtotal: _toNum(json['subtotal']),
      voucherDiscount: _toNum(json['voucherDiscount']),
      shippingFee: _toNum(json['shippingFee']),
      total: _toNum(json['total']),
      shippingAddressId: (addressId == null || addressId.isEmpty)
          ? null
          : addressId,
    );
  }

  int get totalQuantity => items.fold(0, (sum, e) => sum + e.quantity);
}
