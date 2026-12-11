import 'dart:io';

import 'package:e_commerce/core/theme/app_theme.dart';
import 'package:e_commerce/features/data/datasources/hive_shop_local_data_source.dart';
import 'package:e_commerce/features/data/models/hive_adapters.dart';
import 'package:e_commerce/features/data/models/product.dart';
import 'package:e_commerce/features/data/models/shop_models.dart';
import 'package:e_commerce/features/data/repositories/shop_repository.dart';
import 'package:e_commerce/features/presentation/blocs/shop/shop_bloc.dart';
import 'package:e_commerce/features/presentation/screens/main_shell.dart';
import 'package:e_commerce/features/presentation/screens/splash_screen.dart';
import 'package:e_commerce/features/presentation/widgets/promo_carousel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';

late Directory _hiveDirectory;
late Box<CartItem> _cart;
late Box<Product> _wishlist;
late Box<Address> _addresses;
late Box<CustomerOrder> _orders;

void main() {
  setUpAll(() async {
    _hiveDirectory = await Directory.systemTemp.createTemp('oliva-store-test-');
    Hive.init(_hiveDirectory.path);
    Hive.registerAdapter(ProductAdapter());
    Hive.registerAdapter(CartItemAdapter());
    Hive.registerAdapter(AddressAdapter());
    Hive.registerAdapter(OrderItemAdapter());
    Hive.registerAdapter(CustomerOrderAdapter());
    _cart = await Hive.openBox<CartItem>('cart');
    _wishlist = await Hive.openBox<Product>('wishlist');
    _addresses = await Hive.openBox<Address>('addresses');
    _orders = await Hive.openBox<CustomerOrder>('orders');
  });

  tearDownAll(() async {
    await Hive.close();
    await _hiveDirectory.delete(recursive: true);
  });

  testWidgets('promo carousel adapts and advances on narrow and wide screens', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;

    for (final size in [const Size(320, 640), const Size(900, 720)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: PromoCarousel()),
        ),
      );
      await tester.pumpAndSettle();

      final pageView = tester.widget<PageView>(find.byType(PageView));
      final controller = pageView.controller!;
      await tester.pump(const Duration(seconds: 5));
      await tester.pump(const Duration(milliseconds: 600));

      expect(controller.page, closeTo(1, 0.01));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('animated splash continues to the storefront', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);

    final router = GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(
          path: '/splash',
          builder: (_, _) =>
              const SplashScreen(duration: Duration(milliseconds: 100)),
        ),
        GoRoute(
          path: '/home',
          builder: (_, _) => const Scaffold(body: Text('Storefront ready')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pump();
    expect(find.text('Oliva'), findsOneWidget);
    expect(find.text('MediaWave'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Storefront ready'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'olive navigation hides on down-scroll and returns on up-scroll',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);

      final shopBloc = ShopBloc(
        ShopRepository(
          HiveShopLocalDataSource(
            cartBox: _cart,
            wishlistBox: _wishlist,
            addressBox: _addresses,
            orderBox: _orders,
          ),
        ),
      );
      final router = _shellRouter(
        home: ListView.builder(
          itemCount: 30,
          itemBuilder: (_, index) => ListTile(title: Text('Feed $index')),
        ),
      );
      addTearDown(router.dispose);
      addTearDown(shopBloc.close);

      await tester.pumpWidget(
        BlocProvider.value(
          value: shopBloc,
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Categories'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      await tester.drag(find.byType(ListView), const Offset(0, -360));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(SizeTransition).first).height, 0);

      await tester.drag(find.byType(ListView), const Offset(0, 220));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(SizeTransition).first).height,
        greaterThan(0),
      );
      expect(find.text('Home'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Categories'));
      await tester.pumpAndSettle();
      expect(find.text('Categories page'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.shopping_bag_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Cart page'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Categories page'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Open Product'), findsOneWidget);
    },
  );

  testWidgets('Android back pops pushed routes and confirms exit at home', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);

    final shopBloc = _newShopBloc();
    final router = _shellRouter(home: const Text('Home page'));
    addTearDown(router.dispose);
    addTearDown(shopBloc.close);

    var exited = false;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') exited = true;
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.pumpWidget(
      BlocProvider.value(
        value: shopBloc,
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Product'));
    await tester.pumpAndSettle();
    expect(find.text('Product details'), findsOneWidget);
    expect(find.text('Home'), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Home page'), findsOneWidget);
    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Cart page'), findsOneWidget);

    await tester.tap(find.text('Open Checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Checkout page'), findsOneWidget);

    await tester.tap(find.text('Open Add Address'));
    await tester.pumpAndSettle();
    expect(find.text('Add Address page'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Checkout page'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Cart page'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Home page'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Do you want to exit the app?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Home page'), findsOneWidget);
    expect(exited, isFalse);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exit'));
    await tester.pumpAndSettle();
    expect(exited, isTrue);
  });

  testWidgets('iOS edge swipe returns to the previous route', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);

    final shopBloc = _newShopBloc();
    final router = _shellRouter(home: const Text('Home page'));
    addTearDown(router.dispose);
    addTearDown(shopBloc.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: shopBloc,
        child: MaterialApp.router(
          theme: AppTheme.light.copyWith(platform: TargetPlatform.iOS),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Product'));
    await tester.pumpAndSettle();
    expect(find.text('Product details'), findsOneWidget);
    expect(find.text('Home'), findsNothing);

    final gesture = await tester.startGesture(const Offset(1, 400));
    await gesture.moveBy(
      const Offset(320, 0),
      timeStamp: const Duration(milliseconds: 250),
    );
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.text('Home page'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

GoRouter _shellRouter({required Widget home}) => GoRouter(
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (_, _, navigationShell) =>
          MainShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, _) => Scaffold(
                body: Column(
                  children: [
                    TextButton(
                      onPressed: () => context.push('/product/1'),
                      child: const Text('Open Product'),
                    ),
                    Expanded(child: home),
                  ],
                ),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/categories',
              builder: (_, _) => const Scaffold(body: Text('Categories page')),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/wishlist',
              builder: (_, _) => const Scaffold(body: Text('Wishlist page')),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/cart',
              builder: (context, _) => Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Cart page'),
                      TextButton(
                        onPressed: () => context.push('/checkout'),
                        child: const Text('Open Checkout'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (_, _) => const Scaffold(body: Text('Profile page')),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/product/:id',
      builder: (_, _) => const Scaffold(body: Text('Product details')),
    ),
    GoRoute(
      path: '/checkout',
      builder: (context, _) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Checkout page'),
              TextButton(
                onPressed: () => context.push('/addresses/add'),
                child: const Text('Open Add Address'),
              ),
            ],
          ),
        ),
      ),
    ),
    GoRoute(
      path: '/addresses/add',
      builder: (_, _) => const Scaffold(body: Text('Add Address page')),
    ),
  ],
);

ShopBloc _newShopBloc() => ShopBloc(
  ShopRepository(
    HiveShopLocalDataSource(
      cartBox: _cart,
      wishlistBox: _wishlist,
      addressBox: _addresses,
      orderBox: _orders,
    ),
  ),
);
