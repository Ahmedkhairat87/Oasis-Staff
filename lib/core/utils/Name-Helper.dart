class NameHelper {
  /// Returns only first and second name.
  static String firstTwo(String? fullName) {
    if (fullName == null) return "";

    final parts = fullName
        .trim()
        .split(RegExp(r'\s+')) // split by any spaces
        .where((e) => e.isNotEmpty)
        .toList();

    if (parts.isEmpty) return "";
    if (parts.length == 1) return parts.first;

    return "${parts[0]} ${parts[1]} ${parts[2]}";
  }
}