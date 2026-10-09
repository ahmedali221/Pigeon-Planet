import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/locale/localized_text.dart';
import '../../model/race_model.dart';

/// Exported-image counterpart of [RaceResultsPdfBuilder] — same green page,
/// darker-green column header, zebra-striped rows and small borderless rank
/// badges, so the PNG share/download and the PDF read as the same document.
/// Rendered off the normal browsing UI (which keeps its own look) and only
/// swapped in for the single frame [RepaintBoundaryExporter] captures.
class RaceResultsExportView extends StatelessWidget {
  const RaceResultsExportView({
    super.key,
    required this.race,
    required this.results,
    required this.generatedAt,
  });

  final RaceModel race;
  final List<RaceResultModel> results;
  final DateTime generatedAt;

  static final _speedFormat = NumberFormat('#,##0.000');

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.primary,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ExportHeader(race: race, generatedAt: generatedAt),
            _ExportTableHeaderRow(),
            ...results.asMap().entries.map(
                  (e) => _ExportResultRow(result: e.value, index: e.key, speedFormat: _speedFormat),
                ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Center(child: _ExportFooter()),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExportHeader extends StatelessWidget {
  const _ExportHeader({
    required this.race,
    required this.generatedAt,
  });

  final RaceModel race;
  final DateTime generatedAt;

  @override
  Widget build(BuildContext context) {
    final generatedAtText =
        '${generatedAt.year}-'
        '${generatedAt.month.toString().padLeft(2, '0')}-'
        '${generatedAt.day.toString().padLeft(2, '0')} '
        '${generatedAt.hour.toString().padLeft(2, '0')}:'
        '${generatedAt.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 22,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                'Pigeon Planet',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      race.title,
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      alignment: WrapAlignment.start,
                      spacing: 8,
                      runSpacing: 2,
                      children: [
                        _bullet('${localizedText(ar: "التاريخ/الوقت", en: "Date/Time")}: $generatedAtText'),
                        _bullet('${localizedText(ar: "المحطة", en: "Station")}: ${race.stationName}'),
                        _bullet('${localizedText(ar: "إجمالى الطيور", en: "Total birds")}: ${race.totalBirds}'),
                        _bullet('${localizedText(ar: "المتسابقين", en: "Competitors")}: ${race.competitorsCount}'),
                        if (race.plannedDistanceKm != null)
                          _bullet(
                            '${localizedText(ar: "المسافة المخططة", en: "Planned distance")}: '
                            '${race.plannedDistanceKm!.toStringAsFixed(3)} '
                            '${localizedText(ar: "كم", en: "km")}',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 60,
                height: 42,
                alignment: Alignment.center,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: SvgPicture.asset('assets/brand/logo.svg', fit: BoxFit.contain),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            localizedText(ar: 'أفضل النتائج', en: 'Top Results'),
            textAlign: TextAlign.start,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bullet(String text) => Text(
    '•  $text',
    style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white),
  );
}

class _ExportTableHeaderRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final style = const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white);
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      color: AppColors.primaryDark,
      child: Row(
        children: [
          SizedBox(width: 30, child: Text(localizedText(ar: 'المركز', en: 'Rank'), style: style)),
          Expanded(flex: 3, child: Text(localizedText(ar: 'المتسابق', en: 'Competitor'), style: style)),
          Expanded(flex: 2, child: Text(localizedText(ar: 'رقم الطير', en: 'Ring number'), style: style)),
          Expanded(flex: 2, child: Text(localizedText(ar: 'السرعة', en: 'Speed'), style: style)),
        ],
      ),
    );
  }
}

class _ExportResultRow extends StatelessWidget {
  const _ExportResultRow({required this.result, required this.index, required this.speedFormat});

  final RaceResultModel result;
  final int index;
  final NumberFormat speedFormat;

  @override
  Widget build(BuildContext context) {
    final isTop = result.rank == 1;
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      color: index.isEven ? Colors.white : const Color(0xFFF2F2F2),
      child: Row(
        children: [
          SizedBox(width: 30, child: _ExportRankBadge(rank: result.rank)),
          Expanded(
            flex: 3,
            child: Text(
              result.competitorName,
              textAlign: TextAlign.start,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              result.birdRingNumber,
              textAlign: TextAlign.start,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${speedFormat.format(result.speed)} ${localizedText(ar: "م/د", en: "m/min")}',
              textAlign: TextAlign.start,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isTop ? AppColors.primaryDark : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExportRankBadge extends StatelessWidget {
  const _ExportRankBadge({required this.rank});

  final int rank;

  Color _bg() {
    switch (rank) {
      case 1:
        return const Color(0xFFF6CC42);
      case 2:
        return const Color(0xFFD9DDE0);
      case 3:
        return const Color(0xFFC89B6B);
      default:
        return const Color(0xFFF5F6F4);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: 20,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: _bg(), shape: BoxShape.circle),
        child: Text(
          '$rank',
          style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

// App logo + name only, sitting directly on the green page — no card
// behind it, matching the PDF's footer.
class _ExportFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Image.asset('assets/icon/logo.png', fit: BoxFit.contain),
    );
  }
}
