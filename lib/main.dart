
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:oasisstaff/ui/drawer/drawer_items/department/school_ips.dart';
import 'package:oasisstaff/ui/drawer/drawer_items/school_services/hr/employment_cert.dart';
import 'package:oasisstaff/ui/drawer/drawer_items/school_services/hr/face_recognition.dart';
import 'package:oasisstaff/ui/drawer/drawer_items/school_services/hr/permission.dart';
import 'package:oasisstaff/ui/drawer/drawer_items/school_services/marketing/design.dart';
import 'package:oasisstaff/ui/drawer/drawer_items/school_services/marketing/photographer.dart';
import 'package:oasisstaff/ui/drawer/drawer_items/school_services/security/daily_appointment.dart';
import 'package:oasisstaff/ui/drawer/drawer_items/school_services/security/equipment_permission.dart';
import 'package:oasisstaff/ui/drawer/drawer_items/school_services/security/history_modification.dart';
import 'package:oasisstaff/ui/drawer/drawer_items/school_services/security/new_appointment.dart';
import 'package:oasisstaff/ui/drawer/drawer_items/school_services/security/student_permission.dart';
import 'package:oasisstaff/ui/drawer/drawer_items/school_services/security/student_permission_follow_up.dart';
import 'package:oasisstaff/ui/drawer/drawer_items/school_services/service/daily_service.dart';
import 'package:oasisstaff/ui/drawer/drawer_items/school_services/service/follow_up.dart';
import 'package:oasisstaff/ui/drawer/drawer_items/school_services/stock/annual_order.dart';
import 'package:oasisstaff/ui/drawer/drawer_items/school_services/stock/semiannual_order.dart';
import 'package:oasisstaff/ui/drawer/reserved.dart';
import 'package:provider/provider.dart';

import 'core/app_style.dart';
import 'core/providers/thememode_provider.dart';

import 'core/auth/app_lock_watcher.dart';
import 'core/auth/root_nav_key.dart';
import 'core/auth/route_name_observer.dart';
import 'core/auth/prefs_auth.dart';

import 'core/reusable_components/prefsHelper.dart';
import 'ui/logIn.dart';
import 'ui/dashboard/tabs/Home/Screen/home.dart';

Future<String> _resolveStartRoute() async {
  final token = await PrefsAuth.getToken();
  if (token.isNotEmpty) return HomeScreen.routeName;
  return Login.routeName;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await ScreenUtil.ensureScreenSize();

  final startRoute = await _resolveStartRoute();
  await PrefsHelper.init();

  runApp(
    AppLockWatcher(
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeModeProvider()..initTheme()),
        ],
        child: EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
          path: 'assets/translations',
          fallbackLocale: const Locale('en'),
          child: MyApp(initialRoute: startRoute),
        ),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, __) {
        return MaterialApp(
          navigatorKey: rootNavKey,
          navigatorObservers: [routeObserver, RouteNameObserver()],
          debugShowCheckedModeBanner: false,
          title: 'Oasis Staff',
          theme: AppStyle.lightTheme,
          darkTheme: AppStyle.darkTheme,
          themeMode: context.watch<ThemeModeProvider>().currentTheme,

          initialRoute: initialRoute,
          routes: {
            Login.routeName: (_) => const Login(),
            HomeScreen.routeName: (_) => const HomeScreen(),
            SchoolIps.routeName: (context) => SchoolIps(),
            AnnualOrder.routeName: (context) => AnnualOrder(),
            SemiannualOrder.routeName: (context) => SemiannualOrder(),
            DailyService.routeName: (context) => DailyService(),
            ServiceFollowUp.routeName: (context) => ServiceFollowUp(),
            PhotographerRequest.routeName: (context) => PhotographerRequest(),
            GraphicDesignRequest.routeName: (context) => GraphicDesignRequest(),
            FaceRecognitionRegistration.routeName:
                (context) => FaceRecognitionRegistration(),
            Permissions.routeName: (context) => Permissions(),
            CertificateOfEmployment.routeName:
                (context) => CertificateOfEmployment(),
            NewAppointment.routeName: (context) => NewAppointment(),
            DailyAppointment.routeName: (context) => DailyAppointment(),
            SecurityHistoryAndModifications.routeName:
                (context) => SecurityHistoryAndModifications(),
            StudentPermission.routeName: (context) => StudentPermission(),
            StudentPermissionFollowUp.routeName:
                (context) => StudentPermissionFollowUp(),
            EquipmentPermission.routeName: (context) => EquipmentPermission(),
            Reserved.routeName: (context) => Reserved(),
          },

          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
        );
      },
    );
  }
}