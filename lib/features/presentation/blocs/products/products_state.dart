import '../../../data/models/product.dart';

abstract class ProductsState {
  const ProductsState({
    this.products = const [],
    this.categories = const [],
    this.sourceProducts = const [],
    this.activeCategory,
    this.searchQuery = '',
    this.isRefreshing = false,
    this.refreshError,
  });

  final List<Product> products;
  final List<Product> sourceProducts;
  final List<String> categories;
  final String? activeCategory;
  final String searchQuery;
  final bool isRefreshing;
  final String? refreshError;
}

class ProductsInitial extends ProductsState {
  const ProductsInitial();
}

class ProductsLoading extends ProductsState {
  const ProductsLoading({
    super.products,
    super.sourceProducts,
    super.categories,
    super.activeCategory,
    super.isRefreshing,
  });
}

class ProductsLoaded extends ProductsState {
  const ProductsLoaded({
    required super.products,
    required super.sourceProducts,
    required super.categories,
    super.activeCategory,
    super.searchQuery,
    super.isRefreshing = false,
    super.refreshError,
  });
}

class ProductsFailure extends ProductsState {
  const ProductsFailure(this.message, {super.categories, super.activeCategory});

  final String message;
}
