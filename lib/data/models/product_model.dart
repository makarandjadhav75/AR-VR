import 'package:flutter/foundation.dart';

enum ProductCategory {
  furniture,
  electronics,
  decor,
  lighting,
  appliances,
  outdoor,
}

enum ARAssetType {
  none,
  image2D,
  model3D,
}

@immutable
class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? originalPrice;
  final String imageUrl;
  final List<String> galleryImages;
  final ProductCategory category;
  final ARAssetType arAssetType;
  final String? arAssetUrl;
  final ProductDimensions? dimensions;
  final double rating;
  final int reviewCount;
  final bool inStock;
  final int stockQuantity;
  final List<String> tags;
  final Map<String, dynamic>? specifications;
  final DateTime createdAt;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.originalPrice,
    required this.imageUrl,
    this.galleryImages = const [],
    required this.category,
    this.arAssetType = ARAssetType.none,
    this.arAssetUrl,
    this.dimensions,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.inStock = true,
    this.stockQuantity = 0,
    this.tags = const [],
    this.specifications,
    required this.createdAt,
  });

  bool get hasDiscount => originalPrice != null && originalPrice! > price;

  double get discountPercentage {
    if (!hasDiscount) return 0;
    return ((originalPrice! - price) / originalPrice! * 100).roundToDouble();
  }

  bool get hasARSupport =>
      arAssetType != ARAssetType.none && arAssetUrl != null;

  bool get has3DModel => arAssetType == ARAssetType.model3D;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      originalPrice: json['original_price'] != null
          ? (json['original_price'] as num).toDouble()
          : null,
      imageUrl: json['image_url'] as String,
      galleryImages: (json['gallery_images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      category: ProductCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => ProductCategory.furniture,
      ),
      arAssetType: ARAssetType.values.firstWhere(
        (e) => e.name == json['ar_asset_type'],
        orElse: () => ARAssetType.none,
      ),
      arAssetUrl: json['ar_asset_url'] as String?,
      dimensions: json['dimensions'] != null
          ? ProductDimensions.fromJson(json['dimensions'])
          : null,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: json['review_count'] as int? ?? 0,
      inStock: json['in_stock'] as bool? ?? true,
      stockQuantity: json['stock_quantity'] as int? ?? 0,
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              [],
      specifications: json['specifications'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'original_price': originalPrice,
      'image_url': imageUrl,
      'gallery_images': galleryImages,
      'category': category.name,
      'ar_asset_type': arAssetType.name,
      'ar_asset_url': arAssetUrl,
      'dimensions': dimensions?.toJson(),
      'rating': rating,
      'review_count': reviewCount,
      'in_stock': inStock,
      'stock_quantity': stockQuantity,
      'tags': tags,
      'specifications': specifications,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    double? originalPrice,
    String? imageUrl,
    List<String>? galleryImages,
    ProductCategory? category,
    ARAssetType? arAssetType,
    String? arAssetUrl,
    ProductDimensions? dimensions,
    double? rating,
    int? reviewCount,
    bool? inStock,
    int? stockQuantity,
    List<String>? tags,
    Map<String, dynamic>? specifications,
    DateTime? createdAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      imageUrl: imageUrl ?? this.imageUrl,
      galleryImages: galleryImages ?? this.galleryImages,
      category: category ?? this.category,
      arAssetType: arAssetType ?? this.arAssetType,
      arAssetUrl: arAssetUrl ?? this.arAssetUrl,
      dimensions: dimensions ?? this.dimensions,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      inStock: inStock ?? this.inStock,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      tags: tags ?? this.tags,
      specifications: specifications ?? this.specifications,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

@immutable
class ProductDimensions {
  final double width;
  final double height;
  final double depth;
  final String unit;

  const ProductDimensions({
    required this.width,
    required this.height,
    required this.depth,
    this.unit = 'm',
  });

  factory ProductDimensions.fromJson(Map<String, dynamic> json) {
    return ProductDimensions(
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      depth: (json['depth'] as num).toDouble(),
      unit: json['unit'] as String? ?? 'm',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'width': width,
      'height': height,
      'depth': depth,
      'unit': unit,
    };
  }

  String get formatted => '$width x $height x $depth $unit';
}
