import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:oasisstaff/core/api-control/apiManager.dart';

import '../../../model/dashboardData/dashboardResponse.dart';
import '../../reusable_components/prefsHelper.dart';
import '../../../ui/login.dart';
import '../../../model/sourcesResponse/TableCateg.dart';

class DashboardService {
  // ✅ 1) Dashboard API (checkStatus) - RAW BODY
  static Future<DashboardResponse> accountStatus() async {
    final token = PrefsHelper.getString(Login.kToken) ?? "";
    debugPrint("checkStatus token => $token");
    if (token.isEmpty) throw Exception("Missing token");

    final res = await http.post(
      Uri.parse(APIManager.accountStatus),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode({
        // ✅ token in raw body
        "token": token,
      }),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception("checkStatus failed: ${res.statusCode} ${res.body}");
    }

    final parsed = DashboardResponse.fromJson(jsonDecode(res.body));

    // ✅ Save TableCateg to prefs for drawer
    final List<TableCateg> tableCateg = parsed.tableCateg ?? [];
    await PrefsHelper.setString(
      "tableCateg",
      jsonEncode(tableCateg.map((e) => e.toJson()).toList()),
    );

    return parsed;
  }


}