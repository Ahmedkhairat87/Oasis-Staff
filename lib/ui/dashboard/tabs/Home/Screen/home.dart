import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:oasisstaff/core/strings_manager.dart';
import 'package:oasisstaff/core/utils/LocalePickers.dart';
import 'package:oasisstaff/ui/dashboard/tabs/Home/Widget/home_tab.dart';
import 'package:oasisstaff/ui/dashboard/tabs/logout_tab.dart';
import 'package:oasisstaff/ui/dashboard/tabs/profile/profile_tab.dart';
import 'package:oasisstaff/ui/dashboard/tabs/settings_tab.dart';


import '../../../../../core/reusable_components/prefsHelper.dart';
import '../../../../../core/services/dashboardServices/dashboardService.dart';
import '../../../../../core/utils/Name-Helper.dart';
import '../../../../drawer/app_drawer.dart';
import '../../../../logIn.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = "HomeScreen";

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedItem = 0;
  final List<Widget> tabs = const [
    HomeTab(),
    ProfileTab(),
    //LogoutTab(),
    SettingsTab(),

  ];

  @override
  void initState() {
    super.initState();
    _loadDashboardStatus();
  }

  Future<void> _loadDashboardStatus() async {
    try {
      await DashboardService.accountStatus();
    } catch (e) {
      if (!mounted) return;
      // Keep design, just show a snack if needed
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load dashboard data: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final rawName = PrefsHelper.getString(Login.kEmpName) ?? "";
    final empName = NameHelper.firstTwo(rawName);
    final empPic  = PrefsHelper.getString(Login.kEmpPic) ?? "";
    final job     = PrefsHelper.getString(Login.kJobEn) ?? "";
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        elevation: 0,
        toolbarHeight: 110.h,
        leadingWidth: 56,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            color: colorScheme.onPrimary,
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
        titleSpacing: 0,
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundImage: (empPic.trim().isNotEmpty)
                  ? NetworkImage(empPic)
                  : const AssetImage('assets/images/profile_placeholder.png') as ImageProvider,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    StringsManager.welcome.tr(),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colorScheme.onPrimary,
                    ),
                  ),
                  Text(
                    empName.isEmpty ? "-" : empName,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    job.isEmpty ? "-" : job,
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: colorScheme.onPrimary.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewPadding.bottom, // ✅ Android system bar
        ),
        child: CurvedNavigationBar(
          index: selectedItem,
          height: 60.h,
          backgroundColor: Colors.transparent,
          color: colorScheme.primary,
          buttonBackgroundColor: colorScheme.primary,
          animationCurve: Curves.easeInOut,
          animationDuration: const Duration(milliseconds: 300),
          onTap: (index) => setState(() => selectedItem = index),
          items: [
            Icon(Icons.home, color: selectedItem == 0 ? Colors.white : colorScheme.onPrimary),
            Icon(Icons.person, color: selectedItem == 2 ? Colors.white : colorScheme.onPrimary),
            Icon(Icons.settings, color: selectedItem == 1 ? Colors.white : colorScheme.onPrimary),
            //Icon(Icons.logout, color: selectedItem == 3 ? Colors.white : colorScheme.onPrimary),

          ],
        ),
      ),
      drawer: const AppDrawer(),

      floatingActionButton: SizedBox(
        height: 50.r,
        width: 50.r,
        child: FloatingActionButton(
          onPressed: () {},
          backgroundColor: colorScheme.primary,
          foregroundColor: Colors.white,
          shape: StadiumBorder(
            side: BorderSide(color: colorScheme.onPrimary, width: 2),
          ),
          child: Icon(Icons.electric_bolt_rounded, size: 40.r),
        ),
      ),

      body: tabs[selectedItem],
    );
  }
}