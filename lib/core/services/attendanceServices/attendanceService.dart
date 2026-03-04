import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../model/HRAttendence/DaliyAtt/AttMonths.dart';
import '../../../model/HRAttendence/DaliyAtt/DailyAttendanceResponse.dart';

import '../../api-control/apiManager.dart';
import '../../reusable_components/prefsHelper.dart';
import '../../../ui/logIn.dart';

class AttendanceService {

  /// cache for HRATT
  static final Map<num, DailyAttendanceResponse> _attendanceCache = {};

  /// cache for HRATTMonths
  static AttMonths? _monthsCache;

  /// ===============================
  /// HRATTMonths
  /// ===============================
  static Future<AttMonths> getAttendanceMonths() async {

    if (_monthsCache != null) return _monthsCache!;

    final token = PrefsHelper.getString(Login.kToken) ?? "";
    if (token.isEmpty) throw Exception("Missing token");

    print("AttendanceService token: $token");

    final res = await http.post(
      Uri.parse(APIManager.getAllMonthsAttend),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode({
        "token": token,
      }),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception("HRATTMonths failed: ${res.statusCode} ${res.body}");
    }

    final decoded = jsonDecode(res.body);

    final data = AttMonths.fromJson(decoded);

    _monthsCache = data;

    return data;
  }

  /// ===============================
  /// HRATT
  /// ===============================
  static Future<DailyAttendanceResponse> getMonthAttendance({
    required num monthSer,
  }) async {

    if (_attendanceCache.containsKey(monthSer)) {
      return _attendanceCache[monthSer]!;
    }

    final token = PrefsHelper.getString(Login.kToken) ?? "";
    if (token.isEmpty) throw Exception("Missing token");

    print("AttendanceService token: $token");

    final res = await http.post(
      Uri.parse(APIManager.getCurrentMonthAttend),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode({
        "token": token,
        "monthSer": monthSer,
      }),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception("HRATT failed: ${res.statusCode} ${res.body}");
    }

    final decoded = jsonDecode(res.body);

    final data = DailyAttendanceResponse.fromJson(decoded);

    _attendanceCache[monthSer] = data;

    return data;
  }

  /// ===============================
  /// CLEAR CACHE
  /// ===============================
  static void clearCache() {
    _attendanceCache.clear();
    _monthsCache = null;
  }
}