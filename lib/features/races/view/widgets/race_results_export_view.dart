import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/locale/localized_text.dart';
import '../../model/race_model.dart';

/// Header names shared by the whole export, and which per-row columns are
/// still needed. See [RaceResultsExportView.planColumns].
typedef RaceExportColumns = ({
  String? headerPoint,
  bool pointColumn,
  String? headerStation,
  bool stationColumn,
});

/// The race results export sheet — green page, darker-green column header,
/// zebra-striped rows and small borderless rank badges. Both the PNG export
/// and the PDF export ([RaceResultsPdfExporter], which lays these renders
/// out as pages) come from this one widget, so they always look the same.
/// Rendered off-screen via [RepaintBoundaryExporter.captureWidget] at its
/// full natural height, never as part of the visible browsing UI.
class RaceResultsExportView extends StatelessWidget {
  /// [race] supplies the header info block for a single-race export. Pass
  /// `null` for a raceless export (bulk multi-select, which can span several
  /// races) — [title] and [raceType] are then required instead, and
  /// [includeRaceColumn] should be set so each row can still be traced back
  /// to which race it came from.
  const RaceResultsExportView({
    super.key,
    this.race,
    this.raceType,
    this.title,
    this.includeRaceColumn = false,
    this.columns,
    this.showHeader = true,
    this.showFooter = true,
    this.totalResultsCount,
    required this.results,
    required this.generatedAt,
  }) : assert(
         race != null || (raceType != null && title != null),
         'Either race, or both raceType and title, must be provided.',
       );

  final RaceModel? race;
  final String? raceType;
  final String? title;
  final bool includeRaceColumn;

  /// Where the point and station names go. Null means "work it out from
  /// [results]"; a multi-page PDF passes [planColumns] over the whole export
  /// so every page has the same columns.
  final RaceExportColumns? columns;

  static String? pointNameOf(RaceResultModel r) => _clean(r.pointName);

  /// The same station the races filter panel searches by: OLR's per-result
  /// station first, else the race-level station (CLUB).
  static String? stationNameOf(RaceResultModel r, [RaceModel? race]) =>
      _clean(r.stationName) ??
      _clean(r.raceStationName) ??
      _clean(race?.stationName);

  static String? _clean(String? v) {
    final t = v?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }

  /// When every row has the same point (or station), that one name goes in
  /// the header and its column is dropped. Otherwise (rows differ, or some
  /// rows have none) the column stays so each row shows its own.
  static RaceExportColumns planColumns(
    List<RaceResultModel> results, [
    RaceModel? race,
  ]) {
    final point = _shared(results.map(pointNameOf));
    final station = _shared(results.map((r) => stationNameOf(r, race)));
    return (
      headerPoint: point.value,
      pointColumn: point.column,
      headerStation: station.value,
      stationColumn: station.column,
    );
  }

  static ({String? value, bool column}) _shared(Iterable<String?> names) {
    final distinct = names.toSet();
    if (distinct.length == 1 && distinct.single != null) {
      return (value: distinct.single, column: false);
    }
    return (value: null, column: distinct.any((n) => n != null));
  }

  /// Off for continuation pages of a multi-page PDF export: only the first
  /// page carries the title block and only the last carries the logo footer.
  /// The column header row always shows, so every page reads on its own.
  final bool showHeader;
  final bool showFooter;

  /// Size of the whole export when [results] is only one page of it.
  final int? totalResultsCount;
  final List<RaceResultModel> results;
  final DateTime generatedAt;

  static final _speedFormat = NumberFormat('#,##0.000');

  @override
  Widget build(BuildContext context) {
    final isOlr = (race?.raceType ?? raceType) == 'OLR';
    final isClub = (race?.raceType ?? raceType) == 'CLUB';
    final totalCount = totalResultsCount ?? results.length;
    final cols = columns ?? planColumns(results, race);
    final showPoint = cols.pointColumn;
    final showStation = cols.stationColumn;
    return Container(
      width: double.infinity,
      color: AppColors.primary,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showHeader)
            _ExportHeader(
              race: race,
              title: title,
              resultsCount: totalCount,
              generatedAt: generatedAt,
              pointName: cols.headerPoint,
              stationName: cols.headerStation,
            ),
          _ExportTableHeaderRow(
            isOlr: isOlr,
            includeClubColumn: isClub,
            includePointColumn: showPoint,
            includeStationColumn: showStation,
            includeRaceColumn: includeRaceColumn,
          ),
          ...results.asMap().entries.map(
            (e) => _ExportResultRow(
              result: e.value,
              index: e.key,
              speedFormat: _speedFormat,
              includeClubColumn: isClub,
              includePointColumn: showPoint,
              stationName: showStation ? stationNameOf(e.value, race) : null,
              includeStationColumn: showStation,
              includeRaceColumn: includeRaceColumn,
            ),
          ),
          // A single picked-out result also lists its full field set under
          // the row.
          if (race == null && totalCount == 1 && results.length == 1)
            _ExportResultDetails(
              result: results.single,
              speedFormat: _speedFormat,
            ),
          if (showFooter)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Center(child: _ExportFooter()),
            )
          else
            const SizedBox(height: 10),
        ],
      ),
    );
  }
}

