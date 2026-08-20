import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../model/pedigree_card_style_fields.dart';
import '../../model/pedigree_style_parameter.dart';
import '../../viewmodel/pedigree_certificate_cubit.dart';
import 'pedigree_style_color_picker.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// Opens a bottom sheet scoped to exactly one tree card's stylable parts
/// (ring/name/description) — reached from that card's own palette icon
/// during certificate review, so the user picks colors for a specific bird
/// they can see in context rather than an abstract field-name list. Colors
/// apply live via [cubit] as soon as each is picked (no separate "confirm"
/// step beyond that), which is what makes the card re-skin immediately.
Future<void> showPedigreeCardStyleSheet(
  BuildContext context, {
  required PedigreeCertificateCubit cubit,
  required String position,
  required String cardTitle,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => BlocProvider.value(
      value: cubit,
      child: _PedigreeCardStyleSheet(position: position, cardTitle: cardTitle),
    ),
  );
}

class _PedigreeCardStyleSheet extends StatelessWidget {
  final String position;
  final String cardTitle;

  const _PedigreeCardStyleSheet({required this.position, required this.cardTitle});

  String _roleLabel(PedigreeStyleRole role) {
    switch (role) {
      case PedigreeStyleRole.textColor:
        return localizedText(ar: 'لون النص', en: 'Text color');
      case PedigreeStyleRole.backColor:
        return localizedText(ar: 'لون الخلفية', en: 'Background color');
      case PedigreeStyleRole.boxBackColor:
        return localizedText(ar: 'خلفية الصندوق', en: 'Box background');
      case PedigreeStyleRole.borderColor:
        return localizedText(ar: 'لون الحدود', en: 'Border color');
      case PedigreeStyleRole.boxShape:
        return localizedText(ar: 'شكل الصندوق', en: 'Box shape');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                localizedText(ar: 'تخصيص ألوان: $cardTitle', en: 'Style: $cardTitle'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                localizedText(
                  ar: 'اختياري — اترك أي لون كما هو ليستخدم النمط الافتراضي.',
                  en: "Optional — leave any color untouched for the template's default.",
                ),
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              BlocBuilder<PedigreeCertificateCubit, PedigreeCertificateState>(
                builder: (context, state) {
                  if (state.styleCatalogLoading) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final parts = resolveCardStyleParts(
                    position: position,
                    catalog: state.styleCatalog,
                    ringLabel: localizedText(ar: 'رقم الحلقة', en: 'Ring number'),
                    nameLabel: localizedText(ar: 'الاسم', en: 'Name'),
                    descriptionLabel: localizedText(ar: 'الوصف', en: 'Description'),
                  );
                  if (parts.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        localizedText(
                          ar: 'لا توجد خيارات ألوان متاحة لهذا الطائر في هذا القالب.',
                          en: 'No customizable colors for this bird in this template.',
                        ),
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final part in parts) ...[
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            part.label,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        for (final role in [
                          PedigreeStyleRole.textColor,
                          PedigreeStyleRole.backColor,
                          PedigreeStyleRole.boxBackColor,
                          PedigreeStyleRole.borderColor,
                        ])
                          if (part.field.keyFor(role) != null)
                            PedigreeStyleColorSwatchButton(
                              label: _roleLabel(role),
                              value: state.styleValues[part.field.keyFor(role)],
                              onChanged: (hex) => context
                                  .read<PedigreeCertificateCubit>()
                                  .updateStyleValue(part.field.keyFor(role)!, hex),
                            ),
                        const Divider(height: 20),
                      ],
                    ],
                  );
                },
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(l.close),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
