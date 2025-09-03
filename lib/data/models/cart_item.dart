import 'package:equatable/equatable.dart';
import 'product.dart';

class CartItem extends Equatable {
  final int? id;
  final int userId;
  final int productId;
  final int quantity;
  final Product? product;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CartItem({
    this.id,
    required this.userId,
    required this.productId,
    required this.quantity,
    this.product,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      id: map['id']?.toInt(),
      userId: map['user_id']?.toInt() ?? 0,
      productId: map['product_id']?.toInt() ?? 0,
      quantity: map['quantity']?.toInt() ?? 1,
      product: map['product'] != null ? Product.fromMap(map['product']) : null,
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'product_id': productId,
      'quantity': quantity,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  CartItem copyWith({
    int? id,
    int? userId,
    int? productId,
    int? quantity,
    Product? product,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CartItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      product: product ?? this.product,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  double get totalPrice {
    if (product == null) return 0.0;
    return product!.effectivePrice * quantity;
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    productId,
    quantity,
    product,
    createdAt,
    updatedAt,
  ];
}
