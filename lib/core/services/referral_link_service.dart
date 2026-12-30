import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds an invite code that arrived through a shared link
/// (`https://api.pigeon-planet.com/referrals/<code>`). Signed-out users get it
/// pre-filled on the sign-up form; signed-in users get the redeem screen.
/// Persisted, so it survives an app restart, and dropped after 24 hours (the
/// lifetime of a code on the server).
class ReferralLinkService {
  ReferralLinkService._();

  static const _prefsKey = 'pending_referral_code';
  static const _prefsAtKey = 'pending_referral_code_at';
  static const _maxAge = Duration(hours: 24);
  static final _codePattern = RegExp(r'^[A-Za-z0-9]{4,32}$');

  /// Non-null while a code waits to be shown.
  static final ValueNotifier<String?> pending = ValueNotifier<String?>(null);

  static SharedPreferences? _prefs;

  /// Loads a code saved by a previous run. Call once at startup.
  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _prefs = prefs;
      final saved = prefs.getString(_prefsKey);
      final savedAt = prefs.getInt(_prefsAtKey);
      final fresh =
          savedAt != null &&
          DateTime.now().difference(
                DateTime.fromMillisecondsSinceEpoch(savedAt),
              ) <
              _maxAge;
      if (saved != null && fresh && _codePattern.hasMatch(saved)) {
        pending.value = saved;
      } else if (saved != null) {
        await prefs.remove(_prefsKey);
        await prefs.remove(_prefsAtKey);
      }
    } catch (_) {
      // Storage unavailable (e.g. in tests) — the in-memory value still works.
    }
  }

  /// Returns the code from a link path such as `/referrals/<code>`, or null.
  static String? codeFromUri(Uri uri) {
    final segments = uri.pathSegments;
    if (segments.length < 2 || segments.first != 'referrals') return null;
    final code = segments[1];
    return _codePattern.hasMatch(code) ? code : null;
  }

  static void capture(String code) {
    if (!_codePattern.hasMatch(code)) return;
    pending.value = code;
    _prefs?.setString(_prefsKey, code);
    _prefs?.setInt(_prefsAtKey, DateTime.now().millisecondsSinceEpoch);
  }

  /// Returns the waiting code (if any) and clears it.
  static String? consume() {
    final code = pending.value;
    if (code == null) return null;
    pending.value = null;
    _prefs?.remove(_prefsKey);
    _prefs?.remove(_prefsAtKey);
    return code;
  }
}
