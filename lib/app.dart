// ignore_for_file: unnecessary_underscores
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/app_theme.dart';
import 'features/data/models/shop_models.dart';
import 'features/presentation/blocs/auth/auth_bloc.dart';
import 'features/presentation/screens/auth/login_screen.dart';
import 'features/presentation/screens/auth/forgot_password_screen.dart';
import 'features/presentation/screens/auth/register_screen.dart';
import 'features/presentation/screens/home/home_screen.dart';
import 'features/presentation/screens/catalog/categories_screen.dart';
import 'features/presentation/screens/catalog/product_detail_screen.dart';
import 'features/presentation/screens/shop/cart_screen.dart';
import 'features/presentation/screens/shop/wishlist_screen.dart';
import 'features/presentation/screens/shop/checkout_screen.dart';
import 'features/presentation/screens/shop/payment_screen.dart';
import 'features/presentation/screens/shop/order_success_screen.dart';
import 'features/presentation/screens/profile/orders_screen.dart';
import 'features/presentation/screens/profile/order_detail_screen.dart';
import 'features/presentation/screens/profile/addresses_screen.dart';
import 'features/presentation/screens/profile/add_address_screen.dart';
import 'features/presentation/screens/profile/profile_screen.dart';
import 'features/presentation/screens/main_shell.dart';
import 'features/presentation/screens/search/search_screen.dart';
import 'features/presentation/screens/splash_screen.dart';

class AppRouter {
  AppRouter({required this.authBloc}) {
    router = GoRouter(
      initialLocation: '/splash',
      refreshListenable: GoRouterRefreshStream(authBloc.stream),
      redirect: (context, state) {
        if (state.matchedLocation == '/splash') return null;
        final loggedIn = authBloc.state.isAuthenticated;
        final loggingIn =
            state.matchedLocation == '/login' ||
            state.matchedLocation == '/register' ||
            state.matchedLocation == '/forgot-password';
        if (!loggedIn && !loggingIn) return '/login';
        if (loggedIn && loggingIn) return '/home';
        return null;
      },
      routes: [
        GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
        GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
        GoRoute(
          path: '/forgot-password',
          builder: (_, __) => const ForgotPasswordScreen(),
        ),
        GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
        StatefulShellRoute.indexedStack(
          builder: (_, __, navigationShell) =>
              MainShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/categories',
                  builder: (_, __) => const CategoriesScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/wishlist',
                  builder: (_, __) => const WishlistScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(path: '/cart', builder: (_, __) => const CartScreen()),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/profile',
                  builder: (_, __) => const ProfileScreen(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/product/:id',
          builder: (_, state) => ProductDetailScreen(
            productId: int.parse(state.pathParameters['id']!),
          ),
        ),
        GoRoute(path: '/search', builder: (_, __) => const SearchScreen()),
        GoRoute(path: '/checkout', builder: (_, __) => const CheckoutScreen()),
        GoRoute(
          path: '/payment',
          builder: (_, state) => PaymentScreen(address: state.extra as Address),
        ),
        GoRoute(
          path: '/order-success',
          builder: (_, state) =>
              OrderSuccessScreen(order: state.extra as CustomerOrder),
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
        GoRoute(
          path: '/addresses/add',
          builder: (_, __) => const AddAddressScreen(),
        ),
      ],
    );
  }

  final AuthBloc authBloc;
  late final GoRouter router;

  Widget get app => MaterialApp.router(
    title: 'Oliva',
    debugShowCheckedModeBanner: false,
    themeMode: ThemeMode.system,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    routerConfig: router,
    builder: (context, child) => Theme(
      data: AppTheme.responsiveTypography(context, Theme.of(context)),
      child: child ?? const SizedBox.shrink(),
    ),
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
