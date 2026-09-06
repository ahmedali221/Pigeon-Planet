import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../constants/app_colors.dart';

/// A swipe-to-scroll wheel time picker.
///
/// Deliberately avoids Flutter's Material [showTimePicker]: its keyboard
/// entry mode (and the toggle that reaches it from the dial) auto-focuses
/// a text field, and on devices where the resulting keyboard resize leaves
/// too little height, Flutter's own TimePickerDialog throws a
/// non-normalized BoxConstraints assertion that leaves the dialog frozen.
/// A scroll wheel never opens a keyboard, so that failure mode can't
/// happen — it's also a more familiar, thumb-friendly interaction for our
/// users than tapping a clock face.
class PpTimePicker {
  static Future<TimeOfDay?> show(
    BuildContext context, {
    required DateTime initialTime,
  }) {
    return showModalBottomSheet<TimeOfDay>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _PpTimePickerSheet(initialTime: initialTime),
    );
  }
}

class _PpTimePickerSheet extends StatefulWidget {
  final DateTime initialTime;

  const _PpTimePickerSheet({required this.initialTime});

  @override
  State<_PpTimePickerSheet> createState() => _PpTimePickerSheetState();
}

class _PpTimePickerSheetState extends State<_PpTimePickerSheet> {
  late DateTime _selected = widget.initialTime;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
            child: Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    l.cancel,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.pop(
                    context,
                    TimeOfDay.fromDateTime(_selected),
                  ),
                  child: Text(
                    l.confirm,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 216,
            child: CupertinoTheme(
              data: const CupertinoThemeData(brightness: Brightness.light),
              child: MediaQuery(
                // Clamp text scale so an oversized system font can't blow
                // out the wheel's fixed per-row height.
                data: MediaQuery.of(context).copyWith(
                  textScaler: MediaQuery.textScalerOf(
                    context,
                  ).clamp(maxScaleFactor: 1.2),
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  initialDateTime: widget.initialTime,
                  use24hFormat: false,
                  onDateTimeChanged: (dt) => _selected = dt,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
