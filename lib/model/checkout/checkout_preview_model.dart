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

/// `CheckoutPreviewResponse.AddressInfo`: the address selected on the cart,
/// resolved by cartService from userService. Only [addressId] is set when
/// the user service could not be reached.
class CheckoutPreviewAddress {
  const CheckoutPreviewAddress({
    required this.addressId,
    this.fullName = '',
    this.phone = '',
    this.fullAddress = '',
    this.line1 = '',
    this.ward = '',
    this.district = '',
    this.city = '',
  });

  final String addressId;
  final String fullName;
  final String phone;
  final String fullAddress;
  final String line1;
  final String ward;
  final String district;
  final String city;

  /// True when the backend resolved more than the id.
  bool get isResolved => fullAddress.isNotEmpty || line1.isNotEmpty;

  static CheckoutPreviewAddress? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    String text(String key) => raw[key]?.toString().trim() ?? '';
    final id = text('addressId');
    if (id.isEmpty) return null;
    return CheckoutPreviewAddress(
      addressId: id,
      fullName: text('fullName'),
      phone: text('phone'),
      fullAddress: text('fullAddress'),
      line1: text('line1'),
      ward: text('ward'),
      district: text('district'),
      city: text('city'),
    );
  }
}

/// `GET cart/preview-checkout`: the ticked cart rows with server totals.
/// The backend `shippingFee` is a fixed mock (30000), so the UI uses its own
/// fee estimate per provider. `shippingAddress` is the address saved by
/// select-shipping-address (null when none).
class CheckoutPreviewModel {
  const CheckoutPreviewModel({
    required this.cartId,
    required this.items,
    required this.subtotal,
    required this.voucherDiscount,
    required this.shippingFee,
    required this.total,
    this.shippingAddress,
  });

  final String cartId;
  final List<CheckoutPreviewItem> items;
  final num subtotal;
  final num voucherDiscount;
  final num shippingFee;
  final num total;
  final CheckoutPreviewAddress? shippingAddress;

  String? get shippingAddressId => shippingAddress?.addressId;

  factory CheckoutPreviewModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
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
      shippingAddress: CheckoutPreviewAddress.fromJson(json['shippingAddress']),
    );
  }

  int get totalQuantity => items.fold(0, (sum, e) => sum + e.quantity);
}
