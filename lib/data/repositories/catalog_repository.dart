import '../models/product.dart';
import '../../core/services/fake_store_service.dart';

class CatalogRepository {
  CatalogRepository(this.service);
  final FakeStoreService service;

  Future<List<Product>> getProducts() async {
    final data = await service.getProducts();
    return data
        .map((item) => Product.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<List<String>> getCategories() async {
    final data = await service.getCategories();
    return data.map((item) => item.toString()).toList();
  }

  Future<List<Product>> getCategoryProducts(String category) async {
    final data = await service.getCategoryProducts(category);
    return data
        .map((item) => Product.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }
}
