import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleService {
  LocaleService._();

  static const _localeKey = 'app_locale';

  static final ValueNotifier<Locale> notifier =
      ValueNotifier<Locale>(const Locale('ar'));

  static SharedPreferences? _prefs;

  static bool get isArabic => notifier.value.languageCode == 'ar';

  /// Loads the persisted locale, if any. Call once at startup before runApp.
  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _prefs = prefs;
      final saved = prefs.getString(_localeKey);
      if (saved == 'en' || saved == 'ar') {
        notifier.value = Locale(saved!);
      }
    } catch (_) {
      // Storage unavailable (e.g. in tests) — keep the default locale.
    }
  }

  static void toggle() {
    setLocale(isArabic ? const Locale('en') : const Locale('ar'));
  }

  /// Persists synchronously against the cached prefs instance so the write
  /// starts immediately instead of waiting on a second getInstance() round
  /// trip — that extra hop was wide enough for the write to be lost when the
  /// user backgrounds/kills the app right after switching language.
  static void setLocale(Locale locale) {
    notifier.value = locale;
    final prefs = _prefs;
    if (prefs != null) {
      prefs.setString(_localeKey, locale.languageCode);
    } else {
      SharedPreferences.getInstance()
          .then((p) {
            _prefs = p;
            return p.setString(_localeKey, locale.languageCode);
          })
          .catchError((_) => false);
    }
  }
}
