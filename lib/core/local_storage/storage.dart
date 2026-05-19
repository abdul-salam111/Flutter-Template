import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LocalStorage {
  static final LocalStorage _instance = LocalStorage._internal();
  factory LocalStorage() => _instance;
  LocalStorage._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<bool> setValues(String key, String value) async {
    await _storage.write(key: key, value: value);
    return true;
  }

  Future<String?> readValues(String key) => _storage.read(key: key);

  Future<bool> clearValues(String key) async {
    await _storage.delete(key: key);
    return true;
  }

  Future<void> clearAll() => _storage.deleteAll();
}

final LocalStorage storage = LocalStorage();

class StorageKeys {
  static const String loggedIn     = 'loggedIn';
  static const String token        = 'token';
  static const String refreshToken = 'refreshToken';
  static const String userId       = 'userId';
  static const String userDetails  = 'userDetails';
  static const String isDarkMode   = 'isDarkMode';
}

extension LocalStorageGetters on LocalStorage {
  Future<String?> get userId   => readValues(StorageKeys.userId);
  Future<String?> get userToken => readValues(StorageKeys.token);
}
