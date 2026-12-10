import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/product.dart';
import '../../../data/repositories/catalog_repository.dart';

class CatalogState {
  const CatalogState({
    this.products = const [],
    this.categories = const [],
    this.isLoading = false,
    this.error,
  });
  final List<Product> products;
  final List<String> categories;
  final bool isLoading;
  final String? error;
}

class CatalogCubit extends Cubit<CatalogState> {
  CatalogCubit(this.repository) : super(const CatalogState(isLoading: true));

  final CatalogRepository repository;

  Future<void> load() async {
    emit(const CatalogState(isLoading: true));
    try {
      final results = await Future.wait([
        repository.getProducts(),
        repository.getCategories(),
      ]);
      emit(
        CatalogState(
          products: results[0] as List<Product>,
          categories: results[1] as List<String>,
        ),
      );
    } catch (error) {
      emit(CatalogState(error: error.toString()));
    }
  }

  Future<void> loadCategory(String category) async {
    emit(CatalogState(categories: state.categories, isLoading: true));
    try {
      final products = await repository.getCategoryProducts(category);
      emit(CatalogState(products: products, categories: state.categories));
    } catch (error) {
      emit(CatalogState(categories: state.categories, error: error.toString()));
    }
  }

  void search(String query) {
    final normalized = query.toLowerCase();
    final filtered = state.products
        .where(
          (product) =>
              product.title.toLowerCase().contains(normalized) ||
              product.category.toLowerCase().contains(normalized),
        )
        .toList();
    emit(CatalogState(products: filtered, categories: state.categories));
  }
}
