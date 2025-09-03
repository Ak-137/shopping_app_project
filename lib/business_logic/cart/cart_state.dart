import 'package:equatable/equatable.dart';
import '../../data/models/cart_item.dart';
import '../../data/models/product.dart';

abstract class CartState extends Equatable {
  const CartState();

  @override
  List<Object?> get props => [];
}

class CartInitialState extends CartState {}

class CartLoadingState extends CartState {}

class CartLoadedState extends CartState {
  final List<CartItem> cartItems;
  final List<Product> wishlistItems;

  const CartLoadedState({
    required this.cartItems,
    this.wishlistItems = const [],
  });

  @override
  List<Object?> get props => [cartItems, wishlistItems];

  double get totalAmount {
    return cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  int get totalItems {
    return cartItems.fold(0, (sum, item) => sum + item.quantity);
  }

  bool isInWishlist(int productId) {
    return wishlistItems.any((product) => product.id == productId);
  }

  CartLoadedState copyWith({
    List<CartItem>? cartItems,
    List<Product>? wishlistItems,
  }) {
    return CartLoadedState(
      cartItems: cartItems ?? this.cartItems,
      wishlistItems: wishlistItems ?? this.wishlistItems,
    );
  }
}

class CartErrorState extends CartState {
  final String message;

  const CartErrorState({required this.message});

  @override
  List<Object?> get props => [message];
}
