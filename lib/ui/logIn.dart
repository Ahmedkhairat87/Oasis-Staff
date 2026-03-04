import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:local_auth/local_auth.dart';
import 'package:oasisstaff/core/constants.dart';
import 'package:oasisstaff/core/reusable_components/toastErrorMsg.dart';
import 'package:provider/provider.dart';

import 'package:oasisstaff/core/reusable_components/custom_button.dart';
import 'package:oasisstaff/core/reusable_components/text_box.dart';
import 'package:oasisstaff/core/assets_Manager.dart';
import 'package:oasisstaff/core/strings_manager.dart';

import '../core/providers/thememode_provider.dart';
import '../core/reusable_components/prefsHelper.dart';
import '../core/services/loginServices/AuthLoginService.dart';
import '../model/sourcesResponse/LoginResponse.dart';
import 'dashboard/tabs/Home/Screen/home.dart';

class Login extends StatefulWidget {
  static const String routeName = "login_screen";

  // keys (same idea as your other app)
  static const String kToken = "token";
  static const String kEmpName = "empName";
  static const String kEmpPic = "empPic";
  static const String kJobAr = "jobAr";
  static const String kJobEn = "jobEn";
  static const String kJobFr = "jobFr";
  static const String kBioEnabled = "bio_enabled";
  static const String kBioAsked = "bio_asked";
  static const String kAuthInProgress = "auth_in_progress";
  static const String kSuppressLockUntil = "suppress_lock_until";
  static const String kBioFailCount = "bio_fail_count";
  static const String kLastUser = "last_user";

  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  late TextEditingController usernameController;
  late TextEditingController passwordController;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // ------- biometrics gate state -------
  final LocalAuthentication _auth = LocalAuthentication();
  bool _checkingSession = true;
  bool _hasSession = false;
  bool _bioEnabled = false;
  bool _bioBusy = false;
  bool _authAutoTriggered = false;
  String _lastUserId = '';

  static const int _maxBioFails = 3;

  // ------- login state -------
  bool _isLoggingIn = false;
  String? _errorText;

  // ------- google sign-in -------
  final GoogleSignIn _google = GoogleSignIn(scopes: ['email', 'profile']);

