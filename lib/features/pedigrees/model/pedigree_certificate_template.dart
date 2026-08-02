import 'package:pigeon_planet/l10n/app_localizations.dart';

/// A selectable visual style for the exported pedigree certificate. The
/// underlying tree data and generation depth are identical across
/// templates — only chrome, card decoration, and labeling differ.
enum PedigreeCertificateTemplate {
  detailed,
  classicFrame,
  modernBadge,
  maroonLedger,
  originLedger,
}

extension PedigreeCertificateTemplateX on PedigreeCertificateTemplate {
  String displayName(AppLocalizations l) => switch (this) {
    PedigreeCertificateTemplate.detailed => l.pedigreeTemplateDetailed,
    PedigreeCertificateTemplate.classicFrame => l.pedigreeTemplateClassicFrame,
    PedigreeCertificateTemplate.modernBadge => l.pedigreeTemplateModernBadge,
    PedigreeCertificateTemplate.maroonLedger => l.pedigreeTemplateMaroonLedger,
    PedigreeCertificateTemplate.originLedger => l.pedigreeTemplateOriginLedger,
  };

  String description(AppLocalizations l) => switch (this) {
    PedigreeCertificateTemplate.detailed =>
      l.pedigreeTemplateDetailedDescription,
    PedigreeCertificateTemplate.classicFrame =>
      l.pedigreeTemplateClassicFrameDescription,
    PedigreeCertificateTemplate.modernBadge =>
      l.pedigreeTemplateModernBadgeDescription,
    PedigreeCertificateTemplate.maroonLedger =>
      l.pedigreeTemplateMaroonLedgerDescription,
    PedigreeCertificateTemplate.originLedger =>
      l.pedigreeTemplateOriginLedgerDescription,
  };

  /// Only the [detailed] template exposes per-card title-color
  /// customization — the other 4 templates have a fixed color identity
  /// that defines their look, matching the reference designs they copy.
  bool get supportsTitleColorCustomization =>
      this == PedigreeCertificateTemplate.detailed;
}
