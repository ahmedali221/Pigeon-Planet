import 'package:flutter/material.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

import '../../../../core/constants/app_colors.dart';
import '../../model/pedigree_text_cleaner.dart';

/// One tap removes empty lines and extra spaces from [controller]'s text.
/// Disabled while the text is already clean.
class PedigreeCleanTextButton extends StatelessWidget {
  final TextEditingController controller;

  const PedigreeCleanTextButton({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final dirty = cleanPedigreeText(value.text) != value.text;
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: dirty
                ? () {
                    final cleaned = cleanPedigreeText(controller.text);
                    controller.value = TextEditingValue(
                      text: cleaned,
                      selection: TextSelection.collapsed(
                        offset: cleaned.length,
                      ),
                    );
                  }
                : null,
            icon: const Icon(Icons.cleaning_services_rounded, size: 18),
            label: Text(
              localizedText(ar: 'تنظيف المسافات', en: 'Clean spaces'),
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              visualDensity: VisualDensity.compact,
            ),
          ),
        );
      },
    );
  }
}
