import 'dart:async';
import 'dart:io';

import 'package:e_commerce/core/network/api_client.dart';
import 'package:e_commerce/core/network/api_service.dart';
import 'package:e_commerce/features/data/datasources/catalog_cache_policy.dart';
import 'package:e_commerce/features/data/datasources/hive_catalog_local_data_source.dart';
import 'package:e_commerce/features/data/models/hive_adapters.dart';
import 'package:e_commerce/features/data/models/product.dart';
import 'package:e_commerce/features/data/repositories/catalog_repository.dart';
import 'package:e_commerce/features/presentation/blocs/products/products_bloc.dart';
import 'package:e_commerce/features/presentation/blocs/products/products_event.dart';
import 'package:e_commerce/features/presentation/blocs/products/products_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory directory;
  late Box<List> catalogBox;
  late Box<DateTime> cacheTimes;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('oliva-catalog-test-');
    Hive.init(directory.path);
    Hive.registerAdapter(ProductAdapter());
    catalogBox = await Hive.openBox<List>('catalog');
    cacheTimes = await Hive.openBox<DateTime>('cache-times');
  });

  tearDownAll(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  setUp(() async {
    await catalogBox.clear();
    await cacheTimes.clear();
  });

  test('cache policy expires at its configured max age', () {
    const policy = CatalogCachePolicy(maxAge: Duration(minutes: 15));
    final now = DateTime.utc(2025, 1, 1);

    expect(policy.isFresh(now, now: now), isTrue);
    expect(
      policy.isFresh(now.subtract(const Duration(minutes: 15)), now: now),
      isFalse,
    );
    expect(
      policy.isFresh(now.add(const Duration(seconds: 1)), now: now),
      isFalse,
    );
  });

  test(
    'cached products render first, survive refresh failure, then update',
    () async {
      final local = HiveCatalogLocalDataSource(
        catalogBox: catalogBox,
        cacheTimes: cacheTimes,
      );
      await local.saveProducts([_product('Saved product')]);
      await local.saveCategories(['Saved category']);
      final api = _FakeApiService()..failProducts = true;
      final repository = CatalogRepository(api, local);
      final bloc = ProductsBloc(repository);
      addTearDown(bloc.close);

      final cachedFuture = bloc.stream.firstWhere(
        (state) => state is ProductsLoaded,
      );
      bloc.add(const ProductsFetched());
      final cached = await cachedFuture;
      expect(cached.products.single.title, 'Saved product');
      expect(api.productCalls, 0);
      expect(api.categoryCalls, 0);

      final failureFuture = bloc.stream.firstWhere(
        (state) => state is ProductsLoaded && state.refreshError != null,
      );
      bloc.add(const ProductsFetched(forceRefresh: true));
      final stale = await failureFuture;
      expect(stale.products.single.title, 'Saved product');
      expect(stale.refreshError, isNotNull);
      expect(api.productCalls, 1);
      expect(repository.cachedProducts()!.single.title, 'Saved product');

      api.failProducts = false;
      final refreshedFuture = bloc.stream.firstWhere(
        (state) =>
            state is ProductsLoaded &&
            !state.isRefreshing &&
            state.products.single.title == 'Fresh product',
      );
      bloc.add(const ProductsFetched(forceRefresh: true));
      final refreshed = await refreshedFuture;
      expect(refreshed.products.single.title, 'Fresh product');
      expect(api.productCalls, 2);
      expect(repository.cachedProducts()!.single.title, 'Fresh product');
    },
  );

  test('refreshes products while categories are still loading', () async {
    final local = HiveCatalogLocalDataSource(
      catalogBox: catalogBox,
      cacheTimes: cacheTimes,
    );
    final api = _FakeApiService()..productGate = Completer<void>();
    final bloc = ProductsBloc(CatalogRepository(api, local));
    addTearDown(bloc.close);

    final loadedFuture = bloc.stream.firstWhere(
      (state) => state is ProductsLoaded && !state.isRefreshing,
    );
    bloc.add(const ProductsFetched());
    await api.productsStarted.future;
    final categoriesStartedBeforeProductsFinished = api.categoryCalls > 0;
    api.productGate!.complete();
    await loadedFuture;

    expect(categoriesStartedBeforeProductsFinished, isTrue);
  });
}

Product _product(String title) => Product(
  id: 1,
  title: title,
  price: 12,
  description: 'Description',
  category: 'Accessories',
  image: 'https://example.com/product.png',
);

class _FakeApiService extends ApiService {
  _FakeApiService() : super(ApiClient());

  int productCalls = 0;
  int categoryCalls = 0;
  bool failProducts = false;
  final productsStarted = Completer<void>();
  Completer<void>? productGate;

  @override
  Future<List<Map<String, dynamic>>> fetchProducts() async {
    productCalls++;
    if (!productsStarted.isCompleted) productsStarted.complete();
    await productGate?.future;
    if (failProducts) throw const ApiException('offline');
    return [
      {
        'id': 2,
        'title': 'Fresh product',
        'price': 18,
        'description': 'Fresh description',
        'category': 'Accessories',
        'image': 'https://example.com/fresh.png',
      },
    ];
  }

  @override
  Future<List<String>> fetchCategories() async {
    categoryCalls++;
    return ['Accessories'];
  }
}
