import 'package:flutter/material.dart';
import 'package:oasisstaff/core/reusable_components/prefsHelper.dart';

class ThemeModeProvider extends ChangeNotifier {
  ThemeMode currentTheme = ThemeMode.light;

  /// Call after PrefsHelper.init() in main()
  void initTheme() {
    final bool startupDarkMode = PrefsHelper.getThemeMode(); // bool
    currentTheme = startupDarkMode ? ThemeMode.dark : ThemeMode.light;
    notifyListeners(); // ✅ important
  }

  Future<void> changeTheme(ThemeMode newThemeMode) async {
    currentTheme = newThemeMode;

    final bool isDark = (currentTheme == ThemeMode.dark);
    await PrefsHelper.setThemeMode(isDark); // ✅ await write

    notifyListeners();
  }
}