import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/file_source_sheet.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

/// Required bird photo picker used on the add/edit bird form. Shows the
/// locally picked file, falling back to the existing network photo when
/// editing, or an empty placeholder prompting the user to add one.
class PedigreePhotoField extends StatelessWidget {
  final String? localPath;
  final String existingUrl;
  final ValueChanged<String> onPicked;

  const PedigreePhotoField({
    super.key,
    required this.localPath,
    required this.existingUrl,
    required this.onPicked,
  });

  Future<void> _pick(BuildContext context) async {
    final file = await FileSourceSheet.show(context);
    final path = file?.path;
    if (path != null) onPicked(path);
  }

  @override
  Widget build(BuildContext context) {
    final hasLocal = localPath != null && localPath!.isNotEmpty;
    final hasExisting = existingUrl.isNotEmpty;
    final hasImage = hasLocal || hasExisting;

    return InkWell(
      onTap: () => _pick(context),
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          Container(
            height: 160,
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.inputBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasImage ? AppColors.border : AppColors.error,
              ),
            ),
            child: hasLocal
                ? Image.file(File(localPath!), fit: BoxFit.cover)
                : hasExisting
                ? Image.network(
                    existingUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const _PhotoPlaceholder(),
                  )
                : const _PhotoPlaceholder(),
          ),
          if (hasImage)
            PositionedDirectional(
              bottom: 8,
              end: 8,
              child: Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.white,
                  size: 15,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.add_a_photo_outlined,
            color: AppColors.textSecondary,
            size: 32,
          ),
          SizedBox(height: 8),
          Text(
            l.migratedText155,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
