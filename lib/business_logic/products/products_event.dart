import 'package:equatable/equatable.dart';

abstract class ProductsEvent extends Equatable {
  const ProductsEvent();

  @override
  List<Object?> get props => [];
}

class LoadProductsEvent extends ProductsEvent {}

class LoadProductsByCategoryEvent extends ProductsEvent {
  final String category;

  const LoadProductsByCategoryEvent({required this.category});

  @override
  List<Object?> get props => [category];
}

class SearchProductsEvent extends ProductsEvent {
  final String query;

  const SearchProductsEvent({required this.query});

  @override
  List<Object?> get props => [query];
}

class LoadFeaturedProductsEvent extends ProductsEvent {}

class LoadProductsOnSaleEvent extends ProductsEvent {}

class LoadProductByIdEvent extends ProductsEvent {
  final int productId;

  const LoadProductByIdEvent({required this.productId});

  @override
  List<Object?> get props => [productId];
}

class LoadCategoriesEvent extends ProductsEvent {}
