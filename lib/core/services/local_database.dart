import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/data/models/hive_adapters.dart';
import '../../features/data/models/product.dart';
import '../../features/data/models/shop_models.dart';

class LocalDatabase {
  LocalDatabase._();

  static final instance = LocalDatabase._();

  static const usersBoxName = 'users';
  static const sessionBoxName = 'session';
  static const cartBoxName = 'cart_v2';
  static const wishlistBoxName = 'wishlist_v2';
  static const addressesBoxName = 'addresses_v2';
  static const ordersBoxName = 'orders_v2';
  static const catalogBoxName = 'catalog_v5';
  static const cacheTimesBoxName = 'cache_times_v2';

  Future<void> initialize() async {
    await Hive.initFlutter();
    registerAdapters();
    await openBoxes();
  }

  static void registerAdapters() {
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(ProductAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(CartItemAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(AddressAdapter());
    if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(OrderItemAdapter());
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(CustomerOrderAdapter());
    }
  }

  static Future<void> openBoxes() async {
    await _openBox<Map>(usersBoxName);
    await _openBox<Map>(sessionBoxName);
    await _openBox<CartItem>(cartBoxName);
    await _openBox<Product>(wishlistBoxName);
    await _openBox<Address>(addressesBoxName);
    await _openBox<CustomerOrder>(ordersBoxName);
    final catalogWasReset = await _openCacheBox<List>(catalogBoxName);
    final cacheTimesWereReset = await _openCacheBox<DateTime>(
      cacheTimesBoxName,
    );
    if (catalogWasReset && !cacheTimesWereReset) {
      await _clearCacheTimes();
    }
  }

  static Future<void> _openBox<E>(String name) async {
    try {
      await Hive.openBox<E>(name);
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        LocalDatabaseException(name, error),
        stackTrace,
      );
    }
  }

  static Future<bool> _openCacheBox<E>(String name) async {
    LazyBox<E>? inspectionBox;
    try {
      inspectionBox = await Hive.openLazyBox<E>(name);
      for (final key in inspectionBox.keys) {
        await inspectionBox.get(key);
      }
      await inspectionBox.close();
      inspectionBox = null;
      await Hive.openBox<E>(name);
      return false;
    } on HiveError catch (error, stackTrace) {
      if (inspectionBox?.isOpen ?? false) {
        await inspectionBox!.close();
      }
      if (!error.message.startsWith('Cannot read, unknown typeId:')) {
        Error.throwWithStackTrace(
          LocalDatabaseException(name, error),
          stackTrace,
        );
      }

      debugPrint('Discarding unreadable Hive cache "$name": $error');
      try {
        await Hive.deleteBoxFromDisk(name);
        await Hive.openBox<E>(name);
        return true;
      } catch (recoveryError, recoveryStackTrace) {
        Error.throwWithStackTrace(
          LocalDatabaseException(name, recoveryError),
          recoveryStackTrace,
        );
      }
    } catch (error, stackTrace) {
      if (inspectionBox?.isOpen ?? false) {
        await inspectionBox!.close();
      }
      Error.throwWithStackTrace(
        LocalDatabaseException(name, error),
        stackTrace,
      );
    }
  }

  static Future<void> _clearCacheTimes() async {
    try {
      await Hive.box<DateTime>(cacheTimesBoxName).clear();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        LocalDatabaseException(cacheTimesBoxName, error),
        stackTrace,
      );
    }
  }

  Box<Map> get users => Hive.box<Map>(usersBoxName);
  Box<Map> get session => Hive.box<Map>(sessionBoxName);
  Box<CartItem> get cart => Hive.box<CartItem>(cartBoxName);
  Box<Product> get wishlist => Hive.box<Product>(wishlistBoxName);
  Box<Address> get addresses => Hive.box<Address>(addressesBoxName);
  Box<CustomerOrder> get orders => Hive.box<CustomerOrder>(ordersBoxName);
  Box<List> get catalog => Hive.box<List>(catalogBoxName);
  Box<DateTime> get cacheTimes => Hive.box<DateTime>(cacheTimesBoxName);
}

class LocalDatabaseException implements Exception {
  const LocalDatabaseException(this.boxName, this.cause);

  final String boxName;
  final Object cause;

  @override
  String toString() => 'Failed to initialize Hive box "$boxName": $cause';
}
