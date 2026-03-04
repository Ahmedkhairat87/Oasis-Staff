import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_keys.dart';

class BiometricsGuard {
  static final LocalAuthentication _auth = LocalAuthentication();

  static Future<bool> isSupported() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  static Future<bool> authenticate({required String reason}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AuthKeys.kAuthInProgress, true);

    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) return false;

      final ok = await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: false, // allow device PIN as fallback
          stickyAuth: false,
          useErrorDialogs: true,
        ),
      );
      return ok;
    } on PlatformException {
      return false;
    } catch (_) {
      return false;
    } finally {
      await prefs.setBool(AuthKeys.kAuthInProgress, false);
    }
  }
}