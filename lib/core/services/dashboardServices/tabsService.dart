import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../model/dashboardData/tabs/profileTab/ProfileResponse.dart';
import '../../api-control/apiManager.dart';
import '../../reusable_components/prefsHelper.dart';
import '../../../ui/logIn.dart';

class ProfileService {
  static Future<ProfileResponse> getProfileData() async {
    final token = PrefsHelper.getString(Login.kToken) ?? "";
    if (token.isEmpty) throw Exception("Missing token");

    final res = await http.post(
      Uri.parse(APIManager.getProfileData),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode({
        "token": token, // ✅ RAW BODY
      }),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception("getProfileData failed: ${res.statusCode} ${res.body}");
    }

    // ✅ بعض السيرفرات بتبعت response فاضية/نص.. فده يحميك
    final body = res.body.trim();
    if (body.isEmpty) {
      throw Exception("Empty response from profile API");
    }

    return ProfileResponse.fromJson(jsonDecode(body));
  }
}