import 'package:equatable/equatable.dart';
import 'cart_item.dart';

enum OrderStatus {
  pending,
  confirmed,
  processing,
  shipped,
  delivered,
  cancelled;

  String get displayName {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class Order extends Equatable {
  final int? id;
  final int userId;
  final double totalAmount;
  final OrderStatus status;
  final String shippingAddress;
  final String? notes;
  final List<CartItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Order({
    this.id,
    required this.userId,
    required this.totalAmount,
    required this.status,
    required this.shippingAddress,
    this.notes,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id']?.toInt(),
      userId: map['user_id']?.toInt() ?? 0,
      totalAmount: map['total_amount']?.toDouble() ?? 0.0,
      status: OrderStatus.values.firstWhere(
        (status) => status.name == map['status'],
        orElse: () => OrderStatus.pending,
      ),
      shippingAddress: map['shipping_address'] ?? '',
      notes: map['notes'],
      items: [], // Items would be loaded separately
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'total_amount': totalAmount,
      'status': status.name,
      'shipping_address': shippingAddress,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Order copyWith({
    int? id,
    int? userId,
    double? totalAmount,
    OrderStatus? status,
    String? shippingAddress,
    String? notes,
    List<CartItem>? items,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      notes: notes ?? this.notes,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  @override
  List<Object?> get props => [
    id,
    userId,
    totalAmount,
    status,
    shippingAddress,
    notes,
    items,
    createdAt,
    updatedAt,
  ];
}
