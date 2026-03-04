import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../ui/logIn.dart';
import 'auth_keys.dart';
import 'root_nav_key.dart';

class AppLockWatcher extends StatefulWidget {
  final Widget child;
  const AppLockWatcher({super.key, required this.child});

  @override
  State<AppLockWatcher> createState() => _AppLockWatcherState();
}

class _AppLockWatcherState extends State<AppLockWatcher> with WidgetsBindingObserver {
  DateTime? _pausedAt;
  static const Duration _lockAfter = Duration(seconds: 2);
  bool _navigating = false;

  bool _isOnLogin() => currentRouteName == Login.routeName;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _lockIfNeeded(ignoreElapsed: true);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
      return;
    }

    if (state == AppLifecycleState.inactive) return;
    if (state != AppLifecycleState.resumed) return;

    await _lockIfNeeded(ignoreElapsed: false);
  }

  Future<void> _lockIfNeeded({bool ignoreElapsed = false}) async {
    if (_isOnLogin()) return;
    if (_navigating) return;

    final prefs = await SharedPreferences.getInstance();

    final authInProgress = prefs.getBool(AuthKeys.kAuthInProgress) ?? false;
    if (authInProgress) return;

    final suppressUntilMs = prefs.getInt(AuthKeys.kSuppressLockUntil) ?? 0;
    if (DateTime.now().millisecondsSinceEpoch < suppressUntilMs) return;

    final token = prefs.getString(AuthKeys.kToken) ?? "";
    final bioEnabled = prefs.getBool(AuthKeys.kBioEnabled) ?? false;

    if (token.isEmpty || !bioEnabled) return;

    if (!ignoreElapsed) {
      final pausedAt = _pausedAt;
      if (pausedAt == null) return;
      final elapsed = DateTime.now().difference(pausedAt);
      if (elapsed < _lockAfter) return;
    }

    _navigating = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      rootNavKey.currentState?.pushNamedAndRemoveUntil(
        Login.routeName,
            (_) => false,
      );

      Future.delayed(const Duration(milliseconds: 700), () {
        _navigating = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}