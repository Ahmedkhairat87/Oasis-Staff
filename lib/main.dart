import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:oasisstaff/core/app_style.dart';
import 'package:oasisstaff/core/providers/thememode_provider.dart';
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
import 'package:oasisstaff/ui/logIn.dart';
import 'package:oasisstaff/ui/home.dart';
import 'package:provider/provider.dart';
import 'core/reusable_components/prefsHelper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScreenUtil.ensureScreenSize();
  await EasyLocalization.ensureInitialized();
  await PrefsHelper.init();
  runApp(
    EasyLocalization(
      supportedLocales: [Locale('en'), Locale('ar'), Locale('fr')],
      path: 'assets/translations',
      fallbackLocale: Locale('en'),
      child: ChangeNotifierProvider(
        create: (context) => ThemeModeProvider()..initTheme(),
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    ThemeModeProvider themeProvider = Provider.of<ThemeModeProvider>(context);
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          debugShowCheckedModeBanner: false,
          title: 'Oasis Staff Application',
          theme: AppStyle.lightTheme,
          darkTheme: AppStyle.darkTheme,
          themeMode: themeProvider.currentTheme,
          routes: {
            Login.routeName: (context) => Login(),
            HomeScreen.routeName: (context) => HomeScreen(),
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
          initialRoute: HomeScreen.routeName,
          home: HomeScreen(),
        );
      },
    );
  }
}
