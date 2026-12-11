import 'dart:io';

import 'package:e_commerce/core/network/api_client.dart';
import 'package:e_commerce/core/network/api_service.dart';
import 'package:e_commerce/core/theme/app_theme.dart';
import 'package:e_commerce/features/data/datasources/hive_auth_local_data_source.dart';
import 'package:e_commerce/features/data/datasources/hive_catalog_local_data_source.dart';
import 'package:e_commerce/features/data/datasources/hive_shop_local_data_source.dart';
import 'package:e_commerce/features/data/models/hive_adapters.dart';
import 'package:e_commerce/features/data/models/product.dart';
import 'package:e_commerce/features/data/models/shop_models.dart';
import 'package:e_commerce/features/data/repositories/auth_repository.dart';
import 'package:e_commerce/features/data/repositories/catalog_repository.dart';
import 'package:e_commerce/features/data/repositories/shop_repository.dart';
import 'package:e_commerce/features/presentation/blocs/auth/auth_bloc.dart';
import 'package:e_commerce/features/presentation/blocs/products/products_bloc.dart';
import 'package:e_commerce/features/presentation/blocs/shop/shop_bloc.dart';
import 'package:e_commerce/features/presentation/screens/home/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory directory;
  late Box<Map> users;
  late Box<Map> sessions;
  late Box<CartItem> cart;
  late Box<Product> wishlist;
  late Box<Address> addresses;
  late Box<CustomerOrder> orders;
  late Box<List> catalog;
  late Box<DateTime> cacheTimes;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('oliva-home-test-');
    Hive.init(directory.path);
    Hive.registerAdapter(ProductAdapter());
    Hive.registerAdapter(CartItemAdapter());
    Hive.registerAdapter(AddressAdapter());
    Hive.registerAdapter(OrderItemAdapter());
    Hive.registerAdapter(CustomerOrderAdapter());
    users = await Hive.openBox<Map>('users');
    sessions = await Hive.openBox<Map>('sessions');
    cart = await Hive.openBox<CartItem>('cart');
    wishlist = await Hive.openBox<Product>('wishlist');
    addresses = await Hive.openBox<Address>('addresses');
    orders = await Hive.openBox<CustomerOrder>('orders');
    catalog = await Hive.openBox<List>('catalog');
    cacheTimes = await Hive.openBox<DateTime>('cache-times');
  });

  tearDownAll(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  testWidgets('home layout fits common phone widths without overflow', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final api = ApiService(ApiClient());
    final authBloc = AuthBloc(
      AuthRepository(
        HiveAuthLocalDataSource(users: users, sessions: sessions),
        api,
      ),
    );
    final productsBloc = ProductsBloc(
      CatalogRepository(
        api,
        HiveCatalogLocalDataSource(catalogBox: catalog, cacheTimes: cacheTimes),
      ),
    );
    final shopBloc = ShopBloc(
      ShopRepository(
        HiveShopLocalDataSource(
          cartBox: cart,
          wishlistBox: wishlist,
          addressBox: addresses,
          orderBox: orders,
        ),
      ),
    );
    addTearDown(() async {
      await authBloc.close();
      await productsBloc.close();
      await shopBloc.close();
    });

    for (final theme in [AppTheme.light, AppTheme.dark]) {
      final app = MultiBlocProvider(
        providers: [
          BlocProvider.value(value: authBloc),
          BlocProvider.value(value: productsBloc),
          BlocProvider.value(value: shopBloc),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: theme.brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          home: const HomeScreen(),
        ),
      );

      for (final width in [320.0, 390.0, 430.0]) {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(app);
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Shop the sale'), findsOneWidget);
        expect(find.text('THE EVERYDAY\nEDIT'), findsOneWidget);
        final searchField = tester.widget<TextField>(find.byType(TextField));
        expect(searchField.textAlignVertical, TextAlignVertical.center);
        expect(searchField.decoration?.hintStyle?.fontSize, greaterThan(12));
        await tester.scrollUntilVisible(
          find.text('Electronics'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Electronics'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Trending Now'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Trending Now'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    }
  });
}
