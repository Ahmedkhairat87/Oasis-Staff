class HrMonths {
  final String monthName; // "February" / "Current"
  final int monthNo; // 0 for Current
  final int serNo; // 9999 / 115 / ...
  final DateTime? start; // derived from durationDays
  final DateTime? end; // derived from durationDays

  const HrMonths({
    required this.monthName,
    required this.monthNo,
    required this.serNo,
    required this.start,
    required this.end,
  });

  // --------- JSON helpers ----------
  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime? _tryParseDate(String s) {
    final t = s.trim();
    if (t.isEmpty) return null;
    try {
      return _dateOnly(DateTime.parse(t));
    } catch (_) {
      return null;
    }
  }

  static ({DateTime? start, DateTime? end}) _parseDurationDays(String? durationDays) {
    final raw = (durationDays ?? "").trim();
    if (raw.isEmpty) return (start: null, end: null);

    final parts = raw.split(',');
    if (parts.length < 2) return (start: null, end: null);

    final s = _tryParseDate(parts[0]);
    final e = _tryParseDate(parts[1]);
    return (start: s, end: e);
  }

  static String _formatYmd(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return "$y-$m-$day";
  }

  String get durationDays {
    if (start == null || end == null) return "";
    return "${_formatYmd(start!)}," "${_formatYmd(end!)}";
  }

  // --------- From/To JSON ----------
  factory HrMonths.fromJson(Map<String, dynamic> json) {
    // API keys in your response:
    // MonthName, MonthNo, serNo, durationDays
    final parsed = _parseDurationDays(json['durationDays']?.toString());

    return HrMonths(
      monthName: (json['MonthName'] ?? "").toString(),
      monthNo: (json['MonthNo'] is num) ? (json['MonthNo'] as num).toInt() : int.tryParse("${json['MonthNo']}") ?? 0,
      serNo: (json['serNo'] is num) ? (json['serNo'] as num).toInt() : int.tryParse("${json['serNo']}") ?? 0,
      start: parsed.start,
      end: parsed.end,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "MonthName": monthName,
      "MonthNo": monthNo,
      "serNo": serNo,
      "durationDays": durationDays, // write back as "YYYY-MM-DD,YYYY-MM-DD" or ""
    };
  }

  // --------- Your existing logic ----------
  bool contains(DateTime date) {
    if (start == null || end == null) return false;
    final d = _dateOnly(date);
    final s = _dateOnly(start!);
    final e = _dateOnly(end!);
    return !d.isBefore(s) && !d.isAfter(e);
  }

  HrMonths copyWith({DateTime? start, DateTime? end}) {
    return HrMonths(
      monthName: monthName,
      monthNo: monthNo,
      serNo: serNo,
      start: start ?? this.start,
      end: end ?? this.end,
    );
  }
}