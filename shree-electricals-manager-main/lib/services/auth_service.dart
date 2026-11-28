import 'package:hive_flutter/hive_flutter.dart';

class AuthService {
  static const String _authBoxName = 'user_auth';
  static const String _isLoggedInKey = 'isLoggedIn';
  static const String defaultAdminUsername = 'admin';
  static const String defaultAdminPassword = 'admin123';

  /// Saves a new account locally in Hive.
  static Future<bool> signup(String username, String password) async {
    final cleanUsername = username.trim().toLowerCase();
    final cleanPassword = password.trim();

    if (cleanUsername.isEmpty || cleanPassword.isEmpty) return false;

    final box = Hive.box(_authBoxName);

    // Prevent duplicate usernames or colliding with master admin
    if (cleanUsername == defaultAdminUsername ||
        box.containsKey('user_$cleanUsername')) {
      return false;
    }

    await box.put('user_$cleanUsername', cleanPassword);
    return true;
  }

  /// Validates master admin credentials OR signed-up user accounts.
  static Future<bool> login(String username, String password) async {
    final cleanUsername = username.trim().toLowerCase();
    final cleanPassword = password.trim();

    final box = Hive.box(_authBoxName);

    // 1. Check Master Admin Credentials
    if (cleanUsername == defaultAdminUsername &&
        cleanPassword == defaultAdminPassword) {
      await box.put(_isLoggedInKey, true);
      await box.put('currentUser', cleanUsername);
      return true;
    }

    // 2. Check Signed-up accounts in Hive
    final storedPassword = box.get('user_$cleanUsername');
    if (storedPassword != null && storedPassword == cleanPassword) {
      await box.put(_isLoggedInKey, true);
      await box.put('currentUser', cleanUsername);
      return true;
    }

    return false;
  }

  /// Logs out by wiping the active login state.
  static Future<void> logout() async {
    final box = Hive.box(_authBoxName);
    await box.put(_isLoggedInKey, false);
    await box.delete('currentUser');
  }

  /// Synchronous check when `user_auth` box is already open for instant startup.
  static bool isLoggedInSync() {
    final box = Hive.box(_authBoxName);
    return box.get(_isLoggedInKey, defaultValue: false) == true;
  }

  /// Returns the currently signed-in username, if any.
  static String? get currentUser {
    final box = Hive.box(_authBoxName);
    return box.get('currentUser') as String?;
  }

  /// Checks if a session is currently valid on app startup.
  static Future<bool> isLoggedIn() async {
    return isLoggedInSync();
  }
}
