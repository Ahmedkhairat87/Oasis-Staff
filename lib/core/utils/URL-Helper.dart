const String _hrHost = "hr.oasisdemaadi.com";
const String _staffHost = "staff.oasisdemaadi.com";

String buildDocUrl(String? pathOrUrl) {
  if (pathOrUrl == null) return "";
  final raw = pathOrUrl.trim();
  if (raw.isEmpty) return "";

  final normalized = raw.replaceAll('\\', '/');

  // Already full URL from API
  if (normalized.startsWith("http://") || normalized.startsWith("https://")) {
    return normalized;
  }

  final clean = normalized.startsWith("/") ? normalized.substring(1) : normalized;

  // ✅ Encodes spaces safely
  final uri = Uri(
    scheme: "https",
    host: _hrHost,
    pathSegments: clean.split('/'),
  );

  return uri.toString();
}

String buildPhotoUrl(String? pathOrUrl) {
  if (pathOrUrl == null) return "";
  final raw = pathOrUrl.trim();
  if (raw.isEmpty) return "";

  final normalized = raw.replaceAll('\\', '/');

  // Already full URL from API (your emp_pic is full)
  if (normalized.startsWith("http://") || normalized.startsWith("https://")) {
    return normalized;
  }

  final clean = normalized.startsWith("/") ? normalized.substring(1) : normalized;

  final uri = Uri(
    scheme: "https",
    host: _staffHost,
    pathSegments: clean.split('/'),
  );

  return uri.toString();
}