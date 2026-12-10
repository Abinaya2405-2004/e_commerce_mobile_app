import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/product.dart';
import '../../../data/repositories/catalog_repository.dart';
import 'products_event.dart';
import 'products_state.dart';

class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  ProductsBloc(this.repository) : super(const ProductsInitial()) {
    on<ProductsFetched>(_fetchAll);
    on<ProductCategorySelected>(_selectCategory);
    on<ProductSearchChanged>(_search);
  }

  final CatalogRepository repository;
  List<Product> _sourceProducts = [];
  List<String> _categories = [];
  String? _activeCategory;
  String _query = '';
  int _requestId = 0;

  Future<void> _fetchAll(
    ProductsFetched event,
    Emitter<ProductsState> emit,
  ) async {
    final requestId = ++_requestId;
    _activeCategory = null;
    final cachedProducts = repository.cachedProducts();
    final cachedCategories = repository.cachedCategories();
    if (cachedProducts != null) _sourceProducts = cachedProducts;
    if (cachedCategories != null) _categories = cachedCategories;

    final refreshProducts =
        event.forceRefresh ||
        cachedProducts == null ||
        !repository.productsCacheIsFresh();
    final refreshCategories =
        event.forceRefresh ||
        cachedCategories == null ||
        !repository.categoriesCacheIsFresh();

    if (cachedProducts != null) {
      emit(_loaded(isRefreshing: refreshProducts || refreshCategories));
    } else {
      emit(ProductsLoading(categories: _categories));
    }
    if (!refreshProducts && !refreshCategories) return;

    String? productError;
    String? categoryError;
    final refreshTasks = <Future<void>>[];
    if (refreshProducts) {
      refreshTasks.add(() async {
        try {
          _sourceProducts = await repository.refreshProducts();
        } on Exception catch (error) {
          productError = error.toString();
        }
      }());
    }
    if (refreshCategories) {
      refreshTasks.add(() async {
        try {
          _categories = await repository.refreshCategories();
        } on Exception catch (error) {
          categoryError = error.toString();
        }
      }());
    }
    await Future.wait(refreshTasks);
    if (requestId != _requestId) return;

    final initialProductError = productError;
    if (cachedProducts == null && initialProductError != null) {
      emit(
        ProductsFailure(
          initialProductError,
          categories: _categories,
          activeCategory: _activeCategory,
        ),
      );
      return;
    }
    emit(_loaded(refreshError: _refreshMessage(productError ?? categoryError)));
  }

  Future<void> _selectCategory(
    ProductCategorySelected event,
    Emitter<ProductsState> emit,
  ) async {
    if (event.category == null) {
      add(ProductsFetched(forceRefresh: event.forceRefresh));
      return;
    }
    final requestId = ++_requestId;
    _activeCategory = event.category;
    _query = '';
    final cached = repository.cachedCategoryProducts(event.category!);
    if (cached != null) _sourceProducts = cached;
    final shouldRefresh =
        event.forceRefresh ||
        cached == null ||
        !repository.categoryCacheIsFresh(event.category!);

    if (cached != null) {
      emit(_loaded(isRefreshing: shouldRefresh));
    } else {
      emit(
        ProductsLoading(
          categories: _categories,
          products: _sourceProducts,
          sourceProducts: _sourceProducts,
          activeCategory: _activeCategory,
          isRefreshing: true,
        ),
      );
    }
    if (!shouldRefresh) return;

    try {
      _sourceProducts = await repository.refreshCategoryProducts(
        event.category!,
      );
      if (requestId == _requestId) emit(_loaded());
    } on Exception catch (error) {
      if (requestId != _requestId) return;
      if (cached != null) {
        emit(_loaded(refreshError: _refreshMessage(error.toString())));
      } else {
        emit(
          ProductsFailure(
            error.toString(),
            categories: _categories,
            activeCategory: _activeCategory,
          ),
        );
      }
    }
  }

  void _search(ProductSearchChanged event, Emitter<ProductsState> emit) {
    _query = event.query.trim();
    if (_sourceProducts.isEmpty && state is ProductsLoading) return;
    emit(_loaded());
  }

  ProductsLoaded _loaded({bool isRefreshing = false, String? refreshError}) =>
      ProductsLoaded(
        products: _filteredProducts(),
        sourceProducts: List.unmodifiable(_sourceProducts),
        categories: List.unmodifiable(_categories),
        activeCategory: _activeCategory,
        searchQuery: _query,
        isRefreshing: isRefreshing,
        refreshError: refreshError,
      );

  List<Product> _filteredProducts() {
    if (_query.isEmpty) return List.unmodifiable(_sourceProducts);
    final query = _query.toLowerCase();
    return _sourceProducts
        .where(
          (product) =>
              product.title.toLowerCase().contains(query) ||
              product.category.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  String? _refreshMessage(String? error) => error == null
      ? null
      : 'Could not refresh the catalog. Showing saved products where available.';
}
