abstract class AuthEvent {
  const AuthEvent();
}

class AuthSessionRequested extends AuthEvent {
  const AuthSessionRequested();
}

class LoginSubmitted extends AuthEvent {
  const LoginSubmitted({required this.email, required this.password});

  final String email;
  final String password;
}

class RegisterSubmitted extends AuthEvent {
  const RegisterSubmitted({
    required this.name,
    required this.email,
    required this.password,
  });

  final String name;
  final String email;
  final String password;
}

class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}
