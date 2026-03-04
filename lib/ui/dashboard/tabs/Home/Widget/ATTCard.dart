import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AttendanceCardVM {
  final String time;
  final String status;
  final bool needPermission;
  final bool isAbsent;

  const AttendanceCardVM({
    required this.time,
    required this.status,
    this.needPermission = false,
    this.isAbsent = false,
  });
}

class AttendanceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final AttendanceCardVM vm;
  final VoidCallback onTap;

  const AttendanceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.vm,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    Widget badge(String text) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: cs.primary.withOpacity(0.10),
          borderRadius: BorderRadius.circular(999.r),
        ),
        child: Text(
          text,
          style: tt.displayMedium?.copyWith(
            color: cs.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return InkWell(
      borderRadius: BorderRadius.circular(16.r),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              blurRadius: 20,
              offset: const Offset(0, 8),
              color: Colors.black.withOpacity(0.06),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // header row
            Row(
              children: [
                Icon(icon, color: cs.primary),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tt.displayMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),

            SizedBox(height: 10.h),

            Text(
              vm.time,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w800),
            ),

            SizedBox(height: 6.h),

            Text(
              vm.status,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: tt.displayMedium?.copyWith(
                color: cs.onSurface.withOpacity(0.70),
              ),
            ),

            const Spacer(),

            // badges row
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                if (vm.isAbsent) badge("Absent"),
                if (vm.needPermission) badge("Permission"),
              ],
            ),
          ],
        ),
      ),
    );
  }
}