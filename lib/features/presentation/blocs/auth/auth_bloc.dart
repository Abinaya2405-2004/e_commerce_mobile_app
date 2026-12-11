import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this.repository) : super(const AuthInitial()) {
    on<AuthSessionRequested>(_restoreSession);
    on<LoginSubmitted>(_login);
    on<RegisterSubmitted>(_register);
    on<LogoutRequested>(_logout);
  }

  final AuthRepository repository;

  Future<void> _restoreSession(
    AuthSessionRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      if (await repository.restoreSession() && repository.userId != null) {
        emit(
          AuthAuthenticated(
            userId: repository.userId!,
            name: repository.name,
            email: repository.email,
          ),
        );
      } else {
        emit(const AuthUnauthenticated());
      }
    } on Exception catch (error) {
      emit(
        AuthFailure(
          'Could not restore your session: $error',
          source: AuthFailureSource.session,
        ),
      );
    }
  }

  Future<void> _login(LoginSubmitted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final error = await repository.login(
        email: event.email,
        password: event.password,
      );
      if (error != null) {
        emit(AuthFailure(error, source: AuthFailureSource.login));
        return;
      }
      final userId = repository.userId;
      if (userId == null) {
        emit(
          const AuthFailure(
            'Your session could not be saved.',
            source: AuthFailureSource.login,
          ),
        );
        return;
      }
      emit(
        AuthAuthenticated(
          userId: userId,
          name: repository.name,
          email: repository.email,
        ),
      );
    } on Exception catch (error) {
      emit(
        AuthFailure(
          'Login failed: $error',
          source: AuthFailureSource.login,
        ),
      );
    }
  }

  Future<void> _register(
    RegisterSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final error = await repository.register(
        name: event.name,
        email: event.email,
        password: event.password,
      );
      if (error != null) {
        emit(AuthFailure(error, source: AuthFailureSource.registration));
        return;
      }
      emit(const AuthRegistrationSuccess());
    } on Exception catch (error) {
      emit(
        AuthFailure(
          'Account could not be created: $error',
          source: AuthFailureSource.registration,
        ),
      );
    }
  }

  Future<void> _logout(LogoutRequested event, Emitter<AuthState> emit) async {
    emit(
      AuthLoading(
        isAuthenticated: state.isAuthenticated,
        userId: state.userId,
        name: state.name,
        email: state.email,
      ),
    );
    try {
      await repository.logout();
      emit(const AuthUnauthenticated());
    } on Exception catch (error) {
      emit(
        AuthFailure(
          'Sign out failed: $error',
          source: AuthFailureSource.logout,
        ),
      );
    }
  }
}
