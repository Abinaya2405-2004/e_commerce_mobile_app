import 'package:hive/hive.dart';

class HiveAuthLocalDataSource {
  HiveAuthLocalDataSource({required this.users, required this.sessions});

  final Box<Map> users;
  final Box<Map> sessions;

  int? get userId => _session?['userId'] as int?;
  String get name => _session?['name'] as String? ?? '';
  String get email => _session?['email'] as String? ?? '';
  Map? get _session => sessions.get('current');

  MapEntry<int, Map<String, dynamic>>? findUser(String email) {
    for (final entry in users.toMap().entries) {
      final record = Map<String, dynamic>.from(entry.value);
      if (record['email'] == email) {
        return MapEntry(entry.key as int, record);
      }
    }
    return null;
  }

  Future<int> addUser({
    required String name,
    required String email,
    required String passwordHash,
  }) async {
    final id = await users.add({
      'name': name,
      'email': email,
      'passwordHash': passwordHash,
    });
    return id;
  }

  Future<void> saveSession({
    required int userId,
    required String name,
    required String email,
  }) async {
    await sessions.put('current', {
      'userId': userId,
      'name': name,
      'email': email,
    });
  }

  Future<void> clearSession() => sessions.delete('current');
}
