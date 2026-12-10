import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/shop_repository.dart';
import '../shop/shop_cubit.dart';

class AuthState {
  const AuthState({
    required this.isAuthenticated,
    this.name = '',
    this.email = '',
    this.error,
  });
  final bool isAuthenticated;
  final String name;
  final String email;
  final String? error;
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this.repository, this.shopRepository, this.shopCubit)
    : super(const AuthState(isAuthenticated: false));

  final AuthRepository repository;
  final ShopRepository shopRepository;
  final ShopCubit shopCubit;

  Future<void> restoreSession() async {
    final loggedIn = await repository.restoreSession();
    emit(
      AuthState(
        isAuthenticated: loggedIn,
        name: repository.name,
        email: repository.email,
      ),
    );
    await shopRepository.loadSession(repository.userId);
    shopCubit.refresh();
  }

  Future<bool> login(String email, String password) async {
    final error = await repository.login(email: email, password: password);
    if (error != null) {
      emit(AuthState(isAuthenticated: false, error: error));
      return false;
    }
    emit(
      AuthState(
        isAuthenticated: true,
        name: repository.name,
        email: repository.email,
      ),
    );
    await shopRepository.loadSession(repository.userId);
    shopCubit.refresh();
    return true;
  }

  Future<bool> register(String name, String email, String password) async {
    final error = await repository.register(
      name: name,
      email: email,
      password: password,
    );
    if (error != null) {
      emit(AuthState(isAuthenticated: false, error: error));
      return false;
    }
    emit(
      AuthState(
        isAuthenticated: true,
        name: repository.name,
        email: repository.email,
      ),
    );
    await shopRepository.loadSession(repository.userId);
    shopCubit.refresh();
    return true;
  }

  Future<void> logout() async {
    await repository.logout();
    await shopRepository.loadSession(null);
    shopCubit.refresh();
    emit(const AuthState(isAuthenticated: false));
  }
}
