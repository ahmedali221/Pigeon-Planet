import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/utils/file_bytes_exporter.dart';
import '../../../../../core/utils/repaint_boundary_exporter.dart';
import '../../../../../core/widgets/ppw_app_bar.dart';
import '../../model/race_model.dart';
import '../../model/race_results_pdf_builder.dart';
import '../../model/races_repository.dart';
import '../../viewmodel/races_bloc.dart';
import '../widgets/race_results_export_view.dart';
import '../widgets/race_results_table.dart';
import 'race_results_pdf_preview_page.dart';

import '../../../../l10n/app_localizations.dart';

class RaceDetailPage extends StatefulWidget {
  final int raceId;

  const RaceDetailPage({super.key, required this.raceId});

  @override
  State<RaceDetailPage> createState() => _RaceDetailPageState();
}

enum _ExportScope { topTen, all }

class _RaceDetailPageState extends State<RaceDetailPage> {
  final _repaintKey = GlobalKey();
  bool _saving = false;
  bool _sharing = false;
  bool _pdfBusy = false;
  // Swaps the captured RepaintBoundary subtree to RaceResultsExportView for
  // one frame — the image export renders that dedicated export layout
  // (matches the PDF) instead of a screenshot of the normal browsing page.
  bool _exportSnapshot = false;

  @override
  void initState() {
    super.initState();
    context.read<RacesBloc>().add(RaceDetailRequested(widget.raceId));
  }

  Future<Uint8List?> _captureOrShowError() async {
    setState(() => _exportSnapshot = true);
    await WidgetsBinding.instance.endOfFrame;
    final bytes = await RepaintBoundaryExporter.capture(_repaintKey);
    if (mounted) setState(() => _exportSnapshot = false);
    if (bytes == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).migratedText199)),
      );
    }
    return bytes;
  }

  Future<void> _exportAsImage() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final bytes = await _captureOrShowError();
      if (bytes == null || !mounted) return;

      final saved = await FileBytesExporter.saveAs(
        bytes,
        suggestedFileName: 'race_${widget.raceId}_${DateTime.now().millisecondsSinceEpoch}',
        extension: 'png',
      );

      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(saved ? l10n.saveSuccess : l10n.saveCancelled),
          backgroundColor: saved ? Colors.green : null,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _shareAsImage() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final bytes = await _captureOrShowError();
      if (bytes == null || !mounted) return;

      await RepaintBoundaryExporter.share(
        bytes,
        fileName: 'race_${widget.raceId}',
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).migratedText199)),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  // Results shown on screen are paginated (loaded incrementally as the user
  // scrolls) — a PDF export must include the full result set regardless of
  // how much has been loaded into view so far.
  Future<List<RaceResultModel>> _fetchAllResults() async {
    final repository = sl<RacesRepository>();
    final all = <RaceResultModel>[];
    var page = 1;
    while (true) {
      final result = await repository.getRaceResults(
        widget.raceId,
        page: page,
      );
      var hasMore = false;
      result.fold((_) => hasMore = false, (p) {
        all.addAll(p.results);
        hasMore = p.hasMore;
      });
      if (!hasMore) break;
      page++;
    }
    return all;
  }

  // Generation always lands on a preview page before anything is saved or
  // shared — the user reviews the rendered PDF first, then picks save/share
  // from there, instead of committing to a file blind.
  Future<void> _generatePdfAndPreview(_ExportScope scope) async {
    if (_pdfBusy) return;
    final race = context.read<RacesBloc>().state.selectedRace;
    if (race == null) return;
    setState(() => _pdfBusy = true);
    try {
      final allResults = await _fetchAllResults();
      final results = scope == _ExportScope.topTen
          ? allResults.take(10).toList()
          : allResults;
      final bytes = await RaceResultsPdfBuilder.build(
        race: race,
        results: results,
        generatedAt: DateTime.now(),
      );
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RaceResultsPdfPreviewPage(
            bytes: bytes,
            fileName: 'race_${widget.raceId}_${DateTime.now().millisecondsSinceEpoch}',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
      );
    } finally {
      if (mounted) setState(() => _pdfBusy = false);
    }
  }

  Future<void> _showExportScopeSheet() async {
    final l10n = AppLocalizations.of(context);
    final scope = await showModalBottomSheet<_ExportScope>(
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
                  l10n.chooseExportScope,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.emoji_events_rounded, color: AppColors.primary),
              title: Text(l10n.exportScopeTopTen),
              onTap: () => Navigator.pop(sheetContext, _ExportScope.topTen),
            ),
            ListTile(
              leading: Icon(Icons.table_rows_rounded, color: AppColors.primary),
              title: Text(l10n.exportScopeCurrentTable),
              onTap: () => Navigator.pop(sheetContext, _ExportScope.all),
            ),
          ],
        ),
      ),
    );
    if (scope == null || !mounted) return;
    await _generatePdfAndPreview(scope);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: AppLocalizations.of(context).racingType4,
      ),
      floatingActionButton: BlocBuilder<RacesBloc, RacesState>(
        buildWhen: (p, n) => p.detailStatus != n.detailStatus,
        builder: (context, state) {
          if (state.detailStatus != RacesDetailStatus.loaded) {
            return SizedBox.shrink();
          }
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton(
                heroTag: 'race_detail_pdf',
                onPressed: _pdfBusy ? null : _showExportScopeSheet,
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                child: _pdfBusy
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(Icons.picture_as_pdf_rounded),
              ),
              SizedBox(width: 12),
              FloatingActionButton(
                heroTag: 'race_detail_share',
                onPressed: _sharing ? null : _shareAsImage,
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                child: _sharing
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(Icons.share_rounded),
              ),
              SizedBox(width: 12),
              FloatingActionButton.extended(
                heroTag: 'race_detail_save',
                onPressed: _saving ? null : _exportAsImage,
                icon: _saving
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(Icons.download_rounded),
                label: Text(_saving ? AppLocalizations.of(context).save3 : AppLocalizations.of(context).tnzylKswra),
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ],
          );
        },
      ),
      body: BlocBuilder<RacesBloc, RacesState>(
        builder: (context, state) {
          if (state.detailStatus == RacesDetailStatus.loading) {
            return Center(child: CircularProgressIndicator());
          }
          if (state.detailStatus == RacesDetailStatus.error) {
            return _ErrorBody(
              message: state.detailErrorMessage ??
                  AppLocalizations.of(context).loading9,
              onRetry: () => context
                  .read<RacesBloc>()
                  .add(RaceDetailRequested(widget.raceId)),
            );
          }
          final race = state.selectedRace;
          if (race == null) {
            return Center(child: CircularProgressIndicator());
          }
          return RepaintBoundary(
            key: _repaintKey,
            child: _exportSnapshot
                ? RaceResultsExportView(
                    race: race,
                    results: state.detailResults,
                    generatedAt: DateTime.now(),
                  )
                : _RaceDetailBody(race: race, state: state),
          );
        },
      ),
    );
  }
}

