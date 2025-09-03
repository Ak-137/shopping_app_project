import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/cart_repository.dart';
import '../../data/models/cart_item.dart';
import '../../data/models/product.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartRepository _cartRepository = CartRepository();

  CartBloc() : super(CartInitialState()) {
    on<LoadCartEvent>(_onLoadCart);
    on<AddToCartEvent>(_onAddToCart);
    on<RemoveFromCartEvent>(_onRemoveFromCart);
    on<UpdateCartItemQuantityEvent>(_onUpdateCartItemQuantity);
    on<ClearCartEvent>(_onClearCart);
    on<ToggleWishlistEvent>(_onToggleWishlist);
    on<LoadWishlistEvent>(_onLoadWishlist);
  }

  Future<void> _onLoadCart(LoadCartEvent event, Emitter<CartState> emit) async {
    emit(CartLoadingState());

    try {
      final cartItems = await _cartRepository.getCartItems(event.userId);
      final wishlistItems = await _cartRepository.getWishlistItems(
        event.userId,
      );

      emit(CartLoadedState(cartItems: cartItems, wishlistItems: wishlistItems));
    } catch (e) {
      emit(CartErrorState(message: 'Failed to load cart: ${e.toString()}'));
    }
  }

  Future<void> _onAddToCart(
    AddToCartEvent event,
    Emitter<CartState> emit,
  ) async {
    if (state is! CartLoadedState) return;

    final currentState = state as CartLoadedState;

    try {
      // Check if item already exists in cart
      final existingItemIndex = currentState.cartItems.indexWhere(
        (item) => item.productId == event.product.id,
      );

      if (existingItemIndex != -1) {
        // Update existing item quantity
        final existingItem = currentState.cartItems[existingItemIndex];
        final newQuantity = existingItem.quantity + event.quantity;

        await _cartRepository.updateCartItemQuantity(
          existingItem.id!,
          newQuantity,
        );

        final updatedItems = List<CartItem>.from(currentState.cartItems);
        updatedItems[existingItemIndex] = existingItem.copyWith(
          quantity: newQuantity,
          updatedAt: DateTime.now(),
        );

        emit(currentState.copyWith(cartItems: updatedItems));
      } else {
        // Add new item to cart
        final cartItem = CartItem(
          userId: 1, // This should come from auth
          productId: event.product.id!,
          quantity: event.quantity,
          product: event.product,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        final id = await _cartRepository.addToCart(cartItem);
        if (id != null) {
          final newItem = cartItem.copyWith(id: id);
          final updatedItems = List<CartItem>.from(currentState.cartItems)
            ..add(newItem);

          emit(currentState.copyWith(cartItems: updatedItems));
        }
      }
    } catch (e) {
      emit(
        CartErrorState(message: 'Failed to add item to cart: ${e.toString()}'),
      );
    }
  }

  Future<void> _onRemoveFromCart(
    RemoveFromCartEvent event,
    Emitter<CartState> emit,
  ) async {
    if (state is! CartLoadedState) return;

    final currentState = state as CartLoadedState;

    try {
      final success = await _cartRepository.removeFromCart(
        event.productId,
        1,
      ); // userId should come from auth

      if (success) {
        final updatedItems = currentState.cartItems
            .where((item) => item.productId != event.productId)
            .toList();

        emit(currentState.copyWith(cartItems: updatedItems));
      }
    } catch (e) {
      emit(
        CartErrorState(
          message: 'Failed to remove item from cart: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onUpdateCartItemQuantity(
    UpdateCartItemQuantityEvent event,
    Emitter<CartState> emit,
  ) async {
    if (state is! CartLoadedState) return;

    final currentState = state as CartLoadedState;

    try {
      if (event.quantity <= 0) {
        // Remove item if quantity is 0 or less
        add(RemoveFromCartEvent(productId: event.productId));
        return;
      }

      final itemIndex = currentState.cartItems.indexWhere(
        (item) => item.productId == event.productId,
      );

      if (itemIndex != -1) {
        final item = currentState.cartItems[itemIndex];
        final success = await _cartRepository.updateCartItemQuantity(
          item.id!,
          event.quantity,
        );

        if (success) {
          final updatedItems = List<CartItem>.from(currentState.cartItems);
          updatedItems[itemIndex] = item.copyWith(
            quantity: event.quantity,
            updatedAt: DateTime.now(),
          );

          emit(currentState.copyWith(cartItems: updatedItems));
        }
      }
    } catch (e) {
      emit(
        CartErrorState(message: 'Failed to update cart item: ${e.toString()}'),
      );
    }
  }

  Future<void> _onClearCart(
    ClearCartEvent event,
    Emitter<CartState> emit,
  ) async {
    if (state is! CartLoadedState) return;

    final currentState = state as CartLoadedState;

    try {
      final success = await _cartRepository.clearCart(
        1,
      ); // userId should come from auth

      if (success) {
        emit(currentState.copyWith(cartItems: []));
      }
    } catch (e) {
      emit(CartErrorState(message: 'Failed to clear cart: ${e.toString()}'));
    }
  }

  Future<void> _onToggleWishlist(
    ToggleWishlistEvent event,
    Emitter<CartState> emit,
  ) async {
    if (state is! CartLoadedState) return;

    final currentState = state as CartLoadedState;

    try {
      final isInWishlist = currentState.isInWishlist(event.product.id!);

      if (isInWishlist) {
        // Remove from wishlist
        final success = await _cartRepository.removeFromWishlist(
          event.product.id!,
          1,
        );
        if (success) {
          final updatedWishlist = currentState.wishlistItems
              .where((product) => product.id != event.product.id)
              .toList();

          emit(currentState.copyWith(wishlistItems: updatedWishlist));
        }
      } else {
        // Add to wishlist
        final success = await _cartRepository.addToWishlist(
          event.product.id!,
          1,
        );
        if (success) {
          final updatedWishlist = List<Product>.from(currentState.wishlistItems)
            ..add(event.product);

          emit(currentState.copyWith(wishlistItems: updatedWishlist));
        }
      }
    } catch (e) {
      emit(
        CartErrorState(message: 'Failed to update wishlist: ${e.toString()}'),
      );
    }
  }

  Future<void> _onLoadWishlist(
    LoadWishlistEvent event,
    Emitter<CartState> emit,
  ) async {
    try {
      final wishlistItems = await _cartRepository.getWishlistItems(
        event.userId,
      );

      if (state is CartLoadedState) {
        final currentState = state as CartLoadedState;
        emit(currentState.copyWith(wishlistItems: wishlistItems));
      } else {
        emit(
          CartLoadedState(cartItems: const [], wishlistItems: wishlistItems),
        );
      }
    } catch (e) {
      emit(CartErrorState(message: 'Failed to load wishlist: ${e.toString()}'));
    }
  }
}
