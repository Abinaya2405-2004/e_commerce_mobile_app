import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/services/fake_store_service.dart';
import 'core/services/local_database.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/catalog_repository.dart';
import 'data/repositories/shop_repository.dart';
import 'presentation/blocs/auth/auth_cubit.dart';
import 'presentation/blocs/catalog/catalog_cubit.dart';
import 'presentation/blocs/shop/shop_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final db = await LocalDatabase.instance.database;
  final auth = AuthRepository(prefs, db);
  final catalog = CatalogRepository(FakeStoreService());
  final shop = ShopRepository(db);
  await shop.loadSession(auth.userId);

  runApp(
    ECommerceApp(
      authRepository: auth,
      catalogRepository: catalog,
      shopRepository: shop,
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
  Widget build(BuildContext context) {
    final shopCubit = ShopCubit(shopRepository);
    final auth = AuthCubit(authRepository, shopRepository, shopCubit)
      ..restoreSession();
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: catalogRepository),
        RepositoryProvider.value(value: shopRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: auth),
          BlocProvider(create: (_) => CatalogCubit(catalogRepository)..load()),
          BlocProvider.value(value: shopCubit),
        ],
        child: AppRouter(authCubit: auth).app,
      ),
    );
  }
}
