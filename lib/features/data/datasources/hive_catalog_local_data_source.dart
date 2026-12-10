import 'package:hive/hive.dart';

import '../models/product.dart';
import 'catalog_cache_policy.dart';

class HiveCatalogLocalDataSource {
  HiveCatalogLocalDataSource({
    required this.catalogBox,
    required this.cacheTimes,
    this.policy = const CatalogCachePolicy(),
  });

  final Box<List> catalogBox;
  final Box<DateTime> cacheTimes;
  final CatalogCachePolicy policy;

  String _categoryKey(String category) => 'category:$category';

  List<Product>? products({String? category}) {
    final value = catalogBox.get(
      category == null ? 'products' : _categoryKey(category),
    );
    return value?.cast<Product>().toList();
  }

  List<String>? categories() =>
      catalogBox.get('categories')?.cast<String>().toList();

  bool productsAreFresh({String? category, DateTime? now}) {
    final key = category == null ? 'products' : _categoryKey(category);
    return policy.isFresh(cacheTimes.get(key), now: now);
  }

  bool categoriesAreFresh({DateTime? now}) =>
      policy.isFresh(cacheTimes.get('categories'), now: now);

  Future<void> saveProducts(
    List<Product> products, {
    String? category,
    DateTime? savedAt,
  }) async {
    final key = category == null ? 'products' : _categoryKey(category);
    await catalogBox.put(key, List<Product>.unmodifiable(products));
    await cacheTimes.put(key, savedAt ?? DateTime.now());
  }

  Future<void> saveCategories(
    List<String> categories, {
    DateTime? savedAt,
  }) async {
    await catalogBox.put('categories', List<String>.unmodifiable(categories));
    await cacheTimes.put('categories', savedAt ?? DateTime.now());
  }

  Future<void> invalidate({String? category}) async {
    if (category != null) {
      final key = _categoryKey(category);
      await catalogBox.delete(key);
      await cacheTimes.delete(key);
      return;
    }
    final keys = catalogBox.keys.toList();
    final timeKeys = cacheTimes.keys.toList();
    await catalogBox.deleteAll(keys);
    await cacheTimes.deleteAll(timeKeys);
  }
}