  @override
  void initState() {
    super.initState();
    usernameController = TextEditingController();
    passwordController = TextEditingController();

    // bootstrap session check + auto FaceID
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bootstrapAuthGate();
    });
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // --------------------------
  // ✅ Session/Biometrics gate
  // --------------------------
  Future<void> _bootstrapAuthGate() async {
    // Ensure PrefsHelper.init() is already called in main()
    final token = PrefsHelper.getString(Login.kToken) ?? "";
    final bioEnabled = PrefsHelper.getBool(Login.kBioEnabled) ?? false;
    final lastUser = PrefsHelper.getString(Login.kLastUser) ?? "";

    if (!mounted) return;

    setState(() {
      _checkingSession = false;
      _hasSession = token.isNotEmpty;
      _bioEnabled = bioEnabled;
      _lastUserId = lastUser;
      _errorText = null;
    });

    final fails = PrefsHelper.getInt(Login.kBioFailCount) ?? 0;

    if (_hasSession && _bioEnabled && fails < _maxBioFails && !_authAutoTriggered) {
      _authAutoTriggered = true;
      await _loginWithBiometrics();
    }
  }

  Future<bool> _authenticateForLogin() async {
    // mark auth in progress to prevent lifecycle spam loops
    await PrefsHelper.setBool(Login.kAuthInProgress, true);

    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) return false;

      final ok = await _auth.authenticate(
        localizedReason: 'Confirm to continue',
        options: const AuthenticationOptions(
          biometricOnly: false, // allow pin/pattern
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
      await PrefsHelper.setBool(Login.kAuthInProgress, false);
    }
  }

  Future<void> _loginWithBiometrics() async {
    if (_bioBusy) return;

    setState(() {
      _bioBusy = true;
      _errorText = null;
    });

    final ok = await _authenticateForLogin();
    if (!mounted) return;

    if (ok) {
      // cooldown after unlock/navigation
      await PrefsHelper.setInt(
        Login.kSuppressLockUntil,
        DateTime.now().add(const Duration(seconds: 4)).millisecondsSinceEpoch,
      );
      await PrefsHelper.setInt(Login.kBioFailCount, 0);

      Navigator.pushNamedAndRemoveUntil(context, HomeScreen.routeName, (r) => false);
    } else {
      final fails = (PrefsHelper.getInt(Login.kBioFailCount) ?? 0) + 1;
      await PrefsHelper.setInt(Login.kBioFailCount, fails);

      if (fails >= _maxBioFails) {
        // too many fails -> disable biometrics + clear session
        await PrefsHelper.setInt(Login.kBioFailCount, 0);
        await PrefsHelper.setBool(Login.kBioEnabled, false);
        await _forceLogoutLocalOnly();

        if (!mounted) return;
        setState(() {
          _hasSession = false;
          _bioEnabled = false;
          _authAutoTriggered = false;
          _errorText = 'Too many failed attempts. Please sign in again.';
        });
      } else {
        setState(() {
          _errorText = 'Authentication failed. Try again ($fails/$_maxBioFails).';
        });
      }
    }

    if (mounted) setState(() => _bioBusy = false);
  }

  Future<void> _forceLogoutLocalOnly() async {
    await PrefsHelper.remove(Login.kToken);
    await PrefsHelper.remove(Login.kEmpName);
    await PrefsHelper.remove("sideMenu");
    await PrefsHelper.remove("tableCateg");
    await PrefsHelper.remove(Login.kLastUser);
  }

  Future<void> _maybeAskEnableBiometrics() async {
    final alreadyAsked = PrefsHelper.getBool(Login.kBioAsked) ?? false;
    if (alreadyAsked) return;

    await PrefsHelper.setBool(Login.kBioAsked, true);

    final supported = await _auth.isDeviceSupported();
    if (!supported) {
      await PrefsHelper.setBool(Login.kBioEnabled, false);
      return;
    }

    if (!mounted) return;

    final enable = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("faceIDtitle".tr()),
        content: Text("faceIDMsg".tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("faceIDCancel".tr()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("faceIDOK".tr()),
          ),
        ],
      ),
    );

    if (enable != true) {
      await PrefsHelper.setBool(Login.kBioEnabled, false);
      return;
    }

    final ok = await _auth.authenticate(
      localizedReason: 'Confirm biometric setup',
      options: const AuthenticationOptions(
        biometricOnly: false,
        stickyAuth: true,
        useErrorDialogs: true,
      ),
    );

    await PrefsHelper.setBool(Login.kBioEnabled, ok);
  }

  // --------------------------
  // ✅ Normal login (your old flow)
  // --------------------------
  Future<void> _loginPressed() async {
    if (!formKey.currentState!.validate()) return;
    if (_isLoggingIn) return;

    setState(() {
      _isLoggingIn = true;
      _errorText = null;
    });

    try {
      LoginResponse response = await AuthLoginService.login(
        username: usernameController.text.trim(),
        password: passwordController.text,
        deviceId: "",
        deviceType: "",
        fcmToken: "",
      );

      if (!mounted) return;

      if (response.token != null && (response.token ?? "").isNotEmpty) {
        final userData = response.data?.isNotEmpty == true ? response.data!.first : null;

        final empName = userData?.empName ?? "";
        final empPic  = userData?.emp_pic ?? "";

        final jobAr = userData?.jobAr ?? "";
        final jobEn = userData?.jobEn ?? "";
        final jobFr = userData?.jobFr ?? "";
        final token = response.token ?? "";
        final sideMenu = response.sideMenu ?? [];
        final tableCateg = response.tableCateg ?? [];

        // ✅ Save session
        await PrefsHelper.setString(Login.kToken, token);
        await PrefsHelper.setString(Login.kEmpName, empName);
        await PrefsHelper.setString(Login.kEmpPic, empPic);
        await PrefsHelper.setString(Login.kJobAr, jobAr);
        await PrefsHelper.setString(Login.kJobEn, jobEn);
        await PrefsHelper.setString(Login.kJobFr, jobFr);

        // save last_user for FaceID label
        await PrefsHelper.setString(Login.kLastUser, usernameController.text.trim());

        // ✅ Save menu payloads same as your old code
        await PrefsHelper.setString(
          "sideMenu",
          jsonEncode(sideMenu.map((e) => e.toJson()).toList()),
        );
        await PrefsHelper.setString(
          "tableCateg",
          jsonEncode(tableCateg.map((e) => e.toJson()).toList()),
        );

        // ✅ Ask FaceID once
        await _maybeAskEnableBiometrics();

        if (!mounted) return;

        Navigator.pushReplacementNamed(
          context,
          HomeScreen.routeName,
          arguments: {
            "empName": empName,
            "sideMenu": sideMenu,
            "tableCateg": tableCateg,
            "token": token,
          },
        );
        return;
      }

      ToastMsg.toastErrorMsg(context, StringsManager.loginError.tr());
    } catch (e) {
      debugPrint(e.toString());
      ToastMsg.toastErrorMsg(context, StringsManager.networkError.tr());
    } finally {
      if (mounted) setState(() => _isLoggingIn = false);
    }
  }

  // --------------------------
  // ✅ Google login
  // --------------------------
  Future<void> loginWithGoogle() async {
    if (_isLoggingIn) return;

    setState(() {
      _isLoggingIn = true;
      _errorText = null;
    });

    try {
      final account = await _google.signIn();
      if (account == null) return; // cancelled

      final auth = await account.authentication;
      final idToken = auth.idToken;

      if (idToken == null || idToken.isEmpty) {
        ToastMsg.toastErrorMsg(context, "Google token missing");
        return;
      }

      // 🔥 Backend exchange: idToken -> YOUR app token
      final LoginResponse response = await AuthLoginService.loginWithGoogle(
        idToken: idToken,
        deviceId: "",
        deviceType: "",
        fcmToken: "",
      );

      if (!mounted) return;

      if (response.token != null && (response.token ?? "").isNotEmpty) {
        final userData = response.data?.isNotEmpty == true ? response.data!.first : null;

        final empName = userData?.empName ?? "";
        final empPic  = userData?.emp_pic ?? "";

        final jobAr = userData?.jobAr ?? "";
        final jobEn = userData?.jobEn ?? "";
        final jobFr = userData?.jobFr ?? "";
        final token = response.token ?? "";
        final sideMenu = response.sideMenu ?? [];
        final tableCateg = response.tableCateg ?? [];

        await PrefsHelper.setString(Login.kToken, token);
        await PrefsHelper.setString(Login.kEmpName, empName);
        await PrefsHelper.setString(Login.kEmpPic, empPic);
        await PrefsHelper.setString(Login.kJobAr, jobAr);
        await PrefsHelper.setString(Login.kJobEn, jobEn);
        await PrefsHelper.setString(Login.kJobFr, jobFr);

        // for FaceID label (email)
        await PrefsHelper.setString(Login.kLastUser, account.email);

        await PrefsHelper.setString(
          "sideMenu",
          jsonEncode(sideMenu.map((e) => e.toJson()).toList()),
        );
        await PrefsHelper.setString(
          "tableCateg",
          jsonEncode(tableCateg.map((e) => e.toJson()).toList()),
        );

        await _maybeAskEnableBiometrics();

        if (!mounted) return;

        Navigator.pushReplacementNamed(
          context,
          HomeScreen.routeName,
          arguments: {
            "empName": empName,
            "sideMenu": sideMenu,
            "tableCateg": tableCateg,
            "token": token,
          },
        );
      } else {
        ToastMsg.toastErrorMsg(context, StringsManager.loginError.tr());
      }
    } catch (e) {
      debugPrint("Google login error: $e");
      ToastMsg.toastErrorMsg(context, StringsManager.networkError.tr());
    } finally {
      if (mounted) setState(() => _isLoggingIn = false);
    }
  }

  // --------------------------
  // UI (your original design + FaceID gate)
  // --------------------------
  @override
  Widget build(BuildContext context) {
    ThemeModeProvider themeProvider = Provider.of<ThemeModeProvider>(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    // If session exists + bio enabled -> show FaceID gate screen
    final showBioGate = !_checkingSession && _hasSession && _bioEnabled;

    if (showBioGate) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(20.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Image.asset(AssetsManager.logo, width: 100.w, height: 100.h),
                    const Spacer(),
                  ],
                ),
                SizedBox(height: 20.h),
                Text(
                  StringsManager.welcome.tr(),
                  style: textTheme.headlineLarge?.copyWith(color: colorScheme.onPrimary),
                ),
                SizedBox(height: 10.h),
                Text(
                  _lastUserId.isNotEmpty ? _lastUserId : '',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                SizedBox(height: 30.h),

                Container(
                  padding: EdgeInsets.symmetric(vertical: 24.h),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    color: colorScheme.onSurface.withOpacity(0.06),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.face, size: 72.sp, color: colorScheme.primary.withOpacity(0.8)),
                      SizedBox(height: 12.h),
                      Text(
                        "Face ID",
                        style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      SizedBox(height: 18.h),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _bioBusy ? null : _loginWithBiometrics,
                          child: _bioBusy
                              ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                              : const Text("Use Face ID"),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      TextButton(
                        onPressed: () async {
                          await _forceLogoutLocalOnly();
                          if (!mounted) return;
                          setState(() {
                            _hasSession = false;
                            _bioEnabled = false;
                            _authAutoTriggered = false;
                          });
                        },
                        child: const Text("Sign in again"),
                      ),
                    ],
                  ),
                ),

                if (_errorText != null) ...[
                  SizedBox(height: 12.h),
                  Text(
                    _errorText!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.redAccent, fontSize: 13.sp, fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    // ✅ Your old login UI unchanged (only wired buttons)
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            padding: EdgeInsets.all(20.r),
            width: double.infinity,
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Image.asset(AssetsManager.logo, width: 100.w, height: 100.h),
                          const Spacer(),
                        ],
                      ),
                      SizedBox(height: 20.h),
                      Text(
                        StringsManager.welcome.tr(),
                        style: textTheme.headlineLarge?.copyWith(
                          color: colorScheme.onPrimary,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            StringsManager.to.tr(),
                            style: textTheme.headlineLarge?.copyWith(
                              color: colorScheme.onPrimary,
                            ),
                          ),
                          Text(
                            StringsManager.staffApp.tr(),
                            style: textTheme.headlineLarge?.copyWith(
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20.h),
                      Text(
                        StringsManager.loginContinue.tr(),
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 20.h),

                      CustomTextBox(
                        hint: StringsManager.userName.tr(),
                        icon: const Icon(Icons.account_box),
                        controller: usernameController,
                        keyboardType: TextInputType.emailAddress,
                        isObscured: false,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return StringsManager.enterUname.tr();
                          }
                          if (!RegExp(emailRegex).hasMatch(value)) {
                            return StringsManager.mailNotValid.tr();
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 20.h),
                      CustomTextBox(
                        hint: StringsManager.Password.tr(),
                        icon: const Icon(Icons.password),
                        controller: passwordController,
                        keyboardType: TextInputType.visiblePassword,
                        isObscured: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return StringsManager.enterPassword.tr();
                          }
                          return null;
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: 20.h),

                  CustomButton(
                    txt: _isLoggingIn ? "..." : StringsManager.Login.tr(),
                    onPressed: _isLoggingIn
                        ? null
                        : () async {
                      await _loginPressed();
                    },
                  ),

                  SizedBox(height: 10.h),

                  if (_errorText != null) ...[
                    SizedBox(height: 10.h),
                    Text(
                      _errorText!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.redAccent, fontSize: 13.sp, fontWeight: FontWeight.w600),
                    ),
                  ],

                  SizedBox(height: 50.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Container(
                          margin: EdgeInsets.symmetric(horizontal: 10.w),
                          height: 1.h,
                          color: colorScheme.onSurface.withOpacity(0.5),
                        ),
                      ),
                      Text(
                        StringsManager.conWizGog.tr(),
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                      Expanded(
                        child: Container(
                          margin: EdgeInsets.symmetric(horizontal: 10.w),
                          height: 1.h,
                          color: colorScheme.onSurface.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20.h),

                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    onPressed: _isLoggingIn
                        ? null
                        : () async {
                      await loginWithGoogle();
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          AssetsManager.google,
                          width: 25,
                          height: 25,
                        ),
                        const SizedBox(width: 20),
                        Text(StringsManager.googleLogin.tr()),
                      ],
                    ),
                  ),

                  SizedBox(height: 50.h),

                  // keep your toggles commented if you want
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}