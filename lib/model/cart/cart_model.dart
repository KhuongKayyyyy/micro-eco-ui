import 'dart:math' as math;

num _toNum(dynamic value) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value) ?? 0;
  return 0;
}

/// One line of the cart (`CartResponse.CartItemResponse`). Amounts are VND.
class CartItemModel {
  const CartItemModel({
    required this.itemId,
    required this.productId,
    required this.sku,
    required this.name,
    required this.thumbnail,
    required this.unitPrice,
    required this.quantity,
    required this.lineTotal,
    required this.selected,
  });

  final String itemId;
  final String productId;
  final String sku;
  final String name;
  final String thumbnail;
  final num unitPrice;
  final int quantity;
  final num lineTotal;
  final bool selected;

  /// The backend `inStock` flag is `selected && unitPrice != null`, so it turns
  /// false for every unticked row. A row is only sold out when it has no price.
  bool get soldOut => unitPrice <= 0;

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final unitPrice = _toNum(json['unitPrice']);
    final quantity = _toNum(json['quantity']).toInt();
    final lineTotal = json['lineTotal'] == null
        ? unitPrice * quantity
        : _toNum(json['lineTotal']);
    return CartItemModel(
      itemId: json['itemId']?.toString() ?? '',
      productId: json['productId']?.toString() ?? '',
      sku: json['sku']?.toString() ?? '',
      name: json['productName']?.toString() ?? '',
      thumbnail: json['thumbnail']?.toString() ?? '',
      unitPrice: unitPrice,
      quantity: quantity,
      lineTotal: lineTotal,
      selected: json['selected'] != false,
    );
  }

  CartItemModel copyWith({int? quantity, bool? selected}) {
    final newQuantity = quantity ?? this.quantity;
    return CartItemModel(
      itemId: itemId,
      productId: productId,
      sku: sku,
      name: name,
      thumbnail: thumbnail,
      unitPrice: unitPrice,
      quantity: newQuantity,
      lineTotal: unitPrice * newQuantity,
      selected: selected ?? this.selected,
    );
  }
}

/// The cart of the current session (`CartResponse`). `subtotal` only counts
/// ticked rows; `voucherDiscount` is the amount stored when the voucher was
/// applied.
class CartModel {
  const CartModel({
    required this.cartId,
    required this.items,
    required this.totalItems,
    required this.subtotal,
    required this.voucherCode,
    required this.voucherDiscount,
    required this.total,
    required this.locked,
  });

  final String cartId;
  final List<CartItemModel> items;
  final int totalItems;
  final num subtotal;
  final String? voucherCode;
  final num voucherDiscount;
  final num total;
  final bool locked;

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = rawItems is List
        ? rawItems
              .whereType<Map>()
              .map((e) => CartItemModel.fromJson(Map<String, dynamic>.from(e)))
              .toList()
        : <CartItemModel>[];
    final code = json['voucherCode']?.toString().trim();
    return CartModel(
      cartId: json['cartId']?.toString() ?? '',
      items: items,
      totalItems: json['totalItems'] == null
          ? items.length
          : _toNum(json['totalItems']).toInt(),
      subtotal: _toNum(json['subtotal']),
      voucherCode: (code == null || code.isEmpty) ? null : code,
      voucherDiscount: _toNum(json['voucherDiscount']),
      total: math.max<num>(0, _toNum(json['total'])),
      locked: json['locked'] == true,
    );
  }

  bool get isEmpty => items.isEmpty;

  /// Rows that can be ticked (sold-out rows are excluded).
  List<CartItemModel> get selectableItems =>
      items.where((e) => !e.soldOut).toList();

  List<CartItemModel> get selectedItems =>
      items.where((e) => e.selected && !e.soldOut).toList();

  bool get allSelected =>
      selectableItems.isNotEmpty && selectableItems.every((e) => e.selected);

  /// Units of all ticked rows (the "n" in "Buy now (n)").
  int get selectedQuantity =>
      selectedItems.fold(0, (sum, item) => sum + item.quantity);

  /// Same cart with new rows; totals are recomputed locally (optimistic UI).
  CartModel withItems(List<CartItemModel> newItems) {
    final newSubtotal = newItems
        .where((e) => e.selected && !e.soldOut)
        .fold<num>(0, (sum, item) => sum + item.lineTotal);
    return CartModel(
      cartId: cartId,
      items: newItems,
      totalItems: newItems.length,
      subtotal: newSubtotal,
      voucherCode: voucherCode,
      voucherDiscount: voucherDiscount,
      total: math.max<num>(0, newSubtotal - voucherDiscount),
      locked: locked,
    );
  }

  CartModel withoutVoucher() => CartModel(
    cartId: cartId,
    items: items,
    totalItems: totalItems,
    subtotal: subtotal,
    voucherCode: null,
    voucherDiscount: 0,
    total: math.max<num>(0, subtotal),
    locked: locked,
  );
}
