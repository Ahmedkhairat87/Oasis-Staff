import 'package:intl/intl.dart';

import 'HRMonths.dart';

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime? _tryParseYmd(String? s) {
  if (s == null) return null;
  final t = s.trim();
  if (t.isEmpty) return null;
  try {
    return DateTime.parse(t);
  } catch (_) {
    try {
      return DateFormat('yyyy-MM-dd').parse(t);
    } catch (_) {
      return null;
    }
  }
}

/// durationDays format: "2026-01-21,2026-02-20"
({DateTime? start, DateTime? end}) parseDurationDays(String? durationDays) {
  if (durationDays == null) return (start: null, end: null);
  final t = durationDays.trim();
  if (t.isEmpty) return (start: null, end: null);
  final parts = t.split(',');
  if (parts.length != 2) return (start: null, end: null);

  final s = _tryParseYmd(parts[0]);
  final e = _tryParseYmd(parts[1]);

  return (
  start: s == null ? null : _dateOnly(s),
  end: e == null ? null : _dateOnly(e),
  );
}

/// ✅ Your rule for Current:
/// start = previousMonth.end + 1 day
/// end = today
List<HrMonths> normalizeMonthsWithCurrentRule(List<HrMonths> months, DateTime today) {
  final t = _dateOnly(today);

  // sort by end date desc (newest first) when possible
  final sorted = [...months]..sort((a, b) {
    final ae = a.end ?? DateTime(1900);
    final be = b.end ?? DateTime(1900);
    return be.compareTo(ae);
  });

  final currentIndex = sorted.indexWhere((m) => m.serNo == 9999 || m.monthName.toLowerCase() == "current");
  if (currentIndex == -1) return sorted;

  // find previous month that has an end date
  HrMonths? prev;
  for (final m in sorted) {
    if (m == sorted[currentIndex]) continue;
    if (m.end != null) {
      prev = m;
      break;
    }
  }

  if (prev?.end == null) {
    // can't compute start — keep as is
    return sorted.map((m) {
      if (m == sorted[currentIndex]) return m.copyWith(end: t);
      return m;
    }).toList();
  }

  final start = _dateOnly(prev!.end!).add(const Duration(days: 1));
  final end = t;

  return sorted.map((m) {
    if (m == sorted[currentIndex]) return m.copyWith(start: start, end: end);
    return m;
  }).toList();
}