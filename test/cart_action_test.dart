import 'dart:async';
import 'dart:io';

import 'package:e_commerce/core/network/api_client.dart';
import 'package:e_commerce/core/network/api_service.dart';
import 'package:e_commerce/core/theme/app_theme.dart';
import 'package:e_commerce/features/data/datasources/hive_catalog_local_data_source.dart';
import 'package:e_commerce/features/data/datasources/hive_shop_local_data_source.dart';
import 'package:e_commerce/features/data/models/hive_adapters.dart';
import 'package:e_commerce/features/data/models/product.dart';
import 'package:e_commerce/features/data/models/shop_models.dart';
import 'package:e_commerce/features/data/repositories/catalog_repository.dart';
import 'package:e_commerce/features/data/repositories/shop_repository.dart';
import 'package:e_commerce/features/presentation/blocs/products/products_bloc.dart';
import 'package:e_commerce/features/presentation/blocs/products/products_event.dart';
import 'package:e_commerce/features/presentation/blocs/products/products_state.dart';
import 'package:e_commerce/features/presentation/blocs/shop/shop_bloc.dart';
import 'package:e_commerce/features/presentation/blocs/shop/shop_event.dart';
import 'package:e_commerce/features/presentation/screens/shop/cart_screen.dart';
import 'package:e_commerce/features/presentation/screens/shop/checkout_screen.dart';
import 'package:e_commerce/features/presentation/screens/shop/payment_screen.dart';
import 'package:e_commerce/features/presentation/screens/catalog/product_detail_screen.dart';
import 'package:e_commerce/features/presentation/screens/profile/addresses_screen.dart';
import 'package:e_commerce/features/presentation/screens/profile/order_detail_screen.dart';
import 'package:e_commerce/features/presentation/screens/profile/orders_screen.dart';
import 'package:e_commerce/features/presentation/screens/shop/order_success_screen.dart';
import 'package:e_commerce/features/presentation/widgets/add_to_bag_button.dart';
import 'package:e_commerce/features/presentation/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory directory;
  late Box<CartItem> cart;
  late Box<Product> wishlist;
  late Box<Address> addresses;
  late Box<CustomerOrder> orders;
  late Box<List> catalog;
  late Box<DateTime> cacheTimes;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('oliva-cart-action-');
    Hive.init(directory.path);
    Hive.registerAdapter(ProductAdapter());
    Hive.registerAdapter(CartItemAdapter());
    Hive.registerAdapter(AddressAdapter());
    Hive.registerAdapter(OrderItemAdapter());
    Hive.registerAdapter(CustomerOrderAdapter());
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

  setUp(() async {
    await cart.clear();
    await wishlist.clear();
    await addresses.clear();
    await orders.clear();
    await catalog.clear();
    await cacheTimes.clear();
  });

  testWidgets('order success screen uses a dark olive palette in dark mode', (
    tester,
  ) async {
    const order = CustomerOrder(
      id: 8,
      orderNumber: 'MW-ORDER-8',
      total: 32,
      subtotal: 30,
      discount: 0,
      deliveryFee: 2,
      paymentMethod: 'Card',
      status: 'placed',
      createdAt: '2026-12-11',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.dark,
        home: const OrderSuccessScreen(order: order),
      ),
    );
    await tester.pump(const Duration(seconds: 2));

    final title = tester.widget<Text>(find.text('Order Placed Successfully!'));
    final card = tester.widget<Card>(find.byType(Card).first);
    expect(title.style?.color, const Color(0xFFF3F2E9));
    expect(card.color, const Color(0xFF1D2A20));
    expect(card.shape, isA<RoundedRectangleBorder>());
    expect(tester.takeException(), isNull);
  });

  testWidgets('order success screen keeps its light theme colors', (
    tester,
  ) async {
    const order = CustomerOrder(
      id: 8,
      orderNumber: 'MW-ORDER-8',
      total: 32,
      subtotal: 30,
      discount: 0,
      deliveryFee: 2,
      paymentMethod: 'Card',
      status: 'placed',
      createdAt: '2026-12-11',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const OrderSuccessScreen(order: order),
      ),
    );
    await tester.pump(const Duration(seconds: 2));

    final title = tester.widget<Text>(find.text('Order Placed Successfully!'));
    final card = tester.widget<Card>(find.byType(Card).first);
    expect(title.style?.color, AppTheme.light.colorScheme.onSurface);
    expect(card.color, AppTheme.light.colorScheme.secondaryContainer);
    expect(card.shape, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('add-to-bag button confirms the cart update', (tester) async {
    final shopBloc = await _createShopBloc(
      cart: cart,
      wishlist: wishlist,
      addresses: addresses,
      orders: orders,
      userId: null,
    );
    addTearDown(shopBloc.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider.value(
          value: shopBloc,
          child: Scaffold(
            body: Center(child: AddToBagButton(product: _product)),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Add to bag'));
    await tester.pumpAndSettle();

    expect(shopBloc.state.cartCount, 1);
    expect(cart.isEmpty, isTrue);
    expect(find.text('Added to your bag'), findsOneWidget);
  });

  testWidgets('product card quick-add adds without opening its detail route', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    final shopBloc = await _createShopBloc(
      cart: cart,
      wishlist: wishlist,
      addresses: addresses,
      orders: orders,
      userId: null,
    );
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, _) => Scaffold(
            body: Center(child: ProductCard(product: _product, width: 145)),
          ),
        ),
        GoRoute(
          path: '/product/:id',
          builder: (_, _) => const Scaffold(body: Text('Product detail')),
        ),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(shopBloc.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: shopBloc,
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byTooltip('Add to bag'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(shopBloc.state.cartCount, 1);
    expect(find.text('Product detail'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Buy now adds the product before opening checkout', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    final shopBloc = await _createShopBloc(
      cart: cart,
      wishlist: wishlist,
      addresses: addresses,
      orders: orders,
      userId: null,
    );
    final localCatalog = HiveCatalogLocalDataSource(
      catalogBox: catalog,
      cacheTimes: cacheTimes,
    );
    final productsBloc = ProductsBloc(
      _CachedCatalogRepository(ApiService(ApiClient()), localCatalog),
    );
    final loaded = productsBloc.stream.firstWhere(
      (state) => state is ProductsLoaded,
    );
    productsBloc.add(const ProductsFetched());
    await loaded;

    final router = GoRouter(
      initialLocation: '/product/7',
      routes: [
        GoRoute(
          path: '/product/:id',
          builder: (_, state) => ProductDetailScreen(
            productId: int.parse(state.pathParameters['id']!),
          ),
        ),
        GoRoute(path: '/checkout', builder: (_, _) => const CheckoutScreen()),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(shopBloc.close);
    addTearDown(productsBloc.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: shopBloc),
          BlocProvider.value(value: productsBloc),
        ],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.ensureVisible(find.text('Buy now'));
    await tester.tap(find.text('Buy now'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Test product'), findsOneWidget);
    expect(find.text('\$12.50'), findsWidgets);
    expect(shopBloc.state.cartCount, 1);
    expect(shopBloc.state.cart.single.quantity, 1);
    expect(find.text('Each: \$12.50  Qty: 1'), findsOneWidget);
    expect(find.byTooltip('Increase quantity'), findsNothing);
  });

  testWidgets('cart owns quantity controls and updates item pricing', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    final shopBloc = await _createShopBloc(
      cart: cart,
      wishlist: wishlist,
      addresses: addresses,
      orders: orders,
      userId: null,
    );
    final added = shopBloc.stream.firstWhere((state) => state.cartCount == 1);
    shopBloc.add(CartItemAdded(_product));
    await added;

    final router = GoRouter(
      initialLocation: '/cart',
      routes: [
        GoRoute(path: '/cart', builder: (_, _) => const CartScreen()),
        GoRoute(
          path: '/checkout',
          builder: (_, _) => const Scaffold(body: Text('Checkout page')),
        ),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(shopBloc.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: shopBloc,
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pump();
    expect(find.text('Each: \$12.50'), findsOneWidget);

    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(shopBloc.state.cart.single.quantity, 2);
    expect(find.text('Total: \$25.00'), findsOneWidget);
    expect(find.text('\$25.00'), findsOneWidget);

    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Checkout page'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('checkout clearly handles accounts without saved addresses', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    final shopBloc = await _createShopBloc(
      cart: cart,
      wishlist: wishlist,
      addresses: addresses,
      orders: orders,
      userId: null,
    );
    final added = shopBloc.stream.firstWhere((state) => state.cartCount == 1);
    shopBloc.add(CartItemAdded(_product));
    await added;
    addTearDown(shopBloc.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider.value(
          value: shopBloc,
          child: const CheckoutScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('No delivery address saved yet. Add one to continue.'),
      findsOneWidget,
    );
    expect(find.byType(RadioListTile<int>), findsNothing);
    expect(find.text('Continue to payment'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('checkout passes address to payment and places the order', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    const address = Address(
      id: 1,
      label: 'Home',
      name: 'Test customer',
      phone: '5550100',
      line1: '10 Main Street',
      city: 'Test City',
      postalCode: '12345',
    );
    final repository = _CheckoutFlowRepository(
      HiveShopLocalDataSource(
        cartBox: cart,
        wishlistBox: wishlist,
        addressBox: addresses,
        orderBox: orders,
      ),
      address,
    );
    final shopBloc = ShopBloc(repository);
    final loaded = shopBloc.stream.firstWhere((state) => state.cartCount == 1);
    shopBloc.add(const ShopSessionChanged(42));
    await loaded;

    final router = GoRouter(
      initialLocation: '/checkout',
      routes: [
        GoRoute(path: '/checkout', builder: (_, _) => const CheckoutScreen()),
        GoRoute(
          path: '/payment',
          builder: (_, state) =>
              PaymentScreen(address: state.extra! as Address),
        ),
        GoRoute(
          path: '/order-success',
          builder: (_, state) =>
              OrderSuccessScreen(order: state.extra! as CustomerOrder),
        ),
        GoRoute(
          path: '/orders/:id',
          builder: (_, state) => Scaffold(
            body: Text('Viewed order ${state.pathParameters['id']}'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(shopBloc.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: shopBloc,
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Test customer'), findsOneWidget);
    expect(find.byTooltip('Increase quantity'), findsNothing);

    await tester.tap(find.text('Continue to payment'));
    await tester.pumpAndSettle();
    expect(find.text('Payment'), findsOneWidget);
    expect(
      find.textContaining('10 Main Street, Test City, 12345'),
      findsOneWidget,
    );

    await tester.tap(find.text('UPI'));
    await tester.scrollUntilVisible(
      find.text('Place order'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Place order'));
    await tester.pumpAndSettle();
    expect(find.text('Order Placed Successfully!'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('MWTEST'), findsOneWidget);
    expect(find.text('Payment method'), findsOneWidget);
    expect(find.text('UPI'), findsOneWidget);
    expect(find.text('View Order'), findsOneWidget);
    expect(find.text('Continue Shopping'), findsOneWidget);
    expect(repository.submittedPaymentMethod, 'UPI');
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('View Order'));
    await tester.pumpAndSettle();
    expect(find.text('Viewed order 1'), findsOneWidget);
  });

  test(
    'duplicate order submissions are ignored while the first is pending',
    () async {
      const address = Address(
        id: 1,
        label: 'Home',
        name: 'Test customer',
        phone: '5550100',
        line1: '10 Main Street',
        city: 'Test City',
        postalCode: '12345',
      );
      final orderGate = Completer<void>();
      final orderStarted = Completer<void>();
      final repository = _CheckoutFlowRepository(
        HiveShopLocalDataSource(
          cartBox: cart,
          wishlistBox: wishlist,
          addressBox: addresses,
          orderBox: orders,
        ),
        address,
        orderGate: orderGate,
        orderStarted: orderStarted,
      );
      final shopBloc = ShopBloc(repository);
      addTearDown(shopBloc.close);
      final loaded = shopBloc.stream.firstWhere(
        (state) => state.cartCount == 1,
      );
      shopBloc.add(const ShopSessionChanged(42));
      await loaded;

      final placed = shopBloc.stream.firstWhere(
        (state) => state.lastPlacedOrder != null,
      );
      const event = OrderSubmitted(
        address: address,
        paymentMethod: 'Cash on Delivery',
      );
      shopBloc
        ..add(event)
        ..add(event);
      await orderStarted.future;
      expect(repository.orderSubmissionCount, 1);
      orderGate.complete();
      final state = await placed;
      expect(state.lastPlacedOrder?.orderNumber, 'MWTEST');
      expect(repository.orderSubmissionCount, 1);
    },
  );

  test('failed order placement does not emit a successful order', () async {
    const address = Address(
      id: 1,
      label: 'Home',
      name: 'Test customer',
      phone: '5550100',
      line1: '10 Main Street',
      city: 'Test City',
      postalCode: '12345',
    );
    final repository = _CheckoutFlowRepository(
      HiveShopLocalDataSource(
        cartBox: cart,
        wishlistBox: wishlist,
        addressBox: addresses,
        orderBox: orders,
      ),
      address,
      failOrder: true,
    );
    final shopBloc = ShopBloc(repository);
    addTearDown(shopBloc.close);
    final loaded = shopBloc.stream.firstWhere((state) => state.cartCount == 1);
    shopBloc.add(const ShopSessionChanged(42));
    await loaded;

    final failed = shopBloc.stream.firstWhere((state) => state.error != null);
    shopBloc.add(const OrderSubmitted(address: address, paymentMethod: 'UPI'));
    final state = await failed;
    expect(state.lastPlacedOrder, isNull);
    expect(state.isPlacingOrder, isFalse);
    expect(state.error, contains('Order could not be saved'));
  });

  testWidgets('profile displays saved data and handles legacy order dates', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    const address = Address(
      id: 8,
      label: 'Home',
      name: 'Test customer',
      phone: '5550100',
      line1: '123 Main Street',
      city: 'Test City',
      postalCode: '12345',
    );
    const order = CustomerOrder(
      id: 9,
      orderNumber: 'MW9',
      total: 25,
      subtotal: 25,
      discount: 0,
      deliveryFee: 0,
      paymentMethod: 'Cash on Delivery',
      status: 'Order Placed',
      createdAt: '',
    );
    final repository = _ProfileShopRepository(
      HiveShopLocalDataSource(
        cartBox: cart,
        wishlistBox: wishlist,
        addressBox: addresses,
        orderBox: orders,
      ),
      address: address,
      order: order,
    );
    final shopBloc = ShopBloc(repository);
    final loaded = shopBloc.stream.firstWhere(
      (state) => state.orders.isNotEmpty,
    );
    shopBloc.add(const ShopSessionChanged(42));
    await loaded;

    final router = GoRouter(
      initialLocation: '/orders',
      routes: [
        GoRoute(path: '/orders', builder: (_, _) => const OrdersScreen()),
        GoRoute(
          path: '/orders/:id',
          builder: (_, state) => OrderDetailScreen(
            orderId: int.parse(state.pathParameters['id']!),
          ),
        ),
        GoRoute(path: '/addresses', builder: (_, _) => const AddressesScreen()),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(shopBloc.close);

    await tester.pumpWidget(
      BlocProvider.value(
        value: shopBloc,
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('MW9'), findsOneWidget);
    expect(find.textContaining('Date unavailable'), findsOneWidget);

    await tester.tap(find.text('MW9'));
    await tester.pumpAndSettle();
    expect(find.text('Order details'), findsOneWidget);
    expect(find.textContaining('Date unavailable'), findsOneWidget);

    router.go('/addresses');
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.textContaining('123 Main Street'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('profile records load from Hive for the signed-in user', () async {
    const address = Address(
      id: 8,
      label: 'Home',
      name: 'Test customer',
      phone: '5550100',
      line1: '123 Main Street',
      city: 'Test City',
      postalCode: '12345',
    );
    const order = CustomerOrder(
      id: 9,
      orderNumber: 'MW9',
      total: 25,
      subtotal: 25,
      discount: 0,
      deliveryFee: 0,
      paymentMethod: 'Cash on Delivery',
      status: 'Order Placed',
      createdAt: '2026-12-10',
    );
    await addresses.put('42:8', address);
    await orders.put('42:9', order);

    final shopBloc = await _createShopBloc(
      cart: cart,
      wishlist: wishlist,
      addresses: addresses,
      orders: orders,
    );
    try {
      final loaded = shopBloc.stream.firstWhere(
        (state) => state.addresses.isNotEmpty && state.orders.isNotEmpty,
      );
      shopBloc.add(const ShopSessionChanged(42));
      shopBloc
        ..add(const AddressesRequested())
        ..add(const OrdersRequested());
      await loaded;

      expect(shopBloc.state.addresses.single.id, address.id);
      expect(shopBloc.state.orders.single.orderNumber, order.orderNumber);
    } finally {
      await shopBloc.close();
    }
  });

  test('cart event persists the item for the active user', () async {
    final shopBloc = await _createShopBloc(
      cart: cart,
      wishlist: wishlist,
      addresses: addresses,
      orders: orders,
    );
    try {
      final added = shopBloc.stream.firstWhere((state) => state.cartCount == 1);
      shopBloc.add(CartItemAdded(_product));
      await added;

      expect(cart.get('42:7')?.quantity, 1);
      expect(shopBloc.state.cartCount, 1);
    } finally {
      await shopBloc.close();
    }
  });
}

Future<ShopBloc> _createShopBloc({
  required Box<CartItem> cart,
  required Box<Product> wishlist,
  required Box<Address> addresses,
  required Box<CustomerOrder> orders,
  int? userId = 42,
}) async {
  final repository = ShopRepository(
    HiveShopLocalDataSource(
      cartBox: cart,
      wishlistBox: wishlist,
      addressBox: addresses,
      orderBox: orders,
    ),
  );
  await repository.loadSession(userId);
  return ShopBloc(repository);
}

const _product = Product(
  id: 7,
  title: 'Test product',
  price: 12.5,
  description: 'Description',
  category: 'electronics',
  image: 'https://example.invalid/product.png',
);

class _CachedCatalogRepository extends CatalogRepository {
  _CachedCatalogRepository(super.api, super.localDataSource);

  @override
  List<Product> cachedProducts() => [_product];

  @override
  List<String> cachedCategories() => ['electronics'];

  @override
  bool productsCacheIsFresh() => true;

  @override
  bool categoriesCacheIsFresh() => true;
}

class _CheckoutFlowRepository extends ShopRepository {
  _CheckoutFlowRepository(
    super.localDataSource,
    this.address, {
    this.failOrder = false,
    this.orderGate,
    this.orderStarted,
  });

  final Address address;
  final bool failOrder;
  final Completer<void>? orderGate;
  final Completer<void>? orderStarted;
  String? submittedPaymentMethod;
  int orderSubmissionCount = 0;

  @override
  Future<void> loadSession(int? userId) async {
    cart = [
      const CartItem(
        productId: 7,
        title: 'Test product',
        price: 12.5,
        image: '',
        quantity: 1,
      ),
    ];
  }

  @override
  Future<List<Address>> addresses() async => [address];

  @override
  Future<List<CustomerOrder>> orders() async => [];

  @override
  Future<List<Product>> wishlistProducts() async => [];

  @override
  Future<CustomerOrder> placeOrder(
    Address orderAddress,
    String paymentMethod,
  ) async {
    orderSubmissionCount++;
    orderStarted?.complete();
    if (failOrder) throw Exception('Simulated order failure');
    if (orderGate != null) await orderGate!.future;
    submittedPaymentMethod = paymentMethod;
    cart = [];
    return CustomerOrder(
      id: 1,
      orderNumber: 'MWTEST',
      total: 12.5,
      subtotal: 12.5,
      discount: 0,
      deliveryFee: 0,
      paymentMethod: paymentMethod,
      status: 'Order Placed',
      createdAt: DateTime.now().toIso8601String(),
      address: orderAddress,
    );
  }
}

class _ProfileShopRepository extends ShopRepository {
  _ProfileShopRepository(
    super.localDataSource, {
    required this.address,
    required this.order,
  });

  final Address address;
  final CustomerOrder order;

  @override
  Future<void> loadSession(int? userId) async {
    cart = [];
  }

  @override
  Future<List<Address>> addresses() async => [address];

  @override
  Future<List<CustomerOrder>> orders() async => [order];

  @override
  Future<List<Product>> wishlistProducts() async => [];
}
