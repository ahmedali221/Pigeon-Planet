import 'locale_service.dart';

/// Selects the localized form of dynamic or data-layer text that cannot use a
/// widget [BuildContext]. UI copy should continue to use [AppLocalizations].
String localizedText({required String ar, required String en}) {
  return LocaleService.isArabic ? ar : en;
}
