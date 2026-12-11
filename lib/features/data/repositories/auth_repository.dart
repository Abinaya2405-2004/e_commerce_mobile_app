import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_service.dart';
import '../datasources/hive_auth_local_data_source.dart';

class AuthRepository {
  AuthRepository(this.localDataSource, this.api);

  final HiveAuthLocalDataSource localDataSource;
  final ApiService api;

  int? get userId => localDataSource.userId;
  String get name => localDataSource.name;
  String get email => localDataSource.email;

  Future<bool> restoreSession() async => userId != null;

  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (localDataSource.findUser(normalizedEmail) != null) {
      return 'An account already exists for this email';
    }
    await localDataSource.addUser(
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: _hash(password),
    );
    return null;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final localUser = localDataSource.findUser(normalizedEmail);
    if (localUser != null) {
      if (localUser.value['passwordHash'] != _hash(password)) {
        return 'Incorrect password';
      }
      await localDataSource.saveSession(
        userId: localUser.key,
        name: localUser.value['name'] as String,
        email: normalizedEmail,
      );
      return null;
    }

    final username = normalizedEmail.contains('@')
        ? normalizedEmail.split('@').first
        : normalizedEmail;
    try {
      await api.login(username: username, password: password);
    } on ApiException {
      return 'No account found. Register first or use valid credentials.';
    }

    final id = await localDataSource.addUser(
      name: 'FakeStore Demo User',
      email: normalizedEmail,
      passwordHash: _hash(password),
    );
    await localDataSource.saveSession(
      userId: id,
      name: 'FakeStore Demo User',
      email: normalizedEmail,
    );
    return null;
  }

  Future<void> logout() => localDataSource.clearSession();

  Future<void> sendPasswordResetEmail({required String email}) async {
    if (email.trim().isEmpty) {
      throw const ApiException('Enter your email address.');
    }
    throw const ApiException(
      'Password reset is not configured for the current sign-in service, '
      'so no reset email was sent.',
    );
  }

  String _hash(String password) =>
      sha256.convert(utf8.encode(password)).toString();
}
