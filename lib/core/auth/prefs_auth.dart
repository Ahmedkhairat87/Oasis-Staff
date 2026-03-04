import 'package:shared_preferences/shared_preferences.dart';
import 'auth_keys.dart';

class PrefsAuth {
  static Future<void> saveSession({
    required String token,
    required String empName,
    String? lastUser,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AuthKeys.kToken, token);
    await prefs.setString(AuthKeys.kEmpName, empName);
    if (lastUser != null && lastUser.isNotEmpty) {
      await prefs.setString(AuthKeys.kLastUser, lastUser);
    }
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AuthKeys.kToken);
    await prefs.remove(AuthKeys.kEmpName);
    await prefs.remove(AuthKeys.kLastUser);
    await prefs.setBool(AuthKeys.kBioEnabled, false);
    await prefs.setInt(AuthKeys.kBioFailCount, 0);
  }

  static Future<String> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AuthKeys.kToken) ?? '';
  }

  static Future<bool> isBioEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AuthKeys.kBioEnabled) ?? false;
  }
}