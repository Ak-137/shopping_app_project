import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final int? id;
  final String name;
  final String description;
  final double price;
  final String category;
  final String imageUrl;
  final int stockQuantity;
  final double rating;
  final int reviewCount;
  final bool isOnSale;
  final double? salePrice;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Product({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.imageUrl,
    required this.stockQuantity,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isOnSale = false,
    this.salePrice,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id']?.toInt(),
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: map['price']?.toDouble() ?? 0.0,
      category: map['category'] ?? '',
      imageUrl: map['image_url'] ?? '',
      stockQuantity: map['stock_quantity']?.toInt() ?? 0,
      rating: map['rating']?.toDouble() ?? 0.0,
      reviewCount: map['review_count']?.toInt() ?? 0,
      isOnSale: map['is_on_sale'] == 1,
      salePrice: map['sale_price']?.toDouble(),
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'image_url': imageUrl,
      'stock_quantity': stockQuantity,
      'rating': rating,
      'review_count': reviewCount,
      'is_on_sale': isOnSale ? 1 : 0,
      'sale_price': salePrice,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Product copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    String? category,
    String? imageUrl,
    int? stockQuantity,
    double? rating,
    int? reviewCount,
    bool? isOnSale,
    double? salePrice,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isOnSale: isOnSale ?? this.isOnSale,
      salePrice: salePrice ?? this.salePrice,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  double get effectivePrice =>
      isOnSale && salePrice != null ? salePrice! : price;

  double get discountPercentage {
    if (!isOnSale || salePrice == null) return 0.0;
    return ((price - salePrice!) / price) * 100;
  }

  bool get isInStock => stockQuantity > 0;

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    price,
    category,
    imageUrl,
    stockQuantity,
    rating,
    reviewCount,
    isOnSale,
    salePrice,
    createdAt,
    updatedAt,
  ];
}
