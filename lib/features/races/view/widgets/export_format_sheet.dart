import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

enum ExportFormat { image, pdf }

/// Bottom sheet letting the user pick which format to export as before the
/// native save/share dialog runs — shared by the single-result download
/// (races_page.dart) and the bulk "download selected" action.
Future<ExportFormat?> showExportFormatSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<ExportFormat>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                l10n.chooseExportFormat,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          ListTile(
            leading: Icon(Icons.image_rounded, color: AppColors.primary),
            title: Text(l10n.tnzylKswra),
            onTap: () => Navigator.pop(sheetContext, ExportFormat.image),
          ),
          ListTile(
            leading: Icon(
              Icons.picture_as_pdf_rounded,
              color: AppColors.primary,
            ),
            title: Text(l10n.exportAsPdf),
            onTap: () => Navigator.pop(sheetContext, ExportFormat.pdf),
          ),
        ],
      ),
    ),
  );
}
