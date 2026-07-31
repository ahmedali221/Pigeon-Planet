import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
import '../../model/backup_snapshot_model.dart';
import '../../viewmodel/backups_bloc.dart';
import '../../viewmodel/backups_event.dart';
import '../../viewmodel/backups_state.dart';

/// Cloud-backup snapshots list, gated behind the `cloud_backup` add-on on
/// the active subscription (enforced server-side; this page is only
/// reachable from `MySubscriptionPage` when that add-on is active).
class BackupsPage extends StatelessWidget {
  const BackupsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BackupsBloc(datasource: sl())..add(BackupsLoadRequested()),
      child: const _BackupsView(),
    );
  }
}

class _BackupsView extends StatelessWidget {
  const _BackupsView();

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontSize: 14)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _openFile(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!context.mounted || launched) return;
    _showSnackBar(
      context,
      localizedText(ar: 'تعذر فتح الملف', en: 'Unable to open the file'),
      AppColors.error,
    );
  }

  String _formatSize(int? bytes) {
    if (bytes == null || bytes <= 0) return '';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    return '${(kb / 1024).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocConsumer<BackupsBloc, BackupsState>(
      listenWhen: (prev, curr) =>
          curr.createError != null && curr.createError != prev.createError,
      listener: (context, state) {
        if (state.createError != null) {
          _showSnackBar(context, state.createError!, AppColors.error);
        }
      },
      builder: (context, state) {
        final bloc = context.read<BackupsBloc>();
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.textPrimary,
            elevation: 0.5,
            showCartAction: false,
            titleWidget: Text(
              localizedText(ar: 'النسخ الاحتياطية', en: 'My Backups'),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: AppColors.textPrimary,
                  size: 22,
                ),
                onPressed: state.status == BackupsStatus.loading
                    ? null
                    : () => bloc.add(BackupsLoadRequested()),
              ),
            ],
          ),
          body: switch (state.status) {
            BackupsStatus.loading || BackupsStatus.initial => const Center(
              child: CircularProgressIndicator(),
            ),
            BackupsStatus.error => Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 56,
                      color: AppColors.textHint,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.errorMessage ?? l.errorOccurred8,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => bloc.add(BackupsLoadRequested()),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(l.retry),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _ => RefreshIndicator(
              onRefresh: () async => bloc.add(BackupsLoadRequested()),
              child: state.backups.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(32),
                      children: [
                        const SizedBox(height: 60),
                        const Icon(
                          Icons.cloud_outlined,
                          size: 44,
                          color: AppColors.textHint,
                        ),
                        const SizedBox(height: 12),
                        Center(
                          child: Text(
                            localizedText(
                              ar: 'لا توجد نسخ احتياطية بعد',
                              en: 'No backups yet',
                            ),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      itemCount: state.backups.length,
                      itemBuilder: (context, index) {
                        final backup = state.backups[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _BackupTile(
                            backup: backup,
                            sizeLabel: _formatSize(backup.fileSizeBytes),
                            onTap: backup.isReady && backup.fileUrl != null
                                ? () => _openFile(context, backup.fileUrl!)
                                : null,
                          ),
                        );
                      },
                    ),
            ),
          },
          floatingActionButton: FloatingActionButton.extended(
            onPressed: state.creating
                ? null
                : () => bloc.add(BackupCreateRequested()),
            backgroundColor: AppColors.primary,
            icon: state.creating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.add_rounded, color: Colors.white),
            label: Text(
              localizedText(ar: 'إنشاء نسخة احتياطية', en: 'Create Backup Now'),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }
}

class _BackupTile extends StatelessWidget {
  final BackupSnapshotModel backup;
  final String sizeLabel;
  final VoidCallback? onTap;

  const _BackupTile({
    required this.backup,
    required this.sizeLabel,
    required this.onTap,
  });

  ({Color color, Color light, IconData icon, String label}) _statusStyle() {
    if (backup.isReady) {
      return (
        color: AppColors.success,
        light: AppColors.success.withValues(alpha: 0.1),
        icon: Icons.check_circle_rounded,
        label: localizedText(ar: 'جاهزة', en: 'Ready'),
      );
    }
    if (backup.isFailed) {
      return (
        color: AppColors.error,
        light: AppColors.error.withValues(alpha: 0.1),
        icon: Icons.error_rounded,
        label: localizedText(ar: 'فشلت', en: 'Failed'),
      );
    }
    if (backup.isProcessing) {
      return (
        color: AppColors.blue,
        light: AppColors.blueLight,
        icon: Icons.autorenew_rounded,
        label: localizedText(ar: 'قيد المعالجة', en: 'Processing'),
      );
    }
    return (
      color: AppColors.orange,
      light: AppColors.orangeLight,
      icon: Icons.hourglass_top_rounded,
      label: localizedText(ar: 'قيد الانتظار', en: 'Pending'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = _statusStyle();
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: style.light,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(style.icon, color: style.color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        style.label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: style.color,
                        ),
                      ),
                      if (backup.requestedAt != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          '${backup.requestedAt!.year}-${backup.requestedAt!.month.toString().padLeft(2, '0')}-${backup.requestedAt!.day.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    localizedText(
                      ar:
                          '${backup.birdCount} طائر • ${backup.documentCount} مستند'
                          '${sizeLabel.isNotEmpty ? ' • $sizeLabel' : ''}',
                      en:
                          '${backup.birdCount} birds • ${backup.documentCount} documents'
                          '${sizeLabel.isNotEmpty ? ' • $sizeLabel' : ''}',
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (backup.isFailed && backup.errorMessage != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      backup.errorMessage!,
                      style: const TextStyle(fontSize: 11, color: AppColors.error),
                    ),
                  ],
                ],
              ),
            ),
            if (backup.isReady)
              const Icon(
                Icons.chevron_left_rounded,
                color: AppColors.textHint,
              ),
          ],
        ),
      ),
    );
  }
}
