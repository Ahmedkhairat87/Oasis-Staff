import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../model/sourcesResponse/Menu.dart';
import '../../model/sourcesResponse/SideMenu.dart';
import '../../model/sourcesResponse/SubMenu.dart';

class CategorySubMenuScreen extends StatelessWidget {
  final String title;
  final List<SideMenu> sideMenu;

  const CategorySubMenuScreen({
    super.key,
    required this.title,
    required this.sideMenu,
  });

  String _menuTitle(Menu? m) {
    return (m?.linkDescriptionEN?.trim().isNotEmpty == true)
        ? m!.linkDescriptionEN!.trim()
        : (m?.linkDescriptionAR?.trim().isNotEmpty == true)
        ? m!.linkDescriptionAR!.trim()
        : (m?.linkDescriptionFR ?? "").trim();
  }

  String _subTitle(SubMenu s) {
    return (s.sublinkDescriptionEN?.trim().isNotEmpty == true)
        ? s.sublinkDescriptionEN!.trim()
        : (s.sublinkDescriptionAr?.trim().isNotEmpty == true)
        ? s.sublinkDescriptionAr!.trim()
        : (s.sublinkDescriptionFR ?? "").trim();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: sideMenu.isEmpty
          ? const Center(child: Text("No sub menu available"))
          : ListView(
        children: sideMenu.map((sm) {
          final menu = sm.menu;
          final subs = menu?.subMenu ?? [];

          return ExpansionTile(
            leading: Icon(Icons.list_alt_rounded, color: colorScheme.primary),
            title: Text(
              _menuTitle(menu),
              style: Theme.of(context).textTheme.labelMedium,
            ),
            childrenPadding: EdgeInsets.only(left: 16.w),
            children: subs.map((s) {
              return ListTile(
                leading: Icon(Icons.chevron_right, size: 20, color: colorScheme.primary),
                title: Text(_subTitle(s), style: Theme.of(context).textTheme.displayMedium),
                subtitle: (s.navForm ?? "").isEmpty
                    ? null
                    : Text(
                  s.navForm ?? "",
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                onTap: () {
                  // Here you navigate based on API data:
                  // - navForm/storyBoard OR pageurlEN/AR/FR
                },
              );
            }).toList(),
          );
        }).toList(),
      ),
    );
  }
}