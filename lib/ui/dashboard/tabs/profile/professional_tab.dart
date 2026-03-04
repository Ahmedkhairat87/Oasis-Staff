import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../core/strings_manager.dart';
import '../../../../model/dashboardData/tabs/profileTab/Profile.dart';

class ProfessionalTab extends StatelessWidget {
  final Profile? profile;
  const ProfessionalTab({super.key, required this.profile});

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

    return Padding(
      padding: EdgeInsets.all(16.r),
      child: ListView(
        children: [
          row(StringsManager.empID.tr(), (p.empNo?.toString() ?? "-")),
          row(StringsManager.job.tr(), p.jobFr ?? p.jobAr ?? "-"),
          row(StringsManager.schMail.tr(), p.schoolemail ?? "-"),
          row(StringsManager.empType.tr(), (p.contracttype?.toString() ?? "-")),
          row(StringsManager.manager.tr(), p.maincategoryDescEN ?? "-"),
          row(StringsManager.xper.tr(), (p.expYears?.isNotEmpty == true ? p.expYears! : "-")),
        ],
      ),
    );
  }
}