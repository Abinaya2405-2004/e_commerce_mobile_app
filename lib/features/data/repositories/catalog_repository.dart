import '../../../core/network/api_service.dart';
import '../datasources/hive_catalog_local_data_source.dart';
import '../models/product.dart';

class CatalogRepository {
  CatalogRepository(this.api, this.localDataSource);

  final ApiService api;
  final HiveCatalogLocalDataSource localDataSource;
  Future<List<Product>>? _productsRequest;
  Future<List<String>>? _categoriesRequest;
  final Map<String, Future<List<Product>>> _categoryRequests = {};

  List<Product>? cachedProducts() => localDataSource.products();
  List<String>? cachedCategories() => localDataSource.categories();
  List<Product>? cachedCategoryProducts(String category) =>
      localDataSource.products(category: category);

  bool productsCacheIsFresh() => localDataSource.productsAreFresh();
  bool categoriesCacheIsFresh() => localDataSource.categoriesAreFresh();
  bool categoryCacheIsFresh(String category) =>
      localDataSource.productsAreFresh(category: category);

  Future<List<Product>> refreshProducts() async {
    final activeRequest = _productsRequest;
    if (activeRequest != null) return activeRequest;
    final request = _fetchProducts();
    _productsRequest = request;
    try {
      return await request;
    } finally {
      if (identical(_productsRequest, request)) _productsRequest = null;
    }
  }

  Future<List<String>> refreshCategories() async {
    final activeRequest = _categoriesRequest;
    if (activeRequest != null) return activeRequest;
    final request = _fetchCategories();
    _categoriesRequest = request;
    try {
      return await request;
    } finally {
      if (identical(_categoriesRequest, request)) _categoriesRequest = null;
    }
  }

  Future<List<Product>> refreshCategoryProducts(String category) async {
    final activeRequest = _categoryRequests[category];
    if (activeRequest != null) return activeRequest;
    final request = _fetchCategoryProducts(category);
    _categoryRequests[category] = request;
    try {
      return await request;
    } finally {
      if (identical(_categoryRequests[category], request)) {
        _categoryRequests.remove(category);
      }
    }
  }

  Future<void> invalidateCache({String? category}) =>
      localDataSource.invalidate(category: category);

  Future<List<Product>> _fetchProducts() async {
    final records = await api.fetchProducts();
    final products = records.map(Product.fromJson).toList(growable: false);
    await localDataSource.saveProducts(products);
    return products;
  }

  Future<List<String>> _fetchCategories() async {
    final categories = await api.fetchCategories();
    await localDataSource.saveCategories(categories);
    return categories;
  }

  Future<List<Product>> _fetchCategoryProducts(String category) async {
    final records = await api.fetchCategoryProducts(category);
    final products = records.map(Product.fromJson).toList(growable: false);
    await localDataSource.saveProducts(products, category: category);
    return products;
  }
}
