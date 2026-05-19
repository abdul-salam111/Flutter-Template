

import '../local_storage/local_storage_exports.dart';
import '../shared/shared_exports.dart';

class SessionController {
  static final SessionController _session = SessionController._internal();
  SessionController._internal();

  static SessionController get instance => _session;
  factory SessionController() => _session;

  final _storage = LocalStorage();

  UserSession currentSession = UserSession.empty;
  bool get isLoggedIn => currentSession.isValid;

  Future<void> saveSession(UserSession session) async {
    currentSession = session;
    await _storage.setValues(StorageKeys.token, session.accessToken);
    if (session.refreshToken != null) {
      await _storage.setValues(StorageKeys.refreshToken, session.refreshToken!);
    }
    await _storage.setValues(StorageKeys.loggedIn, 'true');
  }

  Future<void> loadSession() async {
    final token = await _storage.readValues(StorageKeys.token);
    final refreshToken = await _storage.readValues(StorageKeys.refreshToken);
    final isLoggedIn = await _storage.readValues(StorageKeys.loggedIn);

    if (token != null && isLoggedIn == 'true') {
      currentSession = UserSession(
        accessToken: token,
        refreshToken: refreshToken,
      );
    } else {
      currentSession = UserSession.empty;
    }
  }

  Future<void> clearSession() async {
    currentSession = UserSession.empty;
    await _storage.clearValues(StorageKeys.token);
    await _storage.clearValues(StorageKeys.refreshToken);
    await _storage.clearValues(StorageKeys.loggedIn);
    await _storage.clearValues(StorageKeys.userDetails);
  }
}
