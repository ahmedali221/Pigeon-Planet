import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Public Terms & Conditions / Privacy Policy pages, hosted on the admin
/// dashboard domain (no login needed). Opened in the user's browser in the
/// current app language.
class LegalLinks {
  LegalLinks._();

  static const String _baseUrl = 'https://dashboard.pigeon-planet.com';

  static Future<void> openTerms(BuildContext context) =>
      _open(context, 'terms');

  static Future<void> openPrivacy(BuildContext context) =>
      _open(context, 'privacy');

  static Future<void> openDeleteAccount(BuildContext context) =>
      _open(context, 'delete-account');

  static Future<void> _open(BuildContext context, String page) async {
    final lang =
        Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'ar';
    final uri = Uri.parse('$_baseUrl/$page?lang=$lang');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }
}

/// Tappable inline link for use inside a [Text.rich] span tree.
WidgetSpan legalLinkSpan({
  required String text,
  required VoidCallback onTap,
  required TextStyle style,
}) {
  return WidgetSpan(
    alignment: PlaceholderAlignment.baseline,
    baseline: TextBaseline.alphabetic,
    child: GestureDetector(
      onTap: onTap,
      child: Text(text, style: style),
    ),
  );
}
