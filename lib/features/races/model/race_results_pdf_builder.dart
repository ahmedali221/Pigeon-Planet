import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/src/pdf/font/bidi_utils.dart' as pdf_bidi;
import 'package:pdf/widgets.dart' as pw;

import '../../../core/locale/locale_service.dart';
import '../../../core/locale/localized_text.dart';
import 'race_model.dart';

/// Builds a printable results sheet PDF for one race, client-side — this app
/// has no server-side report generation for races (unlike pedigree
/// certificates). White page, app-theme green header/column banner, black
/// data on white rows — matches [AppColors] (primary/textPrimary/border)
/// rather than a fixed mockup palette. Spacing still runs through [_px]
/// (96dpi px * 0.75 = 72dpi pt) for a consistent, deliberately generous grid.
class RaceResultsPdfBuilder {
  static const int _rowsPerPage = 25;

  static double _px(double value) => value * 0.75;

  static final _speedFormat = NumberFormat('#,##0.000');

  // AppColors.primary / primaryDark / textPrimary / textSecondary / border —
  // kept as PdfColor copies here since the `pdf` package can't read Flutter's
  // Color/Theme directly.
  static final _theme = PdfColor.fromInt(0xFF3DB54A);
  static final _themeDark = PdfColor.fromInt(0xFF2B8A3E);
  static final _textDark = PdfColor.fromInt(0xFF1C1C1C);
  static final _textSecondary = PdfColor.fromInt(0xFF4A4A4A);
  // Was 0xFFE5E5E5 — too close to white to register on an actual printed
  // page (printers wash out faint greys further than screens do), which is
  // why the column dividers read as missing/unclear once printed.
  static final _borderGrey = PdfColor.fromInt(0xFFADADAD);
  static final _rowAltGrey = PdfColor.fromInt(0xFFF2F2F2);
  static final _badgeGold = PdfColor.fromHex('#f6cc42');
  static final _badgeSilver = PdfColor.fromHex('#d9dde0');
  static final _badgeBronze = PdfColor.fromHex('#c89b6b');
  static final _badgeDefault = PdfColor.fromHex('#f5f6f4');

  // Arabic text is shaped and reordered here, not by the `pdf` package's
  // own rtl Text path — the page is pinned to ltr (see the pageTheme note
  // below) so the results grid isn't mirrored a second time. The package's
  // bidi helper runs the full Unicode bidi algorithm (glyph joining + run
  // reordering, paragraph direction from the first strong character), but
  // hands back each line word-reversed because its rtl layout lays words
  // out right-to-left; un-reversing the words gives one fully visual string
  // that reads correctly when laid out ltr. (The older per-run
  // `arabic.convert()` approach returned words in *logical* order, so every
  // multi-word Arabic phrase — headers, names, club/point names — printed
  // word-reversed, and mixed Arabic/number text kept LTR run order.)
  // Rendered with the bundled Amiri font, which has full Arabic
  // Presentation Forms coverage. Shaping is content-based, not
  // locale-based — a name, title, station or ring can be Arabic free text
  // regardless of app locale.
  static bool _hasArabic(String text) =>
      text.runes.any((r) => r >= 0x0600 && r <= 0x06FF);

  static String _shape(String text) {
    if (!_hasArabic(text)) return text;
    return pdf_bidi
        .logicalToVisual(text)
        .split('\n')
        .map((line) => line.split(' ').reversed.join(' '))
        .join('\n');
  }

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

