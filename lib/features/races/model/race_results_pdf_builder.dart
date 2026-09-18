import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/locale/locale_service.dart';
import '../../../core/locale/localized_text.dart';
import 'race_model.dart';

/// Builds a printable results table PDF for one race, client-side — this app
/// has no server-side report generation for races (unlike pedigree
/// certificates), and the `pdf` package is already a dependency but unused
/// elsewhere. Field labels use [localizedText] (no BuildContext needed),
/// same pattern already used by RaceResultsTable for this feature's ad-hoc
/// bilingual strings.
class RaceResultsPdfBuilder {
  /// [race] supplies the header info block (title/station/total birds/etc.)
  /// for a single-race export. Pass `null` for a raceless export (a single
  /// picked-out result, or a bulk export gathered from the global search
  /// list, which can span several races) — [title] and [raceType] are then
  /// required instead, and [includeRaceColumn] should be set so each row
  /// can still be traced back to which race it came from.
  static Future<Uint8List> build({
    RaceModel? race,
    String? raceType,
    String? title,
    bool includeRaceColumn = false,
    required List<RaceResultModel> results,
    required DateTime generatedAt,
  }) async {
    assert(
      race != null || (raceType != null && title != null),
      'Either race, or both raceType and title, must be provided.',
    );
    // The app-wide "Mada" font covers Arabic + Latin glyphs — the PDF
    // package's built-in fonts (Helvetica) don't render Arabic at all.
    final fontData = await rootBundle.load(
      'assets/fonts/Mada-VariableFont_wght.ttf',
    );
    final font = pw.Font.ttf(fontData);
    final theme = pw.ThemeData.withFont(base: font, bold: font);

    // Same raster logo used for the Zajel video overlay (assets/icon/logo.png)
    // — the pdf package can't render the app's SVG wordmark directly.
    final logoData = await rootBundle.load('assets/icon/logo.png');
    final logo = pw.MemoryImage(logoData.buffer.asUint8List());

    final isOlr = (race?.raceType ?? raceType) == 'OLR';
    final direction =
        LocaleService.isArabic ? pw.TextDirection.rtl : pw.TextDirection.ltr;

    final headers = [
      localizedText(ar: 'المركز', en: 'Rank'),
      if (includeRaceColumn) localizedText(ar: 'السباق', en: 'Race'),
      localizedText(ar: 'المتسابق', en: 'Competitor'),
      localizedText(ar: 'رقم الطير', en: 'Ring number'),
      localizedText(ar: 'السرعة', en: 'Speed'),
      localizedText(ar: 'وقت الوصول', en: 'Arrival'),
      if (!isOlr) ...[
        localizedText(ar: 'المسافة (كم)', en: 'Distance (km)'),
        localizedText(ar: 'رقم الصندوق', en: 'Basket'),
        localizedText(ar: 'النادي', en: 'Club'),
        localizedText(ar: 'الدولة', en: 'Country'),
        localizedText(ar: 'النقاط', en: 'Points'),
      ],
      if (isOlr) ...[
        localizedText(ar: 'الفارق الزمني', en: 'Time diff'),
        localizedText(ar: 'النقطة', en: 'Point'),
        localizedText(ar: 'المحطة', en: 'Station'),
        localizedText(ar: 'الموسم', en: 'Season'),
        localizedText(ar: 'العائدة', en: 'Returning'),
        localizedText(ar: 'المشاركة', en: 'Participating'),
      ],
    ];

    final rows = results.map((r) {
      return [
        '${r.rank}',
        if (includeRaceColumn)
          () {
            final parts = [
              if (r.raceTitle != null && r.raceTitle!.isNotEmpty) r.raceTitle!,
              if (r.raceSeasonYear != null) '${r.raceSeasonYear}',
            ];
            return parts.isEmpty ? '—' : parts.join(' - ');
          }(),
        r.competitorName,
        r.birdRingNumber,
        r.speed.toStringAsFixed(3),
        r.arrivalDatetime,
        if (!isOlr) ...[
          r.distanceKm?.toStringAsFixed(3) ?? '—',
          r.basketNumber?.toString() ?? '—',
          r.clubName ?? '—',
          r.country ?? '—',
          r.points?.toString() ?? '—',
        ],
        if (isOlr) ...[
          r.timeDifference ?? '—',
          r.pointName ?? '—',
          r.stationName ?? '—',
          r.season?.toString() ?? '—',
          r.returningBirdsCount?.toString() ?? '—',
          r.participatingBirdsCount?.toString() ?? '—',
        ],
      ];
    }).toList();

    final generatedAtText = '${generatedAt.year}-${generatedAt.month.toString().padLeft(2, '0')}-'
        '${generatedAt.day.toString().padLeft(2, '0')} '
        '${generatedAt.hour.toString().padLeft(2, '0')}:${generatedAt.minute.toString().padLeft(2, '0')}';

    pw.Widget headerTextBlock() => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              race?.title ?? title!,
              style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
              textDirection: direction,
            ),
            pw.SizedBox(height: 6),
            pw.Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                if (race != null) ...[
                  _metaText(
                    '${localizedText(ar: "المحطة", en: "Station")}: ${race.stationName}',
                    direction,
                  ),
                  _metaText(
                    '${localizedText(ar: "إجمالى الطيور", en: "Total birds")}: ${race.totalBirds}',
                    direction,
                  ),
                  _metaText(
                    '${localizedText(ar: "المتسابقين", en: "Competitors")}: ${race.competitorsCount}',
                    direction,
                  ),
                  if (race.plannedDistanceKm != null)
                    _metaText(
                      '${localizedText(ar: "المسافة المخططة", en: "Planned distance")}: '
                      '${race.plannedDistanceKm!.toStringAsFixed(3)} '
                      '${localizedText(ar: "كم", en: "km")}',
                      direction,
                    ),
                  if (race.weatherCondition.isNotEmpty)
                    _metaText(
                      '${localizedText(ar: "حالة الطقس", en: "Weather")}: ${race.weatherCondition}',
                      direction,
                    ),
                ] else
                  _metaText(
                    '${localizedText(ar: "عدد النتائج", en: "Results count")}: ${results.length}',
                    direction,
                  ),
              ],
            ),
            if (race != null && race.notes.isNotEmpty) ...[
              pw.SizedBox(height: 4),
              _metaText(
                '${localizedText(ar: "ملاحظات", en: "Notes")}: ${race.notes}',
                direction,
              ),
            ],
            pw.SizedBox(height: 4),
            pw.Text(
              '${localizedText(ar: "تاريخ الإنشاء", en: "Generated on")} $generatedAtText',
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
              textDirection: direction,
            ),
          ],
        );

    final doc = pw.Document(theme: theme);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        textDirection: direction,
        header: (context) {
          if (context.pageNumber > 1) return pw.SizedBox();
          return pw.Column(
            children: [
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Image(logo, height: 40),
                  pw.SizedBox(width: 12),
                  pw.Expanded(child: headerTextBlock()),
                ],
              ),
              pw.SizedBox(height: 10),
            ],
          );
        },
        build: (context) => [
          pw.TableHelper.fromTextArray(
            context: context,
            headers: headers,
            data: rows,
            headerDirection: direction,
            tableDirection: direction,
            cellStyle: const pw.TextStyle(fontSize: 8),
            headerStyle: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
            cellAlignment: pw.Alignment.center,
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _metaText(String text, pw.TextDirection direction) => pw.Text(
        text,
        style: const pw.TextStyle(fontSize: 10),
        textDirection: direction,
      );
}
