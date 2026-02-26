import 'package:flutter/material.dart';
import 'package:oasisstaff/core/reusable_components/prefsHelper.dart';
import 'package:oasisstaff/ui/home.dart';
import 'package:oasisstaff/ui/logIn.dart';


class StartupScreen extends StatelessWidget {
  const StartupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isLoggedIn =
        PrefsHelper.getToken() != null && PrefsHelper.getToken()!.isNotEmpty;

    // OR if you prefer a bool
    // final bool isLoggedIn = PrefsHelper.isLoggedIn();

    return isLoggedIn ? const HomeScreen() : const Login();
  }
}