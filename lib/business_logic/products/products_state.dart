import 'package:equatable/equatable.dart';
import '../../data/models/product.dart';

abstract class ProductsState extends Equatable {
  const ProductsState();

  @override
  List<Object?> get props => [];
}

class ProductsInitialState extends ProductsState {}

class ProductsLoadingState extends ProductsState {}

class ProductsLoadedState extends ProductsState {
  final List<Product> products;
  final List<String> categories;

  const ProductsLoadedState({
    required this.products,
    this.categories = const [],
  });

  @override
  List<Object?> get props => [products, categories];

  ProductsLoadedState copyWith({
    List<Product>? products,
    List<String>? categories,
  }) {
    return ProductsLoadedState(
      products: products ?? this.products,
      categories: categories ?? this.categories,
    );
  }
}

class ProductDetailLoadedState extends ProductsState {
  final Product product;

  const ProductDetailLoadedState({required this.product});

  @override
  List<Object?> get props => [product];
}

class ProductsErrorState extends ProductsState {
  final String message;

  const ProductsErrorState({required this.message});

  @override
  List<Object?> get props => [message];
}
