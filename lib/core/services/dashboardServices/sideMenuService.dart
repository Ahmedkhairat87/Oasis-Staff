import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../model/drawerResponse/changeMenuResponse.dart';
import '../../../ui/logIn.dart';
import '../../api-control/apiManager.dart';
import '../../reusable_components/prefsHelper.dart';

Future<ChangeMenuResponse> changeMenu({required num categoryId}) async {
  final token = PrefsHelper.getString(Login.kToken) ?? "";
  if (token.isEmpty) throw Exception("Missing token");

  final res = await http.post(
    Uri.parse(APIManager.changeSubMenu),
    headers: const {
      "Content-Type": "application/json",
      "Accept": "application/json",
    },
    body: jsonEncode({
      "token": token,
      "CategoryId": categoryId,
    }),
  );

  // ✅ IMPORTANT: print response to know what backend returns
  debugPrint("ChangeMenu URL: ${APIManager.changeSubMenu}");
  debugPrint("ChangeMenu status: ${res.statusCode}");
  debugPrint("ChangeMenu raw body (first 300): "
      "${res.body.length > 300 ? res.body.substring(0, 300) : res.body}");

  if (res.statusCode < 200 || res.statusCode >= 300) {
    throw Exception("ChangeMenu failed: ${res.statusCode} ${res.body}");
  }

  // ✅ Clean body (remove spaces + possible BOM)
  final body = res.body.trim().replaceAll("\uFEFF", "");

  if (body.isEmpty) {
    throw Exception("ChangeMenu returned empty body");
  }

  // ✅ If HTML/text came back, don't try jsonDecode
  if (body.startsWith("<") || body.startsWith("Error") || body.startsWith("Unauthorized")) {
    throw Exception("ChangeMenu returned non-JSON response:\n$body");
  }

  try {
    final decoded = jsonDecode(body);
    return ChangeMenuResponse.fromJson(decoded);
  } catch (e) {
    throw Exception("JSON parse error: $e\nBody:\n$body");
  }
}