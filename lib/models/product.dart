import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final String id;
  final String name;
  final String brand;
  final String imageUrl;
  final double price;
  final double rating;
  final int reviewCount;
  final int? discountPercent;
  final bool arEnabled;
  final bool isWishlisted;
  final String? categoryId;
  final String description;
  final List<String> colors;
  final List<String> materials;
  final List<String> sizes;
  final List<String> galleryUrls;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.imageUrl,
    required this.price,
    required this.rating,
    required this.reviewCount,
    this.discountPercent,
    this.arEnabled = false,
    this.isWishlisted = false,
    this.categoryId,
    this.description = '',
    this.colors = const [],
    this.materials = const [],
    this.sizes = const [],
    this.galleryUrls = const [],
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json["id"].toString(),
      name: json["name"] ?? "",
      brand: json["brand"] ?? "",
      imageUrl: json["image_url"] ?? "",
      price: (json["price"] as num).toDouble(),
      rating: (json["rating"] as num?)?.toDouble() ?? 0.0,
      reviewCount: json["review_count"] ?? 0,
      discountPercent: json["discount_percent"],
      arEnabled: json["ar_enabled"] ?? false,
      isWishlisted: json["is_wishlisted"] ?? false,
      categoryId: json["category_id"],
      description: json["description"] ?? "",
      colors: List<String>.from(json["colors"] ?? []),
      materials: List<String>.from(json["materials"] ?? []),
      sizes: List<String>.from(json["sizes"] ?? []),
      galleryUrls: List<String>.from(json["gallery_urls"] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "brand": brand,
      "image_url": imageUrl,
      "price": price,
      "rating": rating,
      "review_count": reviewCount,
      "discount_percent": discountPercent,
      "ar_enabled": arEnabled,
      "is_wishlisted": isWishlisted,
      "category_id": categoryId,
      "description": description,
      "colors": colors,
      "materials": materials,
      "sizes": sizes,
      "gallery_urls": galleryUrls,
    };
  }

  Product copyWith({
    bool? isWishlisted,
  }) {
    return Product(
      id: id,
      name: name,
      brand: brand,
      imageUrl: imageUrl,
      price: price,
      rating: rating,
      reviewCount: reviewCount,
      discountPercent: discountPercent,
      arEnabled: arEnabled,
      isWishlisted: isWishlisted ?? this.isWishlisted,
      categoryId: categoryId,
      description: description,
      colors: colors,
      materials: materials,
      sizes: sizes,
      galleryUrls: galleryUrls,
    );
  }

  String get formattedPrice {
    final whole = price.round();
    final str = whole.toString();

    final buffer = StringBuffer();

    for (int i = 0; i < str.length; i++) {
      final pos = str.length - i;

      buffer.write(str[i]);

      if (pos > 1 && pos % 3 == 1) {
        buffer.write(',');
      }
    }

    return '\$$buffer';
  }

  @override
  List<Object?> get props => [
        id,
        name,
        brand,
        imageUrl,
        price,
        rating,
        reviewCount,
        discountPercent,
        arEnabled,
        isWishlisted,
        categoryId,
      ];
}