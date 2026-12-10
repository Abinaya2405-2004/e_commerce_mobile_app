import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app.dart';
import 'core/network/api_client.dart';
import 'core/network/api_service.dart';
import 'core/services/local_database.dart';
import 'features/data/datasources/hive_auth_local_data_source.dart';
import 'features/data/datasources/hive_catalog_local_data_source.dart';
import 'features/data/datasources/hive_shop_local_data_source.dart';
import 'features/data/repositories/auth_repository.dart';
import 'features/data/repositories/catalog_repository.dart';
import 'features/data/repositories/shop_repository.dart';
import 'features/presentation/blocs/auth/auth_bloc.dart';
import 'features/presentation/blocs/auth/auth_event.dart';
import 'features/presentation/blocs/auth/auth_state.dart';
import 'features/presentation/blocs/products/products_bloc.dart';
import 'features/presentation/blocs/products/products_event.dart';
import 'features/presentation/blocs/shop/shop_bloc.dart';
import 'features/presentation/blocs/shop/shop_event.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = LocalDatabase.instance;
  try {
    await database.initialize();
  } catch (error, stackTrace) {
    debugPrint('Database initialization failed: $error');
    debugPrintStack(stackTrace: stackTrace);
    runApp(DatabaseInitializationFailure(error: error.toString()));
    return;
  }

  final api = ApiService(ApiClient());
  final authRepository = AuthRepository(
    HiveAuthLocalDataSource(users: database.users, sessions: database.session),
    api,
  );
  final catalogRepository = CatalogRepository(
    api,
    HiveCatalogLocalDataSource(
      catalogBox: database.catalog,
      cacheTimes: database.cacheTimes,
    ),
  );
  final shopRepository = ShopRepository(
    HiveShopLocalDataSource(
      cartBox: database.cart,
      wishlistBox: database.wishlist,
      addressBox: database.addresses,
      orderBox: database.orders,
    ),
  );

  runApp(
    ECommerceApp(
      authRepository: authRepository,
      catalogRepository: catalogRepository,
      shopRepository: shopRepository,
    ),
  );
}

class DatabaseInitializationFailure extends StatelessWidget {
  const DatabaseInitializationFailure({super.key, required this.error});

  final String error;

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'The app could not initialize its local database. '
              'User data was not intentionally deleted; unreadable cache data '
              'may have been reset. Please contact support with this error:\n\n'
              '$error',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    ),
  );
}

class ECommerceApp extends StatelessWidget {
  const ECommerceApp({
    super.key,
    required this.authRepository,
    required this.catalogRepository,
    required this.shopRepository,
  });

  final AuthRepository authRepository;
  final CatalogRepository catalogRepository;
  final ShopRepository shopRepository;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: authRepository),
      RepositoryProvider.value(value: catalogRepository),
      RepositoryProvider.value(value: shopRepository),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              AuthBloc(context.read<AuthRepository>())
                ..add(const AuthSessionRequested()),
        ),
        BlocProvider(
          create: (context) =>
              ProductsBloc(context.read<CatalogRepository>())
                ..add(const ProductsFetched()),
        ),
        BlocProvider(
          create: (context) => ShopBloc(context.read<ShopRepository>()),
        ),
      ],
      child: Builder(
        builder: (context) {
          final authBloc = context.read<AuthBloc>();
          final shopBloc = context.read<ShopBloc>();
          return BlocListener<AuthBloc, AuthState>(
            listenWhen: (previous, current) =>
                previous.userId != current.userId,
            listener: (context, state) {
              shopBloc.add(ShopSessionChanged(state.userId));
            },
            child: AppRouter(authBloc: authBloc).app,
          );
        },
      ),
    ),
  );
}
