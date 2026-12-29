import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds an invite code that arrived through a shared link
/// (`https://api.pigeon-planet.com/referrals/<code>`) until the user is signed
/// in and the redeem screen can open. Persisted, so it survives the sign-up
/// flow and an app restart.
class ReferralLinkService {
  ReferralLinkService._();

  static const _prefsKey = 'pending_referral_code';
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
      if (saved != null && _codePattern.hasMatch(saved)) {
        pending.value = saved;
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
  }

  /// Returns the waiting code (if any) and clears it.
  static String? consume() {
    final code = pending.value;
    if (code == null) return null;
    pending.value = null;
    _prefs?.remove(_prefsKey);
    return code;
  }
}
