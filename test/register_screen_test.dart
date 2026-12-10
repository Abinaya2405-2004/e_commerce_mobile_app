import 'dart:io';

import 'package:e_commerce/core/network/api_client.dart';
import 'package:e_commerce/core/network/api_service.dart';
import 'package:e_commerce/core/theme/app_theme.dart';
import 'package:e_commerce/features/data/datasources/hive_auth_local_data_source.dart';
import 'package:e_commerce/features/data/repositories/auth_repository.dart';
import 'package:e_commerce/features/presentation/blocs/auth/auth_bloc.dart';
import 'package:e_commerce/features/presentation/screens/auth/login_screen.dart';
import 'package:e_commerce/features/presentation/screens/auth/register_screen.dart';
import 'package:e_commerce/features/presentation/widgets/olive_gradient_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';

late Directory _hiveDirectory;
late Box<Map> _users;
late Box<Map> _sessions;

void main() {
  setUpAll(() async {
    _hiveDirectory = await Directory.systemTemp.createTemp('oliva-auth-test-');
    Hive.init(_hiveDirectory.path);
    _users = await Hive.openBox<Map>('users');
    _sessions = await Hive.openBox<Map>('sessions');
  });

  setUp(() async {
    await _users.clear();
    await _sessions.clear();
  });

  tearDownAll(() async {
    await Hive.close();
    await _hiveDirectory.delete(recursive: true);
  });

  testWidgets('auth screens adapt to narrow and wide layouts', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    final authBloc = AuthBloc(_authRepository());
    addTearDown(authBloc.close);

    for (final size in [const Size(320, 640), const Size(900, 720)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: BlocProvider.value(
            value: authBloc,
            child: const RegisterScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNWidgets(4));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: BlocProvider.value(value: authBloc, child: const LoginScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('Forgot Password?'), findsOneWidget);
      expect(find.text("Don't have an account?"), findsOneWidget);
      expect(find.text('Create Account'), findsOneWidget);
      expect(find.textContaining('mor_2314@demo.local'), findsNothing);
      expect(tester.takeException(), isNull);
      if (size.width == 320) {
        await tester.ensureVisible(find.text('Forgot Password?'));
        await tester.tap(find.text('Forgot Password?'));
        await tester.pumpAndSettle();
        expect(
          find.text('Password reset is not available yet.'),
          findsOneWidget,
        );
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('successful registration returns to sign in', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authBloc = AuthBloc(_SuccessfulAuthRepository(_localDataSource()));
    final router = GoRouter(
      initialLocation: '/register',
      routes: [
        GoRoute(
          path: '/login',
          builder: (_, _) => const Scaffold(body: Text('Sign in screen')),
        ),
        GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      ],
    );
    addTearDown(() async {
      router.dispose();
      await authBloc.close();
    });

    await tester.pumpWidget(
      BlocProvider.value(
        value: authBloc,
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Test User');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'test@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'StrongPwd1!');
    await tester.enterText(find.byType(TextFormField).at(3), 'StrongPwd1!');
    await tester.ensureVisible(find.byType(OliveGradientButton));
    await tester.tap(find.byType(OliveGradientButton));
    await tester.pumpAndSettle();

    expect(find.text('Sign in screen'), findsOneWidget);
    expect(authBloc.state.isAuthenticated, isFalse);
  });
}

AuthRepository _authRepository() =>
    AuthRepository(_localDataSource(), ApiService(ApiClient()));

HiveAuthLocalDataSource _localDataSource() =>
    HiveAuthLocalDataSource(users: _users, sessions: _sessions);

class _SuccessfulAuthRepository extends AuthRepository {
  _SuccessfulAuthRepository(HiveAuthLocalDataSource localDataSource)
    : super(localDataSource, ApiService(ApiClient()));

  @override
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async => null;
}
