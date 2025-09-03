import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/product_repository.dart';
import 'products_event.dart';
import 'products_state.dart';

class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  final ProductRepository _productRepository = ProductRepository();

  ProductsBloc() : super(ProductsInitialState()) {
    on<LoadProductsEvent>(_onLoadProducts);
    on<LoadProductsByCategoryEvent>(_onLoadProductsByCategory);
    on<SearchProductsEvent>(_onSearchProducts);
    on<LoadFeaturedProductsEvent>(_onLoadFeaturedProducts);
    on<LoadProductsOnSaleEvent>(_onLoadProductsOnSale);
    on<LoadProductByIdEvent>(_onLoadProductById);
    on<LoadCategoriesEvent>(_onLoadCategories);
  }

  Future<void> _onLoadProducts(
    LoadProductsEvent event,
    Emitter<ProductsState> emit,
  ) async {
    emit(ProductsLoadingState());

    try {
      final products = await _productRepository.getAllProducts();
      final categories = await _productRepository.getAllCategories();

      emit(ProductsLoadedState(products: products, categories: categories));
    } catch (e) {
      emit(
        ProductsErrorState(message: 'Failed to load products: ${e.toString()}'),
      );
    }
  }

  Future<void> _onLoadProductsByCategory(
    LoadProductsByCategoryEvent event,
    Emitter<ProductsState> emit,
  ) async {
    emit(ProductsLoadingState());

    try {
      final products = await _productRepository.getProductsByCategory(
        event.category,
      );
      final categories = await _productRepository.getAllCategories();

      emit(ProductsLoadedState(products: products, categories: categories));
    } catch (e) {
      emit(
        ProductsErrorState(
          message: 'Failed to load products by category: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onSearchProducts(
    SearchProductsEvent event,
    Emitter<ProductsState> emit,
  ) async {
    emit(ProductsLoadingState());

    try {
      final products = await _productRepository.searchProducts(event.query);
      final categories = await _productRepository.getAllCategories();

      emit(ProductsLoadedState(products: products, categories: categories));
    } catch (e) {
      emit(
        ProductsErrorState(
          message: 'Failed to search products: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onLoadFeaturedProducts(
    LoadFeaturedProductsEvent event,
    Emitter<ProductsState> emit,
  ) async {
    emit(ProductsLoadingState());

    try {
      final products = await _productRepository.getFeaturedProducts();
      final categories = await _productRepository.getAllCategories();

      emit(ProductsLoadedState(products: products, categories: categories));
    } catch (e) {
      emit(
        ProductsErrorState(
          message: 'Failed to load featured products: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onLoadProductsOnSale(
    LoadProductsOnSaleEvent event,
    Emitter<ProductsState> emit,
  ) async {
    emit(ProductsLoadingState());

    try {
      final products = await _productRepository.getProductsOnSale();
      final categories = await _productRepository.getAllCategories();

      emit(ProductsLoadedState(products: products, categories: categories));
    } catch (e) {
      emit(
        ProductsErrorState(
          message: 'Failed to load sale products: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onLoadProductById(
    LoadProductByIdEvent event,
    Emitter<ProductsState> emit,
  ) async {
    emit(ProductsLoadingState());

    try {
      final product = await _productRepository.getProductById(event.productId);

      if (product != null) {
        emit(ProductDetailLoadedState(product: product));
      } else {
        emit(ProductsErrorState(message: 'Product not found'));
      }
    } catch (e) {
      emit(
        ProductsErrorState(message: 'Failed to load product: ${e.toString()}'),
      );
    }
  }

  Future<void> _onLoadCategories(
    LoadCategoriesEvent event,
    Emitter<ProductsState> emit,
  ) async {
    try {
      final categories = await _productRepository.getAllCategories();

      if (state is ProductsLoadedState) {
        final currentState = state as ProductsLoadedState;
        emit(currentState.copyWith(categories: categories));
      } else {
        emit(ProductsLoadedState(products: const [], categories: categories));
      }
    } catch (e) {
      emit(
        ProductsErrorState(
          message: 'Failed to load categories: ${e.toString()}',
        ),
      );
    }
  }
}
