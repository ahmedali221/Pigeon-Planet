import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_error_handler.dart';
import '../../../../core/widgets/file_source_sheet.dart';
import '../../model/pedigree_report_background.dart';
import '../../viewmodel/pedigree_certificate_cubit.dart';

/// Whole-page certificate background: pick (or replace / remove) an image and
/// set how strongly it prints. The image is uploaded and stored on the bird
/// as soon as it is picked; the opacity is kept with "Save", and "Cancel"
/// puts the opacity back to what it was. Returns true when the saved
/// background changed (new/removed image or saved opacity), so a caller that
/// shows a rendered certificate knows to render it again.
Future<bool> showPedigreeBackgroundSheet(
  BuildContext context, {
  required PedigreeCertificateCubit cubit,
}) async {
  final snapshot = cubit.state.styleValues[kPedigreeBackgroundOpacityKey];
  final before = cubit.state.background;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: const _PedigreeBackgroundSheet(),
    ),
  );
  var opacityChanged = false;
  if (saved == true) {
    opacityChanged =
        cubit.state.styleValues[kPedigreeBackgroundOpacityKey] != snapshot;
    final error = await cubit.saveBackgroundOpacity();
    if (error != null && context.mounted) {
      AppErrorHandler.showMessage(error, context: context);
    }
  } else {
    cubit.updateStyleValue(kPedigreeBackgroundOpacityKey, snapshot ?? '');
  }
  return opacityChanged || cubit.state.background != before;
}

class _PedigreeBackgroundSheet extends StatelessWidget {
  const _PedigreeBackgroundSheet();

  Future<void> _pick(BuildContext context) async {
    final cubit = context.read<PedigreeCertificateCubit>();
    final file = await FileSourceSheet.show(context);
    final path = file?.path;
    if (path == null || !context.mounted) return;
    final error = await cubit.uploadBackground(XFile(path));
    if (error != null && context.mounted) {
      AppErrorHandler.showMessage(error, context: context);
    }
  }

  Future<void> _remove(BuildContext context) async {
    final error = await context
        .read<PedigreeCertificateCubit>()
        .removeBackground();
    if (error != null && context.mounted) {
      AppErrorHandler.showMessage(error, context: context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: BlocBuilder<PedigreeCertificateCubit, PedigreeCertificateState>(
          buildWhen: (prev, next) =>
              prev.background != next.background ||
              prev.backgroundBusy != next.backgroundBusy ||
              prev.styleValues[kPedigreeBackgroundOpacityKey] !=
                  next.styleValues[kPedigreeBackgroundOpacityKey],
          builder: (context, state) {
            final hasImage = state.background.hasImage;
            final opacity =
                int.tryParse(
                  state.styleValues[kPedigreeBackgroundOpacityKey] ?? '',
                ) ??
                state.background.opacityPercent;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  localizedText(
                    ar: 'خلفية الشهادة',
                    en: 'Certificate background',
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                _Preview(
                  url: state.background.url,
                  opacity: opacity / 100,
                  busy: state.backgroundBusy,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: state.backgroundBusy
                            ? null
                            : () => _pick(context),
                        icon: const Icon(Icons.image_outlined, size: 18),
                        label: Text(
                          hasImage
                              ? localizedText(
                                  ar: 'تغيير الصورة',
                                  en: 'Change image',
                                )
                              : localizedText(
                                  ar: 'اختيار صورة',
                                  en: 'Choose image',
                                ),
                        ),
                      ),
                    ),
                    if (hasImage) ...[
                      const SizedBox(width: 10),
                      TextButton.icon(
                        onPressed: state.backgroundBusy
                            ? null
                            : () => _remove(context),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                        ),
                        label: Text(localizedText(ar: 'إزالة', en: 'Remove')),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.error,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      localizedText(ar: 'الشفافية', en: 'Opacity'),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        value: opacity.clamp(0, 100).toDouble(),
                        min: 0,
                        max: 100,
                        divisions: 20,
                        label: '$opacity%',
                        onChanged: hasImage
                            ? (v) => context
                                  .read<PedigreeCertificateCubit>()
                                  .updateStyleValue(
                                    kPedigreeBackgroundOpacityKey,
                                    v.round().toString(),
                                  )
                            : null,
                      ),
                    ),
                    SizedBox(
                      width: 38,
                      child: Text(
                        hasImage ? '$opacity%' : '—',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  localizedText(
                    ar: 'تُحفظ الصورة فور اختيارها. تظهر خلف مربعات الشهادة.',
                    en:
                        'The image is stored as soon as you pick it. '
                        'It prints behind the certificate boxes.',
                  ),
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(localizedText(ar: 'إلغاء', en: 'Cancel')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: state.backgroundBusy
                            ? null
                            : () => Navigator.pop(context, true),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          localizedText(
                            ar: 'حفظ التغييرات',
                            en: 'Save changes',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  final String? url;
  final double opacity;
  final bool busy;

  const _Preview({
    required this.url,
    required this.opacity,
    required this.busy,
  });

  @override
  Widget build(BuildContext context) {
    final image = url;
    return AspectRatio(
      aspectRatio: 2.4,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (image != null && image.isNotEmpty)
              Opacity(
                opacity: opacity.clamp(0.0, 1.0),
                child: Image.network(
                  image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const _Empty(),
                ),
              )
            else
              const _Empty(),
            if (busy)
              const ColoredBox(
                color: Color(0x66FFFFFF),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.wallpaper_rounded,
            color: AppColors.textHint,
            size: 30,
          ),
          const SizedBox(height: 4),
          Text(
            localizedText(ar: 'لا توجد خلفية', en: 'No background'),
            style: const TextStyle(color: AppColors.textHint, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}