class _ExportHeader extends StatelessWidget {
  const _ExportHeader({
    required this.race,
    required this.title,
    required this.resultsCount,
    required this.generatedAt,
    required this.pointName,
    required this.stationName,
  });

  final RaceModel? race;
  final String? title;
  final int resultsCount;
  final DateTime generatedAt;

  /// Shared by every row of the export; null when rows differ (the table
  /// then has the column instead).
  final String? pointName;
  final String? stationName;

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
                      race?.title ?? title!,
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
                        _bullet(
                          '${localizedText(ar: "التاريخ/الوقت", en: "Date/Time")}: $generatedAtText',
                        ),
                        if (pointName != null)
                          _bullet(
                            '${localizedText(ar: "النقطة", en: "Point")}: $pointName',
                          ),
                        if (race != null || stationName != null)
                          _bullet(
                            '${localizedText(ar: "المحطة", en: "Station")}: ${stationName ?? race!.stationName}',
                          ),
                        if (race != null) ...[
                          _bullet(
                            '${localizedText(ar: "إجمالى الطيور", en: "Total birds")}: ${race!.totalBirds}',
                          ),
                          _bullet(
                            '${localizedText(ar: "المتسابقين", en: "Competitors")}: ${race!.competitorsCount}',
                          ),
                          if (race!.plannedDistanceKm != null)
                            _bullet(
                              '${localizedText(ar: "المسافة المخططة", en: "Planned distance")}: '
                              '${race!.plannedDistanceKm!.toStringAsFixed(3)} '
                              '${localizedText(ar: "كم", en: "km")}',
                            ),
                        ] else
                          _bullet(
                            '${localizedText(ar: "عدد النتائج", en: "Results count")}: $resultsCount',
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
                child: SvgPicture.asset(
                  'assets/brand/logo.svg',
                  fit: BoxFit.contain,
                ),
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
    style: const TextStyle(
      fontSize: 9,
      fontWeight: FontWeight.bold,
      color: Colors.white,
    ),
  );
}

class _ExportTableHeaderRow extends StatelessWidget {
  const _ExportTableHeaderRow({
    required this.isOlr,
    required this.includeClubColumn,
    required this.includePointColumn,
    required this.includeStationColumn,
    required this.includeRaceColumn,
  });

  final bool isOlr;
  final bool includeClubColumn;
  final bool includePointColumn;
  final bool includeStationColumn;
  final bool includeRaceColumn;

