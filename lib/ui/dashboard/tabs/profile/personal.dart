import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:oasisstaff/core/strings_manager.dart';

import '../../../../model/dashboardData/tabs/profileTab/Profile.dart';

class PersonalTab extends StatelessWidget {
  final Profile? profile;
  const PersonalTab({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final p = profile;
    final cs = Theme.of(context).colorScheme;

    Widget row(String label, String value) {
      return Padding(
        padding: EdgeInsets.only(bottom: 12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: cs.primary,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              value,
              style: TextStyle(
                color: cs.onSurface,
                fontSize: 16.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(height: 12.h),
            Divider(color: cs.outline),
          ],
        ),
      );
    }

    if (p == null) {
      return const Center(child: Text("No profile data"));
    }

    final fullName = (p.empName?.trim().isNotEmpty == true)
        ? p.empName!.trim()
        : "${p.firstName ?? ""} ${p.middlename ?? ""} ${p.lastname ?? ""}".trim();

    return Padding(
      padding: EdgeInsets.all(16.r),
      child: ListView(
        children: [
          row(StringsManager.name.tr(), fullName),
          row(StringsManager.mail.tr(), p.empemailPersonel ?? "-"),
          row(StringsManager.phone.tr(), p.mobileTel1 ?? "-"),
          row(StringsManager.address.tr(), p.addresse2 ?? p.addresse1 ?? "-"),
        ],
      ),
    );
  }
}