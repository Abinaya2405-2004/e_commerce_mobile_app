// ignore_for_file: unnecessary_underscores
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'presentation/blocs/auth/auth_cubit.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/register_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/catalog/categories_screen.dart';
import 'presentation/screens/catalog/product_detail_screen.dart';
import 'presentation/screens/shop/wishlist_screen.dart';
import 'presentation/screens/shop/cart_screen.dart';
import 'presentation/screens/shop/checkout_screen.dart';
import 'presentation/screens/shop/order_success_screen.dart';
import 'presentation/screens/profile/orders_screen.dart';
import 'presentation/screens/profile/order_detail_screen.dart';
import 'presentation/screens/profile/addresses_screen.dart';
import 'presentation/screens/profile/profile_screen.dart';
import 'presentation/screens/main_shell.dart';

class AppRouter {
  AppRouter({required this.authCubit}) {
    router = GoRouter(
      initialLocation: '/home',
      refreshListenable: GoRouterRefreshStream(authCubit.stream),
      redirect: (context, state) {
        final loggedIn = authCubit.state.isAuthenticated;
        final loggingIn =
            state.matchedLocation == '/login' ||
            state.matchedLocation == '/register';
        if (!loggedIn && !loggingIn) return '/login';
        if (loggedIn && loggingIn) return '/home';
        return null;
      },
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
        GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
        ShellRoute(
          builder: (_, __, child) => MainShell(child: child),
          routes: [
            GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
            GoRoute(
              path: '/categories',
              builder: (_, __) => const CategoriesScreen(),
            ),
            GoRoute(
              path: '/wishlist',
              builder: (_, __) => const WishlistScreen(),
            ),
            GoRoute(path: '/cart', builder: (_, __) => const CartScreen()),
            GoRoute(
              path: '/profile',
              builder: (_, __) => const ProfileScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/product/:id',
          builder: (_, state) => ProductDetailScreen(
            productId: int.parse(state.pathParameters['id']!),
          ),
        ),
        GoRoute(path: '/checkout', builder: (_, __) => const CheckoutScreen()),
        GoRoute(
          path: '/order-success',
          builder: (_, state) => OrderSuccessScreen(
            orderNumber: state.extra as String? ?? 'Confirmed',
          ),
        ),
        GoRoute(path: '/orders', builder: (_, __) => const OrdersScreen()),
        GoRoute(
          path: '/orders/:id',
          builder: (_, state) => OrderDetailScreen(
            orderId: int.parse(state.pathParameters['id']!),
          ),
        ),
        GoRoute(
          path: '/addresses',
          builder: (_, __) => const AddressesScreen(),
        ),
      ],
    );
  }

  final AuthCubit authCubit;
  late final GoRouter router;

  Widget get app => MaterialApp.router(
    title: 'MediaWave Store',
    debugShowCheckedModeBanner: false,
    themeMode: ThemeMode.system,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    ),
    darkTheme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF6750A4),
        brightness: Brightness.dark,
      ),
    ),
    routerConfig: router,
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }
  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
