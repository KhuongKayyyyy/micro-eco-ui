/// A product waiting in the compare tray (kept in memory only).
class CompareTrayItem {
  final String productId;
  final String name;
  final String image;
  final double price;

  /// Root category id when known (PDP). Null when the caller does not know
  /// it (product grids: the search summary has no category).
  final String? categoryId;

  const CompareTrayItem({
    required this.productId,
    required this.name,
    required this.image,
    required this.price,
    this.categoryId,
  });
}

/// One attribute of a compared product (`AttributeItem`).
class CompareAttribute {
  final String group;
  final String name;
  final String value;

  const CompareAttribute({
    required this.group,
    required this.name,
    required this.value,
  });

  factory CompareAttribute.fromJson(Map<String, dynamic> json) {
    return CompareAttribute(
      group: json['group']?.toString().trim() ?? '',
      name: json['name']?.toString().trim() ?? '',
      value: json['value']?.toString().trim() ?? '',
    );
  }
}

/// One product of `ProductCompareResponse.products`.
class CompareProduct {
  final String id;
  final String name;
  final String brandName;
  final String categoryId;
  final String categoryName;
  final double price;

  /// Price before discount; equals [price] when there is no discount.
  final double listPrice;
  final String thumbnail;
  final double? averageRating;
  final List<CompareAttribute> attributes;

  const CompareProduct({
    required this.id,
    required this.name,
    required this.brandName,
    this.categoryId = '',
    required this.categoryName,
    required this.price,
    double? listPrice,
    required this.thumbnail,
    required this.averageRating,
    required this.attributes,
  }) : listPrice = listPrice ?? price;

  static double _double(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0;

  /// True when a list price above the sale price is known.
  bool get hasDiscount => listPrice > price && price > 0;

  factory CompareProduct.fromJson(Map<String, dynamic> json) {
    final price = _double(json['price']);
    final rating = json['averageRating'];
    final attrs = json['attributes'];
    return CompareProduct(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      brandName: json['brandName']?.toString() ?? '',
      categoryId: json['categoryId']?.toString() ?? '',
      categoryName: json['categoryName']?.toString() ?? '',
      price: price,
      listPrice: json['listPrice'] == null ? price : _double(json['listPrice']),
      thumbnail: json['thumbnail']?.toString() ?? '',
      averageRating: rating is num ? rating.toDouble() : null,
      attributes: attrs is List
          ? attrs
                .whereType<Map<String, dynamic>>()
                .map(CompareAttribute.fromJson)
                .where((a) => a.name.isNotEmpty)
                .toList()
          : const [],
    );
  }

  /// Parses `{products: [...]}`.
  static List<CompareProduct> listFromResponse(dynamic response) {
    if (response is! Map) return const [];
    final raw = response['products'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(CompareProduct.fromJson)
        .where((p) => p.id.isNotEmpty)
        .toList();
  }
}
