import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CredentialsService {
  static const String _userIdKey = 'user_id';
  static const String _passwordKey = 'password';
  static const String _databaseKey = 'database';

  final _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }

  Future<String?> getPassword() async {
    // Retrieve encrypted password from secure storage
    return await _secureStorage.read(key: _passwordKey);
  }

  Future<String?> getDatabase() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_databaseKey);
  }

  Future<void> setCredentials({
    required String userId,
    required String password,
    required String database,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, userId);
    // Store password securely in encrypted storage
    await _secureStorage.write(key: _passwordKey, value: password);
    await prefs.setString(_databaseKey, database);
  }

  Future<void> clearCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    await _secureStorage.delete(key: _passwordKey);
    await prefs.remove(_databaseKey);
  }

  Future<bool> hasCredentials() async {
    final userId = await getUserId();
    final password = await getPassword();
    final database = await getDatabase();
    return userId != null && password != null && database != null;
  }
}