    // Full layout mirroring for Arabic, not just text shaping — column
    // order, paddings and alignment all flip so the sheet reads naturally
    // right-to-left, the same way the rest of this app's RTL screens do
    // (manual mirroring, never ambient Directionality — see the pageTheme
    // note below for why). `start`/`end` below mean "first/last in reading
    // order", resolved to the correct physical left/right per [isRtl].
    final isOlr = (race?.raceType ?? raceType) == 'OLR';
    final isRtl = LocaleService.isArabic;
    List<T> dir<T>(List<T> ltrOrder) =>
        isRtl ? ltrOrder.reversed.toList() : ltrOrder;
    pw.EdgeInsets edge({
      double start = 0,
      double end = 0,
      double top = 0,
      double bottom = 0,
    }) => isRtl
        ? pw.EdgeInsets.fromLTRB(end, top, start, bottom)
        : pw.EdgeInsets.fromLTRB(start, top, end, bottom);
    final startAlign = isRtl
        ? pw.Alignment.centerRight
        : pw.Alignment.centerLeft;
    final startTextAlign = isRtl ? pw.TextAlign.right : pw.TextAlign.left;
    final startCrossAlign = isRtl
        ? pw.CrossAxisAlignment.end
        : pw.CrossAxisAlignment.start;
    // Amiri (not the app's usual Mada) — it has full Arabic Presentation
    // Forms coverage, which the manual shaping in [_shape] depends on, and
    // also covers Latin + digits for the English labels and ring numbers.
    final regularData = await rootBundle.load('assets/fonts/Amiri-Regular.ttf');
    final boldData = await rootBundle.load('assets/fonts/Amiri-Bold.ttf');
    final regularFont = pw.Font.ttf(regularData);
    final boldFont = pw.Font.ttf(boldData);
    final theme = pw.ThemeData.withFont(base: regularFont, bold: boldFont);

    // Full-color wordmark for the white logo card (matches the design's
    // unfiltered logo there). The design's *other* logo use — the top bar —
    // is CSS `filter: invert(1)`'d to pure white; the `pdf` package has no
    // image color filter, so that spot uses a plain white text wordmark
    // instead (same visual effect, no raster post-processing needed).
    final logoData = await rootBundle.load('assets/icon/logo.png');
    final logo = pw.MemoryImage(logoData.buffer.asUint8List());

