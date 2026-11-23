import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../core/di/injection.dart';
import '../../model/pigeon_model.dart';
import '../../viewmodel/pigeon_id_bloc.dart';
import '../../../support/view/widgets/support_lock_dialog.dart';
import 'pigeon_id_form_page.dart';


import '../../../../l10n/app_localizations.dart';
class PigeonIdCardPage extends StatelessWidget {
  const PigeonIdCardPage({super.key});

  void _confirmDelete(BuildContext context, int id) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(AppLocalizations.of(context).deleteBirdTitle),
        content: Text(AppLocalizations.of(context).deleteBirdConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              context
                  .read<PigeonIdBloc>()
                  .add(PigeonIdDeleteRequested(id));
            },
            child: Text(AppLocalizations.of(context).delete,
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PigeonIdBloc, PigeonIdState>(
      listenWhen: (prev, curr) =>
          curr.status == PigeonIdStatus.deleted ||
          curr.status == PigeonIdStatus.deleteBlocked ||
          (curr.status == PigeonIdStatus.published &&
              prev.status == PigeonIdStatus.publishing) ||
          (curr.status == PigeonIdStatus.error &&
              (prev.status == PigeonIdStatus.deleting ||
                  prev.status == PigeonIdStatus.publishing)),
      listener: (context, state) {
        if (state.status == PigeonIdStatus.published) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text(AppLocalizations.of(context).birdPublishedInMarket),
              backgroundColor: AppColors.success,
            ),
          );
          int count = 0;
          Navigator.popUntil(context, (_) => ++count > 3);
        } else if (state.status == PigeonIdStatus.deleted) {
          int count = 0;
          Navigator.popUntil(context, (_) => ++count > 3);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).birdDeletedSuccess),
              backgroundColor: AppColors.success,
            ),
          );
        } else if (state.status == PigeonIdStatus.deleteBlocked) {
          showSupportLockDialog(
            context,
            message: state.errorMessage ??
                AppLocalizations.of(context).birdDeleteLockedNote,
          );
        } else if (state.status == PigeonIdStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? AppLocalizations.of(context).delete2),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final genderColor = state.gender == PigeonGender.female
            ? AppColors.red
            : state.gender == PigeonGender.unspecified
                ? AppColors.textSecondary
                : AppColors.blue;
        final genderLabel = state.gender.label;

        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            title: AppLocalizations.of(context).digitalId,
            actions: [
              if (state.savedBird != null) ...[
                IconButton(
                  icon: const Icon(Icons.edit_rounded),
                  tooltip: AppLocalizations.of(context).edit,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider(
                          create: (_) => sl<PigeonIdBloc>(),
                          child: PigeonIdFormPage(
                              initialPigeon: state.savedBird),
                        ),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: state.status == PigeonIdStatus.deleting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.delete_rounded),
                  tooltip: AppLocalizations.of(context).delete,
                  onPressed: state.status == PigeonIdStatus.deleting ||
                          state.savedBird?.id == null
                      ? null
                      : () => _confirmDelete(
                          context, state.savedBird!.id!),
                ),
              ],
              // IconButton(
              //   icon: const Icon(Icons.share_rounded),
              //   onPressed: () {
              //     ScaffoldMessenger.of(context).showSnackBar(
              //       SnackBar(
              //           content: Text(AppLocalizations.of(context).shareFeatureComingSoon)),
              //     );
              //   },
              // ),
            ],
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                // ── ID Card ──────────────────────────────────────────────
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Card header
                      Container(
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primary,
                              AppColors.primaryDark,
                            ],
                          ),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                          ),
                        ),
                        child: Row(
                          children: [
                            // Logo / title — rightmost in RTL
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(context).appName,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  AppLocalizations.of(context).migratedText159,
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            ),
                            Spacer(),
                            // Gender badge — leftmost in RTL
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                genderLabel,
                                style: TextStyle(
                                  color: genderColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Card body
                      Padding(
                        padding: EdgeInsets.all(20),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Info — rightmost in RTL
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _InfoRow(
                                    icon: Icons.tag_rounded,
                                    label: AppLocalizations.of(context).ringNumber,
                                    value: state.ringNumber,
                                    valueColor: AppColors.primary,
                                    bold: true,
                                  ),
                                  SizedBox(height: 12),
                                  _InfoRow(
                                    icon: Icons.verified_rounded,
                                    label: AppLocalizations.of(context).alhala,
                                    value: AppLocalizations.of(context).mwthq,
                                    valueColor: AppColors.success,
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(width: 16),

                            // QR code — leftmost in RTL
                            Column(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: genderColor, width: 2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: QrImageView(
                                    data: state.savedBird?.qrPayloadUrl ?? state.qrData ?? state.ringNumber,
                                    version: QrVersions.auto,
                                    size: 100,
                                    eyeStyle: QrEyeStyle(
                                      eyeShape: QrEyeShape.square,
                                      color: AppColors.primary,
                                    ),
                                    dataModuleStyle: QrDataModuleStyle(
                                      dataModuleShape:
                                          QrDataModuleShape.square,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  AppLocalizations.of(context).migratedText160,
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Photo strip
                      if (state.photoPaths.isNotEmpty)
                        _PhotoStrip(paths: state.photoPaths),

                      // Race results
                      if (state.raceResults.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Divider(),
                              SizedBox(height: 8),
                              Text(
                                AppLocalizations.of(context).raceResults,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 8),
                              ...state.raceResults.map(
                                (r) => Padding(
                                  padding: EdgeInsets.only(bottom: 4),
                                  child: Row(
                                    children: [
                                      Icon(Icons.emoji_events_rounded,
                                          size: 14,
                                          color: AppColors.orange),
                                      SizedBox(width: 6),
                                      Expanded(
                                        child: Text(r,
                                            style: TextStyle(
                                                fontSize: 13,
                                                color:
                                                    AppColors.textPrimary)),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Card footer
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.pageBackground,
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(20),
                            bottomRight: Radius.circular(20),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.lock_rounded,
                                size: 12, color: AppColors.textHint),
                            SizedBox(width: 4),
                            Text(
                              AppLocalizations.of(context).migratedText161,
                              style: TextStyle(
                                  fontSize: 10, color: AppColors.textHint),
                            ),
                            Spacer(),
                            Text(
                              '© ${DateTime.now().year}',
                              style: TextStyle(
                                  fontSize: 10, color: AppColors.textHint),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 24),

                // ── Action buttons ────────────────────────────────────────
                Row(
                  children: [
                    // Expanded(
                    //   child: OutlinedButton.icon(
                    //     onPressed: () {
                    //       ScaffoldMessenger.of(context).showSnackBar(
                    //         SnackBar(
                    //             content:
                    //                 Text(AppLocalizations.of(context).printFeatureComingSoon)),
                    //       );
                    //     },
                    //     icon: Icon(Icons.print_rounded,
                    //         color: AppColors.primary),
                    //     label: Text(AppLocalizations.of(context).printBtn,
                    //         style: TextStyle(color: AppColors.primary)),
                    //     style: OutlinedButton.styleFrom(
                    //       side: BorderSide(color: AppColors.primary),
                    //       padding: EdgeInsets.symmetric(vertical: 14),
                    //       shape: RoundedRectangleBorder(
                    //           borderRadius: BorderRadius.circular(12)),
                    //     ),
                    //   ),
                    // ),
                    // SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: state.savedBird?.id == null ||
                                state.savedBird!.isMarketListed ||
                                state.status == PigeonIdStatus.publishing
                            ? null
                            : () => context
                                .read<PigeonIdBloc>()
                                .add(const PigeonIdPublishRequested()),
                        icon: state.status == PigeonIdStatus.publishing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : Icon(
                                state.savedBird?.isMarketListed == true
                                    ? Icons.check_circle_rounded
                                    : Icons.publish_rounded,
                                color: Colors.white),
                        label: Text(
                            state.savedBird?.isMarketListed == true
                                ? AppLocalizations.of(context)
                                    .birdListedInMarket
                                : AppLocalizations.of(context).publishPigeon,
                            style: TextStyle(color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          disabledBackgroundColor:
                              state.savedBird?.isMarketListed == true
                                  ? AppColors.success
                                  : AppColors.primary,
                          padding: EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 16),

                // ── Back to birds ─────────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: () {
                      int count = 0;
                      Navigator.popUntil(context, (_) => ++count > 3);
                    },
                    icon: Icon(Icons.chevron_right_rounded,
                        color: AppColors.primary),
                    label: Text(
                      AppLocalizations.of(context).migratedText162,
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        side: BorderSide(
                            color: AppColors.primary.withValues(alpha: 0.3)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 11, color: AppColors.textSecondary)),
        SizedBox(height: 2),
        Row(
          children: [
            Icon(icon, size: 14, color: valueColor ?? AppColors.textHint),
            SizedBox(width: 4),
            Flexible(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight:
                      bold ? FontWeight.bold : FontWeight.w500,
                  color: valueColor ?? AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _PhotoStrip extends StatelessWidget {
  final List<String> paths;
  const _PhotoStrip({required this.paths});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(),
          SizedBox(height: 8),
          Text(
            l.migratedText165,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary),
          ),
          SizedBox(height: 8),
          SizedBox(
            height: 72,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: paths.length,
              separatorBuilder: (_, _) => SizedBox(width: 8),
              itemBuilder: (_, i) => ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: paths[i].startsWith('http')
                    ? Image.network(
                        paths[i],
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                      )
                    : Image.file(
                        File(paths[i]),
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
