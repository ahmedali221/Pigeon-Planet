import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/pedigree_certificate_template.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

/// Lets the user pick which visual style the exported pedigree certificate
/// should use before opening the full data-driven preview. Each option shows
/// a small static mockup of that template's chrome (border, card shape,
/// labels) — not a real render of the user's tree, so it's cheap to build
/// and always looks the same regardless of the bird's data.
class PedigreeTemplatePickerPage extends StatelessWidget {
  final ValueChanged<PedigreeCertificateTemplate> onTemplateSelected;

  const PedigreeTemplatePickerPage({
    super.key,
    required this.onTemplateSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: l.pedigreeChooseTemplateTitle,
        showCartAction: false,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Text(
              l.pedigreeChooseTemplateHint,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.72,
              ),
              itemCount: PedigreeCertificateTemplate.values.length,
              itemBuilder: (context, index) {
                final template = PedigreeCertificateTemplate.values[index];
                return _TemplateOptionCard(
                  template: template,
                  onTap: () => onTemplateSelected(template),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TemplateOptionCard extends StatelessWidget {
  final PedigreeCertificateTemplate template;
  final VoidCallback onTap;

  const _TemplateOptionCard({required this.template, required this.onTap});

  Widget _thumbnail() => switch (template) {
    PedigreeCertificateTemplate.detailed => const _DetailedThumbnail(),
    PedigreeCertificateTemplate.classicFrame => const _ClassicFrameThumbnail(),
    PedigreeCertificateTemplate.modernBadge => const _ModernBadgeThumbnail(),
    PedigreeCertificateTemplate.maroonLedger => const _MaroonLedgerThumbnail(),
    PedigreeCertificateTemplate.originLedger => const _OriginLedgerThumbnail(),
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: Center(child: _thumbnail())),
              const SizedBox(height: 10),
              Text(
                template.displayName(l),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                template.description(l),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small placeholder rectangle standing in for a card in a template's
/// thumbnail mockup — never shows real bird data.
class _MockBox extends StatelessWidget {
  final double width;
  final double height;
  final Color borderColor;
  final Color fillColor;
  final double radius;
  final bool shadow;
  final Color? headerColor;
  final String? cornerLabel;
  final Color cornerLabelColor;

  const _MockBox({
    required this.width,
    required this.height,
    required this.borderColor,
    this.fillColor = Colors.white,
    this.radius = 3,
    this.shadow = false,
    this.headerColor,
    this.cornerLabel,
    this.cornerLabelColor = Colors.black87,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
        boxShadow: shadow
            ? const [
                BoxShadow(color: Color(0x33000000), offset: Offset(2, 2)),
              ]
            : null,
      ),
      child: headerColor == null
          ? (cornerLabel == null
                ? null
                : Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: Text(
                        cornerLabel!,
                        style: TextStyle(
                          fontSize: 7,
                          fontWeight: FontWeight.bold,
                          color: cornerLabelColor,
                        ),
                      ),
                    ),
                  ))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: (height * 0.3).clamp(8.0, height),
                  color: headerColor,
                  child: cornerLabel == null
                      ? null
                      : Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 3),
                            child: Text(
                              cornerLabel!,
                              style: TextStyle(
                                fontSize: 7,
                                fontWeight: FontWeight.bold,
                                color: cornerLabelColor,
                              ),
                            ),
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}

/// Self card (tall, left) + two ancestor cards (right, stacked) — the same
/// silhouette every template's real grid renders, at thumbnail scale.
class _TreeSilhouette extends StatelessWidget {
  final Widget Function() selfBox;
  final Widget Function() fatherBox;
  final Widget Function() motherBox;

  const _TreeSilhouette({
    required this.selfBox,
    required this.fatherBox,
    required this.motherBox,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        selfBox(),
        const SizedBox(width: 5),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            fatherBox(),
            const SizedBox(height: 5),
            motherBox(),
          ],
        ),
      ],
    );
  }
}

class _DetailedThumbnail extends StatelessWidget {
  const _DetailedThumbnail();

  @override
  Widget build(BuildContext context) {
    return _TreeSilhouette(
      selfBox: () => _MockBox(
        width: 30,
        height: 76,
        borderColor: const Color(0xFFB7BCC1),
        headerColor: AppColors.primary,
      ),
      fatherBox: () => _MockBox(
        width: 30,
        height: 35,
        borderColor: const Color(0xFFB7BCC1),
        headerColor: AppColors.blue,
      ),
      motherBox: () => _MockBox(
        width: 30,
        height: 35,
        borderColor: const Color(0xFFB7BCC1),
        headerColor: AppColors.purple,
      ),
    );
  }
}

class _ClassicFrameThumbnail extends StatelessWidget {
  const _ClassicFrameThumbnail();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(border: Border.all(color: AppColors.gold)),
      child: _TreeSilhouette(
        selfBox: () => const _MockBox(
          width: 26,
          height: 76,
          borderColor: Colors.black87,
          shadow: true,
        ),
        fatherBox: () => const _MockBox(
          width: 26,
          height: 35,
          borderColor: Colors.black87,
          shadow: true,
        ),
        motherBox: () => const _MockBox(
          width: 26,
          height: 35,
          borderColor: Colors.black87,
          shadow: true,
        ),
      ),
    );
  }
}

class _ModernBadgeThumbnail extends StatelessWidget {
  const _ModernBadgeThumbnail();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: _TreeSilhouette(
        selfBox: () => _MockBox(
          width: 28,
          height: 76,
          radius: 8,
          borderColor: AppColors.border,
          headerColor: AppColors.lightBlue,
        ),
        fatherBox: () => _MockBox(
          width: 28,
          height: 35,
          radius: 8,
          borderColor: AppColors.border,
          headerColor: AppColors.lightYellow,
          cornerLabel: '♂',
        ),
        motherBox: () => _MockBox(
          width: 28,
          height: 35,
          radius: 8,
          borderColor: AppColors.border,
          headerColor: AppColors.lightYellow,
          cornerLabel: '♀',
        ),
      ),
    );
  }
}

class _MaroonLedgerThumbnail extends StatelessWidget {
  const _MaroonLedgerThumbnail();

  @override
  Widget build(BuildContext context) {
    return _TreeSilhouette(
      selfBox: () => _MockBox(
        width: 28,
        height: 76,
        radius: 8,
        fillColor: const Color(0xFFF3F3F3),
        borderColor: AppColors.maroon,
      ),
      fatherBox: () => _MockBox(
        width: 28,
        height: 35,
        radius: 8,
        fillColor: const Color(0xFFF3F3F3),
        borderColor: AppColors.maroon,
        cornerLabel: 'C',
        cornerLabelColor: AppColors.maroon,
      ),
      motherBox: () => _MockBox(
        width: 28,
        height: 35,
        radius: 8,
        fillColor: const Color(0xFFF3F3F3),
        borderColor: AppColors.maroon,
        cornerLabel: 'H',
        cornerLabelColor: AppColors.maroon,
      ),
    );
  }
}

class _OriginLedgerThumbnail extends StatelessWidget {
  const _OriginLedgerThumbnail();

  @override
  Widget build(BuildContext context) {
    return _TreeSilhouette(
      selfBox: () => const _MockBox(
        width: 28,
        height: 76,
        borderColor: AppColors.border,
      ),
      fatherBox: () => const _MockBox(
        width: 28,
        height: 35,
        borderColor: AppColors.border,
        cornerLabel: 'C',
      ),
      motherBox: () => const _MockBox(
        width: 28,
        height: 35,
        borderColor: AppColors.border,
        cornerLabel: 'H',
      ),
    );
  }
}
