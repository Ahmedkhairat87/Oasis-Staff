import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:oasisstaff/core/strings_manager.dart';

import '../../../../../core/services/attendanceServices/attendanceService.dart';
import '../../../../../model/HRAttendence/DaliyAtt/AttMonths.dart';
import '../../../../../model/HRAttendence/DaliyAtt/DailyAttendanceResponse.dart';
import '../../../../../model/HRAttendence/DaliyAtt/EmpAtt.dart';
import '../../../../../model/HRAttendence/HRAttModels/HRMonths.dart';
import '../../../supervision-QR-Scan.dart';
import '../Screen/month_attendance_details_screen.dart';
import 'ATTCard.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  // UI
  final ScrollController _daysController = ScrollController();

  // Months
  late Future<AttMonths> _monthsFuture;
  List<HrMonths> _months = [];
  int _selectedMonthIndex = 0;

  // Range + selection
  DateTime _rangeStart = DateTime.now();
  DateTime _rangeEnd = DateTime.now();
  DateTime _selectedDate = DateTime.now();

  // Month data (HRATT)
  Future<DailyAttendanceResponse>? _monthAttFuture;

  @override
  void initState() {
    super.initState();
    _monthsFuture = AttendanceService.getAttendanceMonths();
  }

  @override
  void dispose() {
    _daysController.dispose();
    super.dispose();
  }

  // =========================
  // Helpers
  // =========================
  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<DateTime> _buildRangeDays(DateTime start, DateTime end) {
    final days = <DateTime>[];
    var cur = _dateOnly(start);
    final last = _dateOnly(end);
    while (!cur.isAfter(last)) {
      days.add(cur);
      cur = cur.add(const Duration(days: 1));
    }
    return days;
  }

  DateTime? _tryParseApiDate(String? s) {
    if (s == null) return null;
    final t = s.trim();
    if (t.isEmpty) return null;

    // ISO
    try {
      return DateTime.parse(t);
    } catch (_) {}

    // fallback MM/dd/yyyy
    try {
      return DateFormat('MM/dd/yyyy').parse(t.split(' ').first);
    } catch (_) {}

    return null;
  }

  ({DateTime start, DateTime end}) _parseDurationDays(String durationDays) {
    // "2026-01-21,2026-02-20"
    final parts = durationDays.split(',');
    final start = DateTime.parse(parts[0].trim());
    final end = DateTime.parse(parts[1].trim());
    return (start: _dateOnly(start), end: _dateOnly(end));
  }

  HrMonths? _findPreviousNonCurrentMonth() {
    // months response seems: Current then February then January...
    // so previous of Current is index 1 if exists
    if (_months.length >= 2) return _months[1];
    return null;
  }

  ({DateTime start, DateTime end}) _getMonthRange(HrMonths m) {
    final now = _dateOnly(DateTime.now());

    // Non-current months
    final dd = (m.durationDays ?? "").trim();
    if (dd.isNotEmpty && dd.contains(',')) {
      return _parseDurationDays(dd);
    }

    // Current month (serNo 9999) with empty durationDays
    final prev = _findPreviousNonCurrentMonth();
    if (prev != null) {
      final prevDd = (prev.durationDays ?? "").trim();
      if (prevDd.isNotEmpty && prevDd.contains(',')) {
        final prevRange = _parseDurationDays(prevDd);
        final start = _dateOnly(prevRange.end.add(const Duration(days: 1)));
        final end = now;
        return (start: start, end: end);
      }
    }

    // Fallback: normal calendar month
    final start = DateTime(now.year, now.month, 1);
    return (start: start, end: now);
  }

  void _scrollToSelectedDay() {
    if (!_daysController.hasClients) return;

    final days = _buildRangeDays(_rangeStart, _rangeEnd);
    final index = days.indexWhere((d) => _sameDay(d, _selectedDate));
    if (index < 0) return;

    final itemExtent = 74.w; // chip width + spacing
    final target = (index * itemExtent).clamp(
      0.0,
      _daysController.position.maxScrollExtent,
    );

    _daysController.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _selectMonth(int newIndex) {
    if (newIndex < 0 || newIndex >= _months.length) return;

    final m = _months[newIndex];
    final range = _getMonthRange(m);

    setState(() {
      _selectedMonthIndex = newIndex;
      _rangeStart = range.start;
      _rangeEnd = range.end;

      // default selected day:
      final today = _dateOnly(DateTime.now());
      _selectedDate = today.isAfter(_rangeEnd) ? _rangeEnd : today;
      if (_selectedDate.isBefore(_rangeStart)) _selectedDate = _rangeStart;

      // load month attendance using serNo
      final serNo = (m.serNo ?? 9999) as num;
      _monthAttFuture = AttendanceService.getMonthAttendance(monthSer: serNo);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelectedDay());
  }

  // =========================
  // Attendance parsing
  // =========================
  bool _isTrue(dynamic v) {
    final s = (v ?? "").toString().toLowerCase().trim();
    return s == "true" || s == "1" || s == "yes";
  }

  String _cleanTime(String? t) {
    final v = (t ?? "").trim();
    if (v.isEmpty) return "--";
    if (v == "00:00:00") return "--";
    return v;
  }

  String _pickBestTime(List<EmpAtt> records) {
    for (final r in records) {
      final t = _cleanTime(r.attendanceTime);
      if (t != "--") return t;
    }
    return "--";
  }

  DayAttendanceVM _buildDayVM(List<EmpAtt> monthList, DateTime selectedDay) {
    final dayRecords = monthList.where((r) {
      final d = _tryParseApiDate(r.attendanceDate);
      return d != null && _sameDay(_dateOnly(d), _dateOnly(selectedDay));
    }).toList();

    final inRecords = dayRecords
        .where((r) => (r.checkInOut ?? "").toString().toUpperCase().trim() == "IN")
        .toList();

    final outRecords = dayRecords
        .where((r) => (r.checkInOut ?? "").toString().toUpperCase().trim() == "OUT")
        .toList();

    final nullRecords = dayRecords
        .where((r) => (r.checkInOut == null) || (r.checkInOut ?? "").toString().trim().isEmpty)
        .toList();

    final inAll = [...inRecords, ...nullRecords];
    final outAll = [...outRecords, ...nullRecords];

    final inTime = _pickBestTime(inAll);
    final outTime = _pickBestTime(outAll);

    final inVM = AttendanceCardVM(
      time: inTime,
      status: _pickDayStatus(inAll, hasRealTime: inTime != "--"),
      needPermission: inAll.any((r) => _isTrue(r.perBtnStatus)),
      isAbsent: inAll.any((r) => _isTrue(r.aBSBtnStatus)),
    );

    final outVM = AttendanceCardVM(
      time: outTime,
      status: _pickDayStatus(outAll, hasRealTime: outTime != "--"),
      needPermission: outAll.any((r) => _isTrue(r.perBtnStatus)),
      isAbsent: outAll.any((r) => _isTrue(r.aBSBtnStatus)),
    );

    return DayAttendanceVM(inVM: inVM, outVM: outVM);
  }

  String _pickDayStatus(List<EmpAtt> records, {required bool hasRealTime}) {
    final hasAbsent = records.any(
          (r) =>
      _isTrue(r.aBSBtnStatus) ||
          (r.statusDesc ?? "").toString().toLowerCase().contains("absent"),
    );
    if (hasAbsent) return "Absent";

    final hasDelay = records.any(
          (r) => (r.statusDesc ?? "").toString().toLowerCase().contains("delay"),
    );
    if (hasDelay) return "Delay";

    if (hasRealTime) return "On Time";
    return "No data";
  }

  // =========================
  // BUILD
  // =========================
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return FutureBuilder<AttMonths>(
      future: _monthsFuture,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return Center(child: Text("Failed to load months: ${snap.error}"));
        }

        final data = snap.data;
        _months = data?.hRMonths ?? [];

        if (_months.isEmpty) {
          return const Center(child: Text("No months"));
        }

        // first time select (avoid looping setState)
        if (_monthAttFuture == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _selectMonth(0); // Current
          });
        }

        final selectedMonth = _months[_selectedMonthIndex];
        final days = _buildRangeDays(_rangeStart, _rangeEnd);
        final totalDays = days.length;

        return Material(
          color: Colors.transparent,
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(12.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ================= Month menu + range =================
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => _selectMonth(_selectedMonthIndex - 1),
                        icon: Icon(Icons.chevron_left, color: cs.primary),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Dropdown menu
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                              decoration: BoxDecoration(
                                color: cs.surface,
                                borderRadius: BorderRadius.circular(14.r),
                                border: Border.all(color: cs.onSurface.withOpacity(0.06)),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<int>(
                                  value: _selectedMonthIndex,
                                  isDense: true,
                                  isExpanded: true,
                                  items: List.generate(_months.length, (i) {
                                    final m = _months[i];
                                    return DropdownMenuItem(
                                      value: i,
                                      child: Text(
                                        m.monthName ?? "Month",
                                        style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w800),
                                      ),
                                    );
                                  }),
                                  onChanged: (i) {
                                    if (i != null) _selectMonth(i);
                                  },
                                ),
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              "${DateFormat.yMMMd(context.locale.languageCode).format(_rangeStart)}  →  ${DateFormat.yMMMd(context.locale.languageCode).format(_rangeEnd)}",
                              textAlign: TextAlign.center,
                              style: tt.displayMedium?.copyWith(
                                color: cs.onSurface.withOpacity(0.65),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _selectMonth(_selectedMonthIndex + 1),
                        icon: Icon(Icons.chevron_right, color: cs.primary),
                      ),
                    ],
                  ),

                  SizedBox(height: 10.h),

                  // ================= Day chips =================
                  SizedBox(
                    height: 70.h,
                    child: ListView.separated(
                      controller: _daysController,
                      scrollDirection: Axis.horizontal,
                      itemCount: days.length,
                      separatorBuilder: (_, __) => SizedBox(width: 10.w),
                      itemBuilder: (_, i) {
                        final d = days[i];
                        final isSelected = _sameDay(d, _selectedDate);
                        final isToday = _sameDay(d, DateTime.now());

                        return InkWell(
                          borderRadius: BorderRadius.circular(14.r),
                          onTap: () => setState(() => _selectedDate = d),
                          child: Container(
                            width: 64.w,
                            padding: EdgeInsets.symmetric(vertical: 10.h),
                            decoration: BoxDecoration(
                              color: isSelected ? cs.primary : cs.surface,
                              borderRadius: BorderRadius.circular(14.r),
                              border: Border.all(
                                color: isToday && !isSelected
                                    ? cs.primary.withOpacity(0.45)
                                    : cs.onSurface.withOpacity(0.06),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                  color: Colors.black.withOpacity(0.05),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  DateFormat('dd').format(d),
                                  style: tt.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: isSelected ? cs.onPrimary : cs.onSurface,
                                  ),
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  DateFormat('EEE').format(d),
                                  style: tt.displayMedium?.copyWith(
                                    color: isSelected
                                        ? cs.onPrimary.withOpacity(0.9)
                                        : cs.onSurface.withOpacity(0.65),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  SizedBox(height: 16.h),
                  Divider(color: cs.outline.withOpacity(0.6)),
                  SizedBox(height: 16.h),

                  // ================= Today Attendance =================
                  Text(
                    "Today Attendance",
                    style: tt.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.primary,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    DateFormat.yMMMMd(context.locale.languageCode).format(_selectedDate),
                    style: tt.displayMedium?.copyWith(
                      color: cs.onSurface.withOpacity(0.65),
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // ================= Attendance Grid =================
                  FutureBuilder<DailyAttendanceResponse>(
                    future: _monthAttFuture,
                    builder: (context, attSnap) {
                      if (attSnap.connectionState == ConnectionState.waiting) {
                        return _attendanceGrid(
                          inVm: const AttendanceCardVM(time: "...", status: "Loading"),
                          outVm: const AttendanceCardVM(time: "...", status: "Loading"),
                          onTapIn: () {},
                          onTapOut: () {},
                          totalDaysValue: "$totalDays",
                          onTapTotalDays: () {},
                        );
                      }

                      if (attSnap.hasError) {
                        return _attendanceGrid(
                          inVm: const AttendanceCardVM(time: "--", status: "Failed"),
                          outVm: const AttendanceCardVM(time: "--", status: "Failed"),
                          onTapIn: () {},
                          onTapOut: () {},
                          totalDaysValue: "$totalDays",
                          onTapTotalDays: () {},
                        );
                      }

                      final monthList = attSnap.data?.empATT ?? [];
                      final dayVm = _buildDayVM(monthList, _selectedDate);

                      return _attendanceGrid(
                        inVm: dayVm.inVM,
                        outVm: dayVm.outVM,
                        onTapIn: () {},
                        onTapOut: () {},
                        totalDaysValue: "$totalDays",
                        onTapTotalDays: () async {
                          final picked = await Navigator.of(context).push<DateTime>(
                            MaterialPageRoute(
                              builder: (_) => MonthAttendanceDetailsScreen(
                                month: _rangeStart, // anchor
                                monthList: monthList,
                                initialSelected: _selectedDate,
                              ),
                            ),
                          );

                          if (!mounted) return;
                          if (picked != null) {
                            setState(() => _selectedDate = _dateOnly(picked));
                            WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelectedDay());
                          }
                        },
                      );
                    },
                  ),

                  SizedBox(height: 18.h),

                  // ================= Teachers Supervision =================
                  Text(
                    "Teachers Supervision",
                    style: tt.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.primary,
                    ),
                  ),
                  SizedBox(height: 12.h),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12.h,
                    crossAxisSpacing: 12.w,
                    childAspectRatio: 2.25,
                    children: [
                      _QuickAccessTile(
                        icon: Icons.event_note_rounded,
                        title: "Supervision Schedule",
                        onTap: () {},
                      ),
                      _QuickAccessTile(
                        icon: Icons.qr_code_scanner_rounded,
                        title: "Supervision Attendance",
                        onTap: () async {
                          final result = await Navigator.of(context).push<String>(
                            MaterialPageRoute(builder: (_) => const SupervisionQrScannerScreen()),
                          );
                          if (!context.mounted) return;
                          if (result == null || result.isEmpty) return;

                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(content: Text("QR: $result")));
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: 12.h),

                  // ================= Your Activity =================
                  Row(
                    children: [
                      Text(
                        StringsManager.urActiv.tr(),
                        style: tt.labelMedium?.copyWith(color: cs.primary),
                      ),
                      const Spacer(),
                      Text(
                        StringsManager.viwAl.tr(),
                        style: tt.labelMedium?.copyWith(color: cs.tertiary),
                      ),
                    ],
                  ),

                  SizedBox(height: 12.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // =========================
  // GRID
  // =========================
  Widget _attendanceGrid({
    required AttendanceCardVM inVm,
    required AttendanceCardVM outVm,
    required VoidCallback onTapIn,
    required VoidCallback onTapOut,
    required String totalDaysValue,
    required VoidCallback onTapTotalDays,
  }) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12.h,
      crossAxisSpacing: 12.w,
      childAspectRatio: 1.25,
      children: [
        AttendanceCard(icon: Icons.login_rounded, title: "Check In", vm: inVm, onTap: onTapIn),
        AttendanceCard(icon: Icons.logout_rounded, title: "Check Out", vm: outVm, onTap: onTapOut),
        const _AttendanceCard(
          icon: Icons.free_breakfast_rounded,
          title: "Break Time",
          bigValue: "00:30 min",
          subValue: "Avg Time 30 min",
        ),
        _AttendanceCard(
          icon: Icons.calendar_month_rounded,
          title: "Total Days",
          bigValue: totalDaysValue,
          subValue: "Days in range",
          onTap: onTapTotalDays,
        ),
      ],
    );
  }
}

// VM (keep here)
class DayAttendanceVM {
  final AttendanceCardVM inVM;
  final AttendanceCardVM outVM;
  const DayAttendanceVM({required this.inVM, required this.outVM});
}

// ==================== SMALL TILE ====================
class _QuickAccessTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _QuickAccessTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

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
        child: Row(
          children: [
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: cs.primary.withOpacity(0.10),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: cs.primary, size: 22.r),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tt.displayMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== STATIC CARD ====================
class _AttendanceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String bigValue;
  final String subValue;
  final VoidCallback? onTap;

  const _AttendanceCard({
    required this.icon,
    required this.title,
    required this.bigValue,
    required this.subValue,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    final content = Container(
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
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: cs.primary.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: cs.primary, size: 20.r),
          ),
          SizedBox(height: 10.h),
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: tt.displayMedium),
          const Spacer(),
          Text(
            bigValue,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tt.labelMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 4.h),
          Text(
            subValue,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tt.displayMedium?.copyWith(color: cs.onSurface.withOpacity(0.65)),
          ),
        ],
      ),
    );

    if (onTap == null) return content;

    return InkWell(
      borderRadius: BorderRadius.circular(16.r),
      onTap: onTap,
      child: content,
    );
  }
}