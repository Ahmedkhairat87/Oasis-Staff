import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../../model/sourcesResponse/TableCateg.dart';

class PrefsHelper {
  static SharedPreferences? _prefs;

  /// MUST be called in main() before runApp()
  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs {
    final p = _prefs;
    if (p == null) {
      throw StateError(
        "PrefsHelper not initialized. Call await PrefsHelper.init() in main().",
      );
    }
    return p;
  }

  // =========================
  // THEME
  // =========================
  static Future<void> setThemeMode(bool isDarkMode) async {
    await prefs.setBool("isDark", isDarkMode);
  }

  static bool getThemeMode() {
    return prefs.getBool("isDark") ?? false;
  }

  // =========================
  // STRING
  // =========================
  static Future<void> setString(String key, String value) async {
    await prefs.setString(key, value);
  }

  static String? getString(String key) {
    return prefs.getString(key);
  }

  // =========================
  // BOOL
  // =========================
  static Future<void> setBool(String key, bool value) async {
    await prefs.setBool(key, value);
  }

  static bool? getBool(String key) {
    return prefs.getBool(key);
  }

  // =========================
  // INT
  // =========================
  static Future<void> setInt(String key, int value) async {
    await prefs.setInt(key, value);
  }

  static int? getInt(String key) {
    return prefs.getInt(key);
  }

  // =========================
  // JSON
  // =========================
  static Future<void> setJson(String key, dynamic value) async {
    await prefs.setString(key, jsonEncode(value));
  }

  static dynamic getJson(String key) {
    final jsonString = prefs.getString(key);
    return jsonString != null ? jsonDecode(jsonString) : null;
  }

  // =========================
  // REMOVE
  // =========================
  static Future<void> remove(String key) async {
    await prefs.remove(key);
  }

  static Future<void> clear() async {
    await prefs.clear();
  }

// =========================
// SideMenu
// =========================


  Future<List<TableCateg>> loadSavedTableCateg() async {
    final raw = PrefsHelper.getString("tableCateg") ?? "[]";
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return list.map((e) => TableCateg.fromJson(e)).toList();
  }
}