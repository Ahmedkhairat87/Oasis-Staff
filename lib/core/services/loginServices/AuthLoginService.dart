import '../../../model/sourcesResponse/LoginResponse.dart';
import '../../api-control/apiManager.dart';
import '../../api-control/apiServiceProvider.dart';
       // adjust import path to your project

class AuthLoginService {
  static final APIServices _api = APIServices();

  static Future<LoginResponse> login({
    required String username,
    required String password,
    required String deviceId,
    required String deviceType,
    required String fcmToken,
  }) async {
    final json = await _api.apiRequest(
      APIManager.loginAPI,
      {
        "user": username,
        "pass": password,
        "deviceID": deviceId,
        "deviceType": deviceType,
        "FCM": fcmToken,
      },
    );

    // json is dynamic (Map) from APIServices
    return LoginResponse.fromJson(json);
  }

  static Future<LoginResponse> loginWithGoogle({
    required String idToken,
    required String deviceId,
    required String deviceType,
    required String fcmToken,
  }) async {
    final json = await _api.apiRequest(
      APIManager.googleLoginAPI,
      {
        // ✅ common payload key is "idToken" (adjust if backend expects "token" or "googleToken")
        "idToken": idToken,
        "deviceId": deviceId,
        "deviceType": deviceType,
        "fcmToken": fcmToken,
      },
    );

    return LoginResponse.fromJson(json);
  }
}