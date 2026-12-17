/// Parsed `ProductDetailResponse` of `GET api/v1/products/{id}/detail`.
class ProductDetailModel {
  final String id;
  final String name;
  final String description;

  /// Sale price of this configuration (`salePrice`).
  final double price;

  /// List price of this configuration (`listPrice`, falls back to [price]).
  final double listPrice;

  /// Discount in percent computed by the backend (0 when none).
  final double discountPercent;
  final String? videoUrl;
  final ProductDetailBrand? brand;
  final ProductDetailCategory? category;
  final String configName;

  /// Configurations of the same model (including this one).
  final List<ProductDetailConfig> configs;

  /// Total stock of all SKUs; null when the inventory service is down.
  final int? stockQuantity;

  /// Average rating; null when there is no review or the review service is down.
  final double? averageRating;
  final int totalReviews;
  final int warrantyMonths;
  final List<ProductDetailAttribute> attributes;
  final List<ProductDetailVariant> variants;
  final List<String> images;

  const ProductDetailModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.listPrice,
    required this.discountPercent,
    required this.videoUrl,
    required this.brand,
    required this.category,
    required this.configName,
    required this.configs,
    required this.stockQuantity,
    required this.averageRating,
    required this.totalReviews,
    required this.warrantyMonths,
    required this.attributes,
    required this.variants,
    required this.images,
  });

  factory ProductDetailModel.fromJson(Map<String, dynamic> json) {
    final attrsRaw = json['attributes'];
    final variantsRaw = json['variants'];
    final imagesRaw = json['images'];
    final configsRaw = json['configs'];

    final salePrice = _toDouble(json['salePrice']);
    final price = salePrice > 0 ? salePrice : _toDouble(json['listPrice']);
    final listRaw = _toDouble(json['listPrice']);
    final listPrice = listRaw > 0 ? listRaw : price;

    ProductDetailBrand? brand;
    if (json['brandId'] != null) {
      brand = ProductDetailBrand(
        id: json['brandId'].toString(),
        name: json['brandName']?.toString() ?? '',
      );
    }

    ProductDetailCategory? category;
    if (json['categoryId'] != null) {
      category = ProductDetailCategory(
        id: json['categoryId'].toString(),
        name: json['categoryName']?.toString() ?? '',
      );
    }

    return ProductDetailModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: price,
      listPrice: listPrice,
      discountPercent: _toDouble(json['discountPercent']),
      videoUrl: json['videoURL']?.toString(),
      brand: brand,
      category: category,
      configName: json['configName']?.toString() ?? '',
      configs: configsRaw is List
          ? configsRaw
                .whereType<Map<String, dynamic>>()
                .map(ProductDetailConfig.fromJson)
                .where((c) => c.productId.isNotEmpty)
                .toList()
          : const [],
      stockQuantity: _toIntOrNull(json['stockQuantity']),
      averageRating: json['averageRating'] is num
          ? (json['averageRating'] as num).toDouble()
          : null,
      totalReviews: _toIntOrNull(json['totalReviews']) ?? 0,
      warrantyMonths: _toIntOrNull(json['warrantyMonths']) ?? 0,
      attributes: attrsRaw is List
          ? attrsRaw
                .whereType<Map<String, dynamic>>()
                .map(ProductDetailAttribute.fromJson)
                .toList()
          : const [],
      variants: variantsRaw is List
          ? variantsRaw
                .whereType<Map<String, dynamic>>()
                .map(ProductDetailVariant.fromJson)
                .toList()
          : const [],
      images: imagesRaw is List
          ? imagesRaw
                .map((e) => e?.toString() ?? '')
                .where((e) => e.isNotEmpty)
                .toList()
          : const [],
    );
  }
}

double _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}

int? _toIntOrNull(dynamic value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

class ProductDetailBrand {
  final String id;
  final String name;

  const ProductDetailBrand({required this.id, required this.name});
}

class ProductDetailCategory {
  final String id;
  final String name;

  const ProductDetailCategory({required this.id, required this.name});
}

/// One configuration (e.g. storage size) of the same model (`configs[]`).
class ProductDetailConfig {
  final String productId;
  final String configName;
  final double price;
  final bool selected;

  const ProductDetailConfig({
    required this.productId,
    required this.configName,
    required this.price,
    required this.selected,
  });

  factory ProductDetailConfig.fromJson(Map<String, dynamic> json) {
    return ProductDetailConfig(
      productId: json['productId']?.toString() ?? '',
      configName: json['configName']?.toString() ?? '',
      price: _toDouble(json['price']),
      selected: json['selected'] == true,
    );
  }
}

class ProductDetailAttribute {
  final String group;
  final String name;
  final String value;

  const ProductDetailAttribute({
    required this.group,
    required this.name,
    required this.value,
  });

  factory ProductDetailAttribute.fromJson(Map<String, dynamic> json) {
    return ProductDetailAttribute(
      group: json['group']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
    );
  }
}

/// One sellable SKU (one colour) of this configuration (`variants[]`).
class ProductDetailVariant {
  final String sku;
  final String color;

  /// Sale price of the SKU (0 when the backend sent none).
  final double price;

  /// List price of the SKU (0 when the backend sent none).
  final double listPrice;
  final String image;

  /// Available stock; null when the inventory service is down (unknown).
  final int? stockQuantity;

  const ProductDetailVariant({
    required this.sku,
    required this.color,
    required this.price,
    required this.listPrice,
    required this.image,
    required this.stockQuantity,
  });

  factory ProductDetailVariant.fromJson(Map<String, dynamic> json) {
    return ProductDetailVariant(
      sku: json['sku']?.toString() ?? '',
      color: json['color']?.toString() ?? '',
      price: _toDouble(json['price']),
      listPrice: _toDouble(json['listPrice']),
      image: json['image']?.toString() ?? '',
      stockQuantity: _toIntOrNull(json['stockQuantity']),
    );
  }
}
