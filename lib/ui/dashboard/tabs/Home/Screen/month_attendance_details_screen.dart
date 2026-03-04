import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../../model/HRAttendence/DaliyAtt/EmpAtt.dart';

class MonthAttendanceDetailsScreen extends StatelessWidget {
  final DateTime month;               // first day of month
  final List<EmpAtt> monthList;       // already filtered to this month
  final DateTime? initialSelected;

  const MonthAttendanceDetailsScreen({
    super.key,
    required this.month,
    required this.monthList,
    this.initialSelected,
  });

  DateTime? _tryParseApiDate(String? s) {
    if (s == null) return null;
    final t = s.trim();
    if (t.isEmpty) return null;

    try {
      return DateTime.parse(t);
    } catch (_) {}

    try {
      return DateFormat('MM/dd/yyyy').parse(t.split(' ').first);
    } catch (_) {}

    return null;
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _cleanTime(String? t) {
    final v = (t ?? "").trim();
    if (v.isEmpty) return "--";
    if (v == "00:00:00") return "--";
    return v;
  }

  String _bestTime(List<EmpAtt> records) {
    for (final r in records) {
      final t = _cleanTime(r.attendanceTime);
      if (t != "--") return t;
    }
    return "--";
  }

  String _statusForDay(List<EmpAtt> records) {
    final lower = records.map((e) => (e.statusDesc ?? "").toString().toLowerCase());
    if (lower.any((s) => s.contains("absent"))) return "Absent";
    if (lower.any((s) => s.contains("delay"))) return "Delay";
    if (records.any((r) => _cleanTime(r.attendanceTime) != "--")) return "On time";
    return "No data";
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final daysCount = DateUtils.getDaysInMonth(month.year, month.month);
    final days = List.generate(daysCount, (i) => DateTime(month.year, month.month, i + 1));

    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat('MMMM yyyy').format(month)),
      ),
      body: ListView.separated(
        padding: EdgeInsets.all(12.r),
        itemCount: days.length,
        separatorBuilder: (_, __) => SizedBox(height: 10.h),
        itemBuilder: (_, i) {
          final d = days[i];

          final dayRecords = monthList.where((r) {
            final rd = _tryParseApiDate(r.attendanceDate);
            return rd != null && _sameDay(rd, d);
          }).toList();

          final inRecords = dayRecords.where((r) => (r.checkInOut ?? "").toUpperCase().trim() == "IN").toList();
          final outRecords = dayRecords.where((r) => (r.checkInOut ?? "").toUpperCase().trim() == "OUT").toList();

          final inTime = _bestTime(inRecords.isEmpty ? dayRecords : inRecords);
          final outTime = _bestTime(outRecords.isEmpty ? dayRecords : outRecords);
          final status = _statusForDay(dayRecords);

          final isSelected = initialSelected != null && _sameDay(d, initialSelected!);

          return InkWell(
            borderRadius: BorderRadius.circular(14.r),
            onTap: () => Navigator.pop(context, d), // ✅ يرجّع اليوم لـ HomeTab
            child: Container(
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                color: isSelected ? cs.primary.withOpacity(0.08) : cs.surface,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: cs.onSurface.withOpacity(0.06)),
              ),
              child: Row(
                children: [
                  // Date
                  SizedBox(
                    width: 92.w,
                    child: Text(
                      DateFormat('dd MMM').format(d),
                      style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  SizedBox(width: 8.w),

                  // IN/OUT
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("IN: $inTime   •   OUT: $outTime",
                            style: tt.displayMedium?.copyWith(
                              color: cs.onSurface.withOpacity(0.75),
                              fontWeight: FontWeight.w600,
                            )),
                        SizedBox(height: 6.h),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: cs.primary.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: cs.primary.withOpacity(0.15)),
                          ),
                          child: Text(
                            status,
                            style: tt.displayMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Icon(Icons.chevron_right, color: cs.onSurface.withOpacity(0.45)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}