    // Page-level direction is pinned to ltr always: the `pdf` package's
    // Row/Flex — unlike Flutter's own Row — mirrors child paint order under
    // an ambient rtl Directionality, which would flip the whole results grid
    // (rank column sliding to the far edge) instead of just the text inside
    // it. Column order is instead mirrored manually via [dir]/[edge] above,
    // matching how the rest of this app handles RTL. Arabic runs are shaped
    // into visual order themselves (see [_shape]).
    final pageTheme = pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.zero,
      textDirection: pw.TextDirection.ltr,
      // App-green page backdrop on every page (including continuation
      // pages) — the header banner and table sit on top of it, so the
      // theme reads as one consistent sheet rather than a white page with
      // a green header pasted on.
      buildBackground: (context) =>
          pw.FullPage(ignoreMargins: true, child: pw.Container(color: _theme)),
    );

    pw.Widget bulletLine(String text) => pw.Text(
      _shape('•  $text'),
      style: pw.TextStyle(
        fontSize: _px(11),
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
      ),
      textDirection: pw.TextDirection.ltr,
    );

    pw.Widget headerTextBlock() {
      final generatedAtText =
          '${generatedAt.year}-'
          '${generatedAt.month.toString().padLeft(2, '0')}-'
          '${generatedAt.day.toString().padLeft(2, '0')} '
          '${generatedAt.hour.toString().padLeft(2, '0')}:'
          '${generatedAt.minute.toString().padLeft(2, '0')}';

      return pw.Column(
        crossAxisAlignment: startCrossAlign,
        children: [
          pw.Text(
            _shape(race?.title ?? title!),
            textAlign: startTextAlign,
            style: pw.TextStyle(
              fontSize: _px(24),
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            textDirection: pw.TextDirection.ltr,
          ),
          pw.SizedBox(height: _px(8)),
          // Wrap flows its runs by ambient Directionality, so RTL is set on
          // it directly instead of reversing the list with [dir] — a reversed
          // list under ltr puts the *last* bullets on the first line once it
          // wraps, which scrambled the info order on the printed sheet.
          pw.Directionality(
            textDirection: isRtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
            child: pw.Wrap(
              spacing: _px(10),
              runSpacing: _px(2),
              children: [
                bulletLine(
                  '${localizedText(ar: "التاريخ/الوقت", en: "Date/Time")}: $generatedAtText',
                ),
                if (race != null) ...[
                  bulletLine(
                    '${localizedText(ar: "المحطة", en: "Station")}: ${race.stationName}',
                  ),
                  bulletLine(
                    '${localizedText(ar: "إجمالى الطيور", en: "Total birds")}: ${race.totalBirds}',
                  ),
                  bulletLine(
                    '${localizedText(ar: "المتسابقين", en: "Competitors")}: ${race.competitorsCount}',
                  ),
                  if (race.plannedDistanceKm != null)
                    bulletLine(
                      '${localizedText(ar: "المسافة المخططة", en: "Planned distance")}: '
                      '${race.plannedDistanceKm!.toStringAsFixed(3)} '
                      '${localizedText(ar: "كم", en: "km")}',
                    ),
                  if (race.weatherCondition.isNotEmpty)
                    bulletLine(
                      '${localizedText(ar: "حالة الطقس", en: "Weather")}: ${race.weatherCondition}',
                    ),
                ] else
                  bulletLine(
                    '${localizedText(ar: "عدد النتائج", en: "Results count")}: ${results.length}',
                  ),
              ],
            ),
          ),
          if (race != null && race.notes.isNotEmpty) ...[
            pw.SizedBox(height: _px(2)),
            bulletLine(
              '${localizedText(ar: "ملاحظات", en: "Notes")}: ${race.notes}',
            ),
          ],
        ],
      );
    }

    pw.Widget logoCard() => pw.Container(
      width: _px(120),
      height: _px(84),
      alignment: pw.Alignment.center,
      padding: pw.EdgeInsets.all(_px(10)),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(_px(3)),
        boxShadow: [
          pw.BoxShadow(
            color: const PdfColor(20 / 255, 52 / 255, 29 / 255, 0.16),
            offset: PdfPoint(0, -_px(4)),
            blurRadius: _px(12),
          ),
        ],
      ),
      child: pw.Image(logo, fit: pw.BoxFit.contain),
    );

    PdfColor rankBg(int rank) {
      switch (rank) {
        case 1:
          return _badgeGold;
        case 2:
          return _badgeSilver;
        case 3:
          return _badgeBronze;
        default:
          return _badgeDefault;
      }
    }

    pw.Widget rankBadge(int rank) => pw.Container(
      width: _px(26),
      height: _px(26),
      alignment: pw.Alignment.center,
      decoration: pw.BoxDecoration(
        shape: pw.BoxShape.circle,
        color: rankBg(rank),
      ),
      child: pw.Text(
        '$rank',
        style: pw.TextStyle(
          fontSize: _px(9.5),
          fontWeight: pw.FontWeight.bold,
          color: _textDark,
        ),
      ),
    );

    // Club races identify a result by its club as much as by competitor —
    // the on-screen card leads with it — so the sheet carries it too.
    final includeClubColumn = (race?.raceType ?? raceType) == 'CLUB';
    final clubColFlex = 900;
    final raceColFlex = includeRaceColumn ? 900 : 0;
    final nameColFlex = 1480;
    final ringColFlex = 1000;
    final speedColFlex = 720;

    // Thin grid-line between adjacent columns — inserted between the cells
    // in base (logical) order, so it still lands in the right gap once the
    // whole list is run through [dir] for RTL.
    pw.Widget vDivider(double height, {bool light = false}) => pw.Container(
      width: 1,
      height: height,
      margin: pw.EdgeInsets.symmetric(horizontal: _px(2)),
      color: light ? PdfColor.fromInt(0xFF68C975) : _borderGrey,
    );

    List<pw.Widget> withDividers(
      List<pw.Widget> cells,
      double height, {
      bool light = false,
    }) {
      final out = <pw.Widget>[];
      for (var i = 0; i < cells.length; i++) {
        if (i > 0) out.add(vDivider(height, light: light));
        out.add(cells[i]);
      }
      return out;
    }

    pw.TextStyle headerLabelStyle() => pw.TextStyle(
      fontSize: _px(9),
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.white,
    );

    // Full-bleed green background (matches the banner above it) with inset
    // content — the inset equals the page margin (22) used everywhere else
    // plus the row's own small lead-in, so the column text lines up with
    // the data rows below exactly.
    pw.Widget gridHeaderRow() => pw.Container(
      height: _px(36),
      padding: edge(start: _px(22) + _px(10), end: _px(22)),
      color: _themeDark,
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: dir(
          withDividers(
            [
              pw.SizedBox(
                width: _px(88) - _px(10),
                child: pw.Text(
                  _shape(
                    isOlr
                        ? localizedText(ar: 'ترتيب الطير', en: 'Bird Rank')
                        : localizedText(ar: 'المركز', en: 'Rank'),
                  ),
                  textAlign: startTextAlign,
                  style: headerLabelStyle(),
                ),
              ),
              pw.Expanded(
                flex: nameColFlex,
                child: pw.Text(
                  _shape(
                    isOlr
                        ? localizedText(
                            ar: 'اسم صاحب الطير',
                            en: 'Loft Owner Name',
                          )
                        : localizedText(ar: 'المتسابق', en: 'Competitor'),
                  ),
                  textAlign: startTextAlign,
                  style: headerLabelStyle(),
                ),
              ),
              if (includeClubColumn)
                pw.Expanded(
                  flex: clubColFlex,
                  child: pw.Text(
                    _shape(localizedText(ar: 'النادي', en: 'Club')),
                    textAlign: startTextAlign,
                    style: headerLabelStyle(),
                  ),
                ),
              if (includeRaceColumn)
                pw.Expanded(
                  flex: raceColFlex,
                  child: pw.Text(
                    _shape(localizedText(ar: 'السباق', en: 'Race')),
                    textAlign: startTextAlign,
                    style: headerLabelStyle(),
                  ),
                ),
              pw.Expanded(
                flex: ringColFlex,
                child: pw.Text(
                  _shape(
                    isOlr
                        ? localizedText(ar: 'دبلة الطير', en: 'Ring number')
                        : localizedText(ar: 'رقم الطير', en: 'Ring number'),
                  ),
                  textAlign: startTextAlign,
                  style: headerLabelStyle(),
                ),
              ),
              pw.Expanded(
                flex: speedColFlex,
                child: pw.Text(
                  _shape(localizedText(ar: 'السرعة', en: 'Speed')),
                  textAlign: startTextAlign,
                  style: headerLabelStyle(),
                ),
              ),
            ],
            _px(18),
            light: true,
          ),
        ),
      ),
    );

    pw.Widget resultRow(RaceResultModel r, int index) {
      final isTop = r.rank == 1;
      final raceLabel = () {
        final parts = [
          if (r.raceTitle != null && r.raceTitle!.isNotEmpty) r.raceTitle!,
          if (r.raceSeasonYear != null) '${r.raceSeasonYear}',
        ];
        return parts.isEmpty ? '—' : parts.join(' - ');
      }();

      return pw.Container(
        height: _px(34),
        padding: edge(start: _px(6), end: _px(14)),
        decoration: pw.BoxDecoration(
          color: index.isEven ? PdfColors.white : _rowAltGrey,
        ),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: dir(
            withDividers([
              // Container+alignment, not SizedBox — a SizedBox forces a
              // *tight* width constraint on its child, which fights the
              // badge's own fixed 24x24 size and stretches its circle
              // into an oval. Align (what Container's alignment uses
              // internally) lets the badge keep its own size and just
              // centers it in the column instead.
              pw.Container(
                width: _px(88) - _px(6) - _px(14),
                alignment: pw.Alignment.center,
                child: rankBadge(r.rank),
              ),
              pw.Expanded(
                flex: nameColFlex,
                child: pw.Padding(
                  padding: edge(start: _px(4)),
                  child: pw.Text(
                    _shape(r.competitorName),
                    textAlign: startTextAlign,
                    textDirection: pw.TextDirection.ltr,
                    maxLines: 1,
                    overflow: pw.TextOverflow.clip,
                    style: pw.TextStyle(
                      fontSize: _px(9.5),
                      fontWeight: pw.FontWeight.bold,
                      color: _textDark,
                    ),
                  ),
                ),
              ),
              if (includeClubColumn)
                pw.Expanded(
                  flex: clubColFlex,
                  child: pw.Text(
                    _shape(
                      (r.clubName?.isNotEmpty ?? false) ? r.clubName! : '—',
                    ),
                    textAlign: startTextAlign,
                    textDirection: pw.TextDirection.ltr,
                    maxLines: 1,
                    overflow: pw.TextOverflow.clip,
                    style: pw.TextStyle(
                      fontSize: _px(9),
                      color: _textSecondary,
                    ),
                  ),
                ),
              if (includeRaceColumn)
                pw.Expanded(
                  flex: raceColFlex,
                  child: pw.Text(
                    _shape(raceLabel),
                    textAlign: startTextAlign,
                    maxLines: 1,
                    overflow: pw.TextOverflow.clip,
                    style: pw.TextStyle(
                      fontSize: _px(9),
                      color: _textSecondary,
                    ),
                  ),
                ),
              pw.Expanded(
                flex: ringColFlex,
                child: pw.Text(
                  _shape(r.birdRingNumber),
                  textAlign: startTextAlign,
                  maxLines: 1,
                  overflow: pw.TextOverflow.clip,
                  style: pw.TextStyle(
                    fontSize: _px(9.5),
                    fontWeight: pw.FontWeight.bold,
                    color: _textDark,
                  ),
                ),
              ),
              pw.Expanded(
                flex: speedColFlex,
                child: pw.Text(
                  _shape(
                    '${_speedFormat.format(r.speed)} ${localizedText(ar: "م/د", en: "m/min")}',
                  ),
                  textAlign: startTextAlign,
                  maxLines: 1,
                  overflow: pw.TextOverflow.clip,
                  style: pw.TextStyle(
                    fontSize: _px(10),
                    fontWeight: pw.FontWeight.bold,
                    color: isTop ? _themeDark : _textDark,
                  ),
                ),
              ),
            ], _px(20)),
          ),
        ),
      );
    }

    // A single picked-out result is exported as its own sheet — the image
    // export of that same result is the full on-screen card (club, point,
    // station, arrival, metrics, result lines), so the PDF lists the same
    // fields under the row instead of only rank/name/ring/speed.
    pw.Widget resultDetails(RaceResultModel r) {
      String? text(String? v) => (v == null || v.trim().isEmpty) ? null : v;
      final entries = <MapEntry<String, String>>[
        for (final e in <MapEntry<String, String?>>[
          MapEntry(localizedText(ar: 'النادي', en: 'Club'), text(r.clubName)),
          MapEntry(localizedText(ar: 'النقطة', en: 'Point'), text(r.pointName)),
          MapEntry(
            localizedText(ar: 'سنة الموسم', en: 'Season year'),
            r.raceSeasonYear?.toString(),
          ),
          MapEntry(localizedText(ar: 'الدولة', en: 'Country'), text(r.country)),
          MapEntry(
            localizedText(ar: 'المحطة', en: 'Station'),
            text(r.raceStationName),
          ),
          MapEntry(
            localizedText(ar: 'رقم الطير', en: 'Ring number'),
            text(r.birdRingNumber),
          ),
          MapEntry(
            localizedText(ar: 'تاريخ ووقت الوصول', en: 'Arrival Date & Time'),
            text(r.arrivalDatetime),
          ),
          MapEntry(
            localizedText(ar: 'السرعة', en: 'Speed'),
            '${_speedFormat.format(r.speed)} ${localizedText(ar: "م/د", en: "m/min")}',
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
            text(r.timeDifference),
          ),
          MapEntry(
            localizedText(ar: 'اسم المحطة', en: 'Station Name'),
            text(r.stationName),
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
            text(r.resultLines1),
          ),
          MapEntry(
            localizedText(ar: 'النتيجة 2', en: 'Result 2'),
            text(r.resultLines2),
          ),
        ])
          if (e.value != null) MapEntry(e.key, e.value!),
      ];

      pw.Widget cell(String value, {bool bold = false}) => pw.Text(
        _shape(value),
        textAlign: startTextAlign,
        textDirection: pw.TextDirection.ltr,
        style: pw.TextStyle(
          fontSize: _px(9.5),
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: bold ? _textDark : _textSecondary,
        ),
      );

      return pw.Container(
        margin: pw.EdgeInsets.only(top: _px(10)),
        color: PdfColors.white,
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: entries.asMap().entries.map((e) {
            return pw.Container(
              padding: edge(
                start: _px(12),
                end: _px(12),
                top: _px(5),
                bottom: _px(5),
              ),
              color: e.key.isEven ? PdfColors.white : _rowAltGrey,
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: dir([
                  pw.SizedBox(width: _px(150), child: cell(e.value.key)),
                  pw.SizedBox(width: _px(10)),
                  pw.Expanded(child: cell(e.value.value, bold: true)),
                ]),
              ),
            );
          }).toList(),
        ),
      );
    }

    final doc = pw.Document(theme: theme);

    doc.addPage(
      pw.MultiPage(
        pageTheme: pageTheme,
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        header: (context) {
          if (context.pageNumber > 1) return pw.SizedBox();
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // One continuous app-theme-green banner: brand bar, title +
              // meta + logo card, and the "Top Results" heading all sit on
              // it, flowing directly into the (also themed) column-header
              // row below — reads as a single header block.
              pw.Container(
                color: _theme,
                padding: pw.EdgeInsets.only(bottom: _px(8)),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: [
                    pw.Container(
                      height: _px(30),
                      padding: pw.EdgeInsets.symmetric(horizontal: _px(22)),
                      alignment: startAlign,
                      child: pw.Text(
                        'Pigeon Planet',
                        style: pw.TextStyle(
                          fontSize: _px(12),
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white,
                        ),
                      ),
                    ),
                    pw.Padding(
                      padding: pw.EdgeInsets.fromLTRB(
                        _px(22),
                        _px(8),
                        _px(22),
                        _px(6),
                      ),
                      child: pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: dir([
                          pw.Expanded(child: headerTextBlock()),
                          pw.SizedBox(width: _px(12)),
                          logoCard(),
                        ]),
                      ),
                    ),
                    pw.Padding(
                      padding: pw.EdgeInsets.symmetric(horizontal: _px(22)),
                      child: pw.Text(
                        _shape(
                          localizedText(ar: 'أفضل النتائج', en: 'Top Results'),
                        ),
                        textAlign: startTextAlign,
                        style: pw.TextStyle(
                          fontSize: _px(16),
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              gridHeaderRow(),
            ],
          );
        },
        footer: (context) {
          if (context.pageNumber != context.pagesCount) return pw.SizedBox();
          // App logo + name only, sitting directly on the green page — no
          // card behind it, matching the export image's footer.
          return pw.Padding(
            padding: pw.EdgeInsets.symmetric(vertical: _px(10)),
            child: pw.Center(
              child: pw.SizedBox(
                width: _px(150),
                child: pw.Image(logo, fit: pw.BoxFit.contain),
              ),
            ),
          );
        },
        build: (context) {
          // Forces exactly [_rowsPerPage] rows on every page instead of
          // letting MultiPage pack in however many happen to fit by height —
          // a predictable, print-friendly page count for long filtered
          // exports (bulk "export all" from the global results search can
          // span hundreds of rows across many races).
          final pages = <List<RaceResultModel>>[];
          for (var i = 0; i < results.length; i += _rowsPerPage) {
            pages.add(
              results.sublist(
                i,
                i + _rowsPerPage > results.length
                    ? results.length
                    : i + _rowsPerPage,
              ),
            );
          }
          if (pages.isEmpty) pages.add(const []);

          final children = <pw.Widget>[];
          for (var p = 0; p < pages.length; p++) {
            if (p > 0) children.add(pw.NewPage());
            children.add(
              pw.Padding(
                padding: pw.EdgeInsets.symmetric(horizontal: _px(22)),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: [
                    ...pages[p].asMap().entries.map(
                      (e) => resultRow(e.value, e.key),
                    ),
                    if (race == null && results.length == 1)
                      resultDetails(results.single),
                  ],
                ),
              ),
            );
          }
          return children;
        },
      ),
    );

    return doc.save();
  }
}
