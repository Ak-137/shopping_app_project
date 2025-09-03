import 'package:equatable/equatable.dart';
import '../../data/models/product.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

class LoadCartEvent extends CartEvent {
  final int userId;

  const LoadCartEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class AddToCartEvent extends CartEvent {
  final Product product;
  final int quantity;

  const AddToCartEvent({required this.product, this.quantity = 1});

  @override
  List<Object?> get props => [product, quantity];
}

class RemoveFromCartEvent extends CartEvent {
  final int productId;

  const RemoveFromCartEvent({required this.productId});

  @override
  List<Object?> get props => [productId];
}

class UpdateCartItemQuantityEvent extends CartEvent {
  final int productId;
  final int quantity;

  const UpdateCartItemQuantityEvent({
    required this.productId,
    required this.quantity,
  });

  @override
  List<Object?> get props => [productId, quantity];
}

class ClearCartEvent extends CartEvent {}

class ToggleWishlistEvent extends CartEvent {
  final Product product;

  const ToggleWishlistEvent({required this.product});

  @override
  List<Object?> get props => [product];
}

class LoadWishlistEvent extends CartEvent {
  final int userId;

  const LoadWishlistEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}
