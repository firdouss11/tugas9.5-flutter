import 'product_category.dart';

class Product {
  final int id;
  final int categoryId;
  final String name;
  final String slug;
  final String? description;
  final double price;
  final double? originalPrice;
  final int discountPercentage;
  final String unit;
  final int stock;
  final String? imageUrl;
  final bool isFeatured;
  final bool isTrending;
  final bool isAvailable;
  final double rating;
  final int reviewCount;
  final ProductCategory? category;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.slug,
    this.description,
    required this.price,
    this.originalPrice,
    required this.discountPercentage,
    required this.unit,
    required this.stock,
    this.imageUrl,
    required this.isFeatured,
    required this.isTrending,
    required this.isAvailable,
    required this.rating,
    required this.reviewCount,
    this.category,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      categoryId: json['category_id'] as int,
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      price: double.parse(json['price'].toString()),
      originalPrice: json['original_price'] != null
          ? double.parse(json['original_price'].toString())
          : null,
      discountPercentage: json['discount_percentage'] as int? ?? 0,
      unit: json['unit'] as String? ?? 'kg',
      stock: json['stock'] as int? ?? 0,
      imageUrl: json['image_url'] as String?,
      isFeatured: json['is_featured'] as bool? ?? false,
      isTrending: json['is_trending'] as bool? ?? false,
      isAvailable: json['is_available'] as bool? ?? true,
      rating: json['rating'] != null
          ? double.parse(json['rating'].toString())
          : 0.0,
      reviewCount: json['review_count'] as int? ?? 0,
      category: json['category'] != null
          ? ProductCategory.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category_id': categoryId,
      'name': name,
      'slug': slug,
      'description': description,
      'price': price,
      'original_price': originalPrice,
      'discount_percentage': discountPercentage,
      'unit': unit,
      'stock': stock,
      'image_url': imageUrl,
      'is_featured': isFeatured,
      'is_trending': isTrending,
      'is_available': isAvailable,
      'rating': rating,
      'review_count': reviewCount,
      'category': category?.toJson(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String get priceFormatted => '\$${price.toStringAsFixed(2)}';
  
  String get originalPriceFormatted =>
      originalPrice != null ? '\$${originalPrice!.toStringAsFixed(2)}' : '';

  bool get hasDiscount => originalPrice != null && originalPrice! > price;

  @override
  String toString() => 'Product(id: $id, name: $name, price: $price)';
}
