abstract class AuthState {
  const AuthState({
    this.isAuthenticated = false,
    this.userId,
    this.name = '',
    this.email = '',
    this.error,
  });

  final bool isAuthenticated;
  final int? userId;
  final String name;
  final String email;
  final String? error;
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading({
    super.isAuthenticated,
    super.userId,
    super.name,
    super.email,
  });
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({
    required super.userId,
    required super.name,
    required super.email,
  }) : super(isAuthenticated: true);
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthRegistrationSuccess extends AuthState {
  const AuthRegistrationSuccess();
}

enum AuthFailureSource { session, login, registration, logout }

class AuthFailure extends AuthState {
  const AuthFailure(String error, {required this.source}) : super(error: error);

  final AuthFailureSource source;
}