  @override
  Widget build(BuildContext context) {
    final style = const TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.bold,
      color: Colors.white,
    );
    return Container(
      constraints: const BoxConstraints(minHeight: 28),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      color: AppColors.primaryDark,
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              isOlr
                  ? localizedText(ar: 'ترتيب الطير', en: 'Bird Rank')
                  : localizedText(ar: 'المركز', en: 'Rank'),
              style: style,
            ),
          ),
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Text(
                isOlr
                    ? localizedText(ar: 'اسم صاحب الطير', en: 'Loft Owner Name')
                    : localizedText(ar: 'المتسابق', en: 'Competitor'),
                style: style,
              ),
            ),
          ),
          if (includeClubColumn)
            Expanded(
              flex: 2,
              child: Text(
                localizedText(ar: 'النادي', en: 'Club'),
                style: style,
              ),
            ),
          if (includePointColumn)
            Expanded(
              flex: 2,
              child: Text(
                localizedText(ar: 'النقطة', en: 'Point'),
                style: style,
              ),
            ),
          if (includeStationColumn)
            Expanded(
              flex: 2,
              child: Text(
                localizedText(ar: 'المحطة', en: 'Station'),
                style: style,
              ),
            ),
          if (includeRaceColumn)
            Expanded(
              flex: 2,
              child: Text(
                localizedText(ar: 'السباق', en: 'Race'),
                style: style,
              ),
            ),
          Expanded(
            flex: 2,
            child: Text(
              isOlr
                  ? localizedText(ar: 'دبلة الطير', en: 'Ring number')
                  : localizedText(ar: 'رقم الطير', en: 'Ring number'),
              style: style,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              localizedText(ar: 'السرعة', en: 'Speed'),
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExportResultRow extends StatelessWidget {
  const _ExportResultRow({
    required this.result,
    required this.index,
    required this.speedFormat,
    required this.includeClubColumn,
    required this.includePointColumn,
    required this.stationName,
    required this.includeStationColumn,
    required this.includeRaceColumn,
  });

  final RaceResultModel result;
  final int index;
  final NumberFormat speedFormat;
  final bool includeClubColumn;
  final bool includePointColumn;
  final String? stationName;
  final bool includeStationColumn;
  final bool includeRaceColumn;

  String get _raceLabel {
    final parts = [
      if (result.raceTitle != null && result.raceTitle!.isNotEmpty)
        result.raceTitle!,
      if (result.raceSeasonYear != null) '${result.raceSeasonYear}',
    ];
    return parts.isEmpty ? '—' : parts.join(' - ');
  }

  @override
  Widget build(BuildContext context) {
    final isTop = result.rank == 1;
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      color: index.isEven ? Colors.white : const Color(0xFFF2F2F2),
      child: Row(
        children: [
          SizedBox(width: 30, child: _ExportRankBadge(rank: result.rank)),
          Expanded(
            flex: 3,
            // Gap before the next column: a Latin value there (e.g. an OLR
            // station "km 200") otherwise touches the end of a long name.
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Text(
                result.competitorName,
                textAlign: TextAlign.start,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          if (includeClubColumn)
            Expanded(
              flex: 2,
              child: Text(
                (result.clubName?.isNotEmpty ?? false) ? result.clubName! : '—',
                textAlign: TextAlign.start,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          if (includePointColumn)
            Expanded(
              flex: 2,
              child: Text(
                RaceResultsExportView.pointNameOf(result) ?? '—',
                textAlign: TextAlign.start,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          if (includeStationColumn)
            Expanded(
              flex: 2,
              child: Text(
                stationName ?? '—',
                textAlign: TextAlign.start,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          if (includeRaceColumn)
            Expanded(
              flex: 2,
              child: Text(
                _raceLabel,
                textAlign: TextAlign.start,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          Expanded(
            flex: 2,
            child: Text(
              result.birdRingNumber,
              textAlign: TextAlign.start,
              style: const TextStyle(
                fontSize: 10.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${speedFormat.format(result.speed)} ${localizedText(ar: "م/د", en: "m/min")}',
              textAlign: TextAlign.start,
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

class _ExportResultDetails extends StatelessWidget {
  const _ExportResultDetails({required this.result, required this.speedFormat});

  final RaceResultModel result;
  final NumberFormat speedFormat;

  static String? _text(String? v) => (v == null || v.trim().isEmpty) ? null : v;

  List<MapEntry<String, String>> get _entries {
    final r = result;
    return [
      for (final e in <MapEntry<String, String?>>[
        MapEntry(localizedText(ar: 'النادي', en: 'Club'), _text(r.clubName)),
        MapEntry(localizedText(ar: 'النقطة', en: 'Point'), _text(r.pointName)),
        MapEntry(
          localizedText(ar: 'سنة الموسم', en: 'Season year'),
          r.raceSeasonYear?.toString(),
        ),
        MapEntry(localizedText(ar: 'الدولة', en: 'Country'), _text(r.country)),
        MapEntry(
          localizedText(ar: 'المحطة', en: 'Station'),
          _text(r.raceStationName),
        ),
        MapEntry(
          localizedText(ar: 'رقم الطير', en: 'Ring number'),
          _text(r.birdRingNumber),
        ),
        MapEntry(
          localizedText(ar: 'تاريخ ووقت الوصول', en: 'Arrival Date & Time'),
          _text(r.arrivalDatetime),
        ),
        MapEntry(
          localizedText(ar: 'السرعة', en: 'Speed'),
          '${speedFormat.format(r.speed)} ${localizedText(ar: "م/د", en: "m/min")}',
        ),
        MapEntry(
          localizedText(ar: 'المسافة', en: 'Distance'),
          r.distanceKm == null
              ? null
              : '${r.distanceKm!.toStringAsFixed(2)} ${localizedText(ar: "كم", en: "km")}',
        ),
        MapEntry(
          localizedText(ar: 'النقاط', en: 'Points'),
          r.points?.toString(),
        ),
        MapEntry(
          localizedText(ar: 'فرق التوقيت', en: 'Time Diff'),
          _text(r.timeDifference),
        ),
        MapEntry(
          localizedText(ar: 'اسم المحطة', en: 'Station Name'),
          _text(r.stationName),
        ),
        MapEntry(
          localizedText(ar: 'السيزون', en: 'Season'),
          r.season?.toString(),
        ),
        MapEntry(
          localizedText(ar: 'عدد الطيور العائدة', en: 'Returning Birds'),
          r.returningBirdsCount?.toString(),
        ),
        MapEntry(
          localizedText(ar: 'الطيور المشاركة', en: 'Participating Birds'),
          r.participatingBirdsCount?.toString(),
        ),
        MapEntry(
          localizedText(ar: 'إجمالي عدد الطيور', en: 'Total Birds'),
          r.totalBirds?.toString(),
        ),
        MapEntry('Bask', r.basketNumber?.toString()),
        MapEntry(
          localizedText(ar: 'النتيجة 1', en: 'Result 1'),
          _text(r.resultLines1),
        ),
        MapEntry(
          localizedText(ar: 'النتيجة 2', en: 'Result 2'),
          _text(r.resultLines2),
        ),
      ])
        if (e.value != null) MapEntry(e.key, e.value!),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    return Container(
      margin: const EdgeInsets.only(top: 10),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < entries.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              color: i.isEven ? Colors.white : const Color(0xFFF2F2F2),
              child: Row(
                children: [
                  SizedBox(
                    width: 140,
                    child: Text(
                      entries[i].key,
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      entries[i].value,
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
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
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        width: 20,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: _bg(), shape: BoxShape.circle),
        child: Text(
          '$rank',
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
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
