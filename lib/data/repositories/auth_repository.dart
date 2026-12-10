import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class AuthRepository {
  AuthRepository(this.prefs, this.db, {Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://fakestoreapi.com',
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 15),
            ),
          );
  final SharedPreferences prefs;
  final Database db;
  final Dio _dio;

  int? get userId => prefs.getInt('session_user_id');
  String get name => prefs.getString('session_name') ?? '';
  String get email => prefs.getString('session_email') ?? '';

  Future<bool> restoreSession() async => prefs.containsKey('session_user_id');

  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalized],
    );
    if (existing.isNotEmpty) return 'An account already exists for this email';
    final id = await db.insert('users', {
      'name': name.trim(),
      'email': normalized,
      'password_hash': _hash(password),
    });
    await _setSession(id, name.trim(), normalized);
    return null;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalized],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      if (rows.first['password_hash'] != _hash(password)) {
        return 'Incorrect password';
      }
      await _setSession(
        rows.first['id'] as int,
        rows.first['name'] as String,
        normalized,
      );
      return null;
    }

    final demoUsername = normalized.contains('@')
        ? normalized.split('@').first
        : normalized;
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {'username': demoUsername, 'password': password},
      );
      if (response.statusCode == 200 && response.data is Map) {
        final id = await db.insert('users', {
          'name': 'FakeStore Demo User',
          'email': normalized,
          'password_hash': _hash(password),
        });
        await _setSession(id, 'FakeStore Demo User', normalized);
        return null;
      }
    } on DioException {
      // The fallback remains clearly local and no password is persisted in preferences.
    }
    return 'No local account found. Register first or use the demo credentials.';
  }

  Future<void> logout() async {
    await prefs.remove('session_user_id');
    await prefs.remove('session_name');
    await prefs.remove('session_email');
  }

  Future<void> _setSession(int id, String name, String email) async {
    await prefs.setInt('session_user_id', id);
    await prefs.setString('session_name', name);
    await prefs.setString('session_email', email);
  }

  String _hash(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }
}
