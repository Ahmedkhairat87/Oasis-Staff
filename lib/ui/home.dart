import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:oasisstaff/core/strings_manager.dart';
import 'package:oasisstaff/ui/tabs/home_tab.dart';
import 'package:oasisstaff/ui/tabs/logout_tab.dart';
import 'package:oasisstaff/ui/tabs/profile_tab.dart';
import 'package:oasisstaff/ui/tabs/settings_tab.dart';

import 'drawer/app_drawer.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = "HomeScreen";

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedItem = 0;

  List<Widget> tabs = [HomeTab(), SettingsTab(), ProfileTab(), LogoutTab()];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        elevation: 0,
        toolbarHeight: 110.h, // 👈 this is the key
        leadingWidth: 56,
        leading: Builder(
          builder:
              (context) => IconButton(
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
            const CircleAvatar(
              radius: 28,
              backgroundImage: AssetImage(
                'assets/images/profile_placeholder.png',
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min, // 👈 true centering
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    StringsManager.welcome.tr(),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colorScheme.onPrimary,
                    ),
                  ),
                  Text(
                    "Michael Mitch",
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    "Lead UI/UX Designer",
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
      bottomNavigationBar: CurvedNavigationBar(
        index: selectedItem,
        height: 60.h,
        backgroundColor: Colors.transparent,
        color: colorScheme.primary,
        buttonBackgroundColor: Theme.of(context).colorScheme.primary,
        animationCurve: Curves.easeInOut,
        animationDuration: const Duration(milliseconds: 300),
        onTap: (index) {
          setState(() {
            selectedItem = index;
          });
        },
        items: [
          Icon(
            Icons.home,
            color: selectedItem == 0 ? Colors.white : colorScheme.onPrimary,
          ),
          Icon(
            Icons.settings,
            color: selectedItem == 1 ? Colors.white : colorScheme.onPrimary,
          ),
          Icon(
            Icons.person,
            color: selectedItem == 2 ? Colors.white : colorScheme.onPrimary,
          ),
          Icon(
            Icons.logout,
            color: selectedItem == 3 ? Colors.white : colorScheme.onPrimary,
          ),
        ],
      ),
      drawer: AppDrawer(),

      // FAB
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

      // Body
      body: tabs[selectedItem],
    );
  }
}
