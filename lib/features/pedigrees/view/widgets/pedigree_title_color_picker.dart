import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// Opens [TitleColorDialog] and returns the chosen color, or null if the
/// user dismissed it without picking one.
Future<Color?> pickPedigreeTitleColor(BuildContext context, Color current) {
  return showDialog<Color>(
    context: context,
    builder: (_) => TitleColorDialog(current: current),
  );
}

class TitleColorDialog extends StatefulWidget {
  final Color current;

  const TitleColorDialog({super.key, required this.current});

  @override
  State<TitleColorDialog> createState() => _TitleColorDialogState();
}

class _TitleColorDialogState extends State<TitleColorDialog> {
  late Color _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.current;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        localizedText(ar: 'اختر لون العنوان', en: 'Choose title color'),
      ),
      content: SizedBox(
        width: 280,
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1,
          ),
          itemCount: AppColors.pedigreeTitleColorPresets.length,
          itemBuilder: (context, index) {
            final color = AppColors.pedigreeTitleColorPresets[index];
            final isSelected = color.toARGB32() == _selected.toARGB32();
            return GestureDetector(
              onTap: () => setState(() => _selected = color),
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.textPrimary
                        : AppColors.border,
                    width: isSelected ? 3 : 1,
                  ),
                ),
                child: isSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 18)
                    : null,
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppLocalizations.of(context).cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _selected),
          child: Text(AppLocalizations.of(context).save),
        ),
      ],
    );
  }
}
