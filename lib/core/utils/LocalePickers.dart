import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

class LocalePickers {
  /// Picks localized text by app languageCode (ar/en/fr) with fallback.
  static String pick({
    required BuildContext context,
    String? ar,
    String? en,
    String? fr,
    String fallback = "",
  }) {
    final lang = context.locale.languageCode;

    String norm(String? v) => (v ?? "").trim();

    final arV = norm(ar);
    final enV = norm(en);
    final frV = norm(fr);

    if (lang == "ar" && arV.isNotEmpty) return arV;
    if (lang == "fr" && frV.isNotEmpty) return frV;
    if (lang == "en" && enV.isNotEmpty) return enV;

    // fallback priority
    if (enV.isNotEmpty) return enV;
    if (arV.isNotEmpty) return arV;
    if (frV.isNotEmpty) return frV;
    return fallback;
  }
}