class _RaceDetailBody extends StatelessWidget {
  final RaceModel race;
  final RacesState state;

  const _RaceDetailBody({
    required this.race,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _RaceInfoCard(race: race),
          SizedBox(height: 20),
          Text(
            l.racingType12,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 12),
          if (state.detailResults.isEmpty)
            _EmptyResults()
          else ...[
            RaceResultsTable(
              results: state.detailResults,
              raceType: race.raceType,
            ),
            if (state.detailResultsHasMore || state.detailResultsLoadingMore)
              _LoadMoreButton(
                loading: state.detailResultsLoadingMore,
                onTap: () => context
                    .read<RacesBloc>()
                    .add(RaceDetailResultsLoadMoreRequested(race.id)),
              ),
          ],
          SizedBox(height: 80), // space for FAB
        ],
      ),
    );
  }
}

class _RaceInfoCard extends StatelessWidget {
  final RaceModel race;

  const _RaceInfoCard({required this.race});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${race.seasonYear}',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  race.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 14),
          _DetailRow(
              icon: Icons.location_on_rounded,
              label: AppLocalizations.of(context).station,
              value: race.stationName),
          _DetailRow(
              icon: Icons.flutter_dash_rounded,
              label: AppLocalizations.of(context).addAltywr,
              value: '${race.totalBirds}'),
          _DetailRow(
              icon: Icons.group_rounded,
              label: AppLocalizations.of(context).addAlmtsabqyn,
              value: '${race.competitorsCount}'),
          if (race.plannedDistanceKm != null)
            _DetailRow(
              icon: Icons.straighten_rounded,
              label: AppLocalizations.of(context).almsafaAlmkhtta,
              value: AppLocalizations.of(
                context,
              ).distanceInKm(race.plannedDistanceKm!.toStringAsFixed(3)),
            ),
          if (race.weatherCondition.isNotEmpty)
            _DetailRow(
              icon: Icons.wb_sunny_rounded,
              label: AppLocalizations.of(context).halaAltqs,
              value: race.weatherCondition,
            ),
          if (race.notes.isNotEmpty)
            _DetailRow(
                icon: Icons.notes_rounded,
                label: AppLocalizations.of(context).no21,
                value: race.notes),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.list_alt_rounded, size: 48, color: Colors.grey.shade300),
            SizedBox(height: 12),
            Text(
              l.migratedText200,
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadMoreButton extends StatelessWidget {
  final bool loading;
  final VoidCallback onTap;

  const _LoadMoreButton({required this.loading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 12),
      child: Center(
        child: loading
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : OutlinedButton.icon(
                onPressed: onTap,
                icon: Icon(Icons.expand_more_rounded, size: 18),
                label: Text(AppLocalizations.of(context).loadMore),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: BorderSide(color: AppColors.primary),
                ),
              ),
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBody({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded,
                size: 48, color: Colors.redAccent),
            SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white),
              child: Text(AppLocalizations.of(context).retry),
            ),
          ],
        ),
      ),
    );
  }
}
