class ProductDetailModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final String? videoUrl;
  final ProductDetailBrand? brand;
  final ProductDetailCategory? category;
  final List<ProductDetailAttribute> attributes;
  final List<ProductDetailVariant> variants;
  final List<String> images;

  const ProductDetailModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.videoUrl,
    required this.brand,
    required this.category,
    required this.attributes,
    required this.variants,
    required this.images,
  });

  factory ProductDetailModel.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic value) {
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0;
      return 0;
    }

    final attrsRaw = json['attributes'];
    final variantsRaw = json['variants'];
    final imagesRaw = json['images'];

    // ProductDetailResponse uses salePrice/listPrice and flat brand/category
    // fields; ProductResponse (storage variants) uses price and nested objects.
    final salePrice = toDouble(json['salePrice']);
    final price = salePrice > 0
        ? salePrice
        : (toDouble(json['price']) > 0
              ? toDouble(json['price'])
              : toDouble(json['listPrice']));

    ProductDetailBrand? brand;
    if (json['brand'] is Map<String, dynamic>) {
      brand = ProductDetailBrand.fromJson(json['brand']);
    } else if (json['brandId'] != null) {
      brand = ProductDetailBrand(
        id: json['brandId'].toString(),
        name: json['brandName']?.toString() ?? '',
        image: '',
      );
    }

    ProductDetailCategory? category;
    if (json['category'] is Map<String, dynamic>) {
      category = ProductDetailCategory.fromJson(json['category']);
    } else if (json['categoryId'] != null) {
      category = ProductDetailCategory(
        id: json['categoryId'].toString(),
        name: json['categoryName']?.toString() ?? '',
        image: '',
        parentId: null,
      );
    }

    return ProductDetailModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: price,
      videoUrl: json['videoURL']?.toString(),
      brand: brand,
      category: category,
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

class ProductDetailBrand {
  final String id;
  final String name;
  final String image;

  const ProductDetailBrand({
    required this.id,
    required this.name,
    required this.image,
  });

  factory ProductDetailBrand.fromJson(Map<String, dynamic> json) {
    return ProductDetailBrand(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
    );
  }
}

class ProductDetailCategory {
  final String id;
  final String name;
  final String image;
  final String? parentId;

  const ProductDetailCategory({
    required this.id,
    required this.name,
    required this.image,
    required this.parentId,
  });

  factory ProductDetailCategory.fromJson(Map<String, dynamic> json) {
    return ProductDetailCategory(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      parentId: json['parentId']?.toString(),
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

class ProductDetailVariant {
  final String name;
  final String? value;
  final String image;
  final String sku;

  const ProductDetailVariant({
    required this.name,
    required this.value,
    required this.image,
    this.sku = '',
  });

  factory ProductDetailVariant.fromJson(Map<String, dynamic> json) {
    // ProductDetailResponse variants carry `color` and a numeric `price`;
    // the legacy shape carries `name` and a price string in `value`.
    final price = json['price'];
    final legacyValue = json['value']?.toString();
    return ProductDetailVariant(
      name: (json['name'] ?? json['color'])?.toString() ?? '',
      value: legacyValue ?? (price is num ? price.round().toString() : null),
      image: json['image']?.toString() ?? '',
      sku: json['sku']?.toString() ?? '',
    );
  }
}
