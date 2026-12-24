import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/locale/locale_service.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_style_parameter.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_text_style.dart';
import 'package:pigeon_planet/features/pedigrees/view/widgets/pedigree_style_color_picker.dart';
import 'package:pigeon_planet/features/pedigrees/view/widgets/pedigree_text_style_panel.dart';

PedigreeStyleCatalog _catalog() => PedigreeStyleCatalog.fromParameterNames([
  for (final part in ['Ring', 'Name', 'Info'])
    for (final prop in [
      'FontSize',
      'FontFamily',
      'Bold',
      'HAlign',
      'VAlign',
      'OffsetX',
      'OffsetY',
      'LineGap',
      'WordGap',
      'ParagraphGap',
    ])
      'Farth_FatherNo_$part$prop',
  'Farth_FatherNo_TextColor',
]);

Future<Map<String, String>> _pump(
  WidgetTester tester, {
  Map<String, String> initial = const {},
  PedigreeStyleCatalog? catalog,
}) async {
  final values = Map<String, String>.of(initial);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => SizedBox(
            height: 600,
            child: PedigreeTextStylePanel(
              ringBase: 'Farth_FatherNo',
              catalog: catalog ?? _catalog(),
              values: values,
              onChanged: (key, value) => setState(() {
                if (value.isEmpty) {
                  values.remove(key);
                } else {
                  values[key] = value;
                }
              }),
            ),
          ),
        ),
      ),
    ),
  );
  return values;
}

void main() {
  setUp(() => LocaleService.setLocale(const Locale('en')));
  tearDown(() => LocaleService.setLocale(const Locale('ar')));

  test('text keys follow the provider naming', () {
    expect(
      PedigreeTextStyleKeys.key(
        'Farth_FatherNo',
        PedigreeTextPart.name,
        PedigreeTextProperty.fontSize,
      ),
      'Farth_FatherNo_NameFontSize',
    );
    expect(PedigreeTextStyleKeys.cardKeys('X_NO'), hasLength(30));
  });

  test('colorToHexArgb keeps alpha first and drops it when opaque', () {
    expect(colorToHexArgb(const Color(0x80FF0000)), '#80FF0000');
    expect(colorToHexArgb(const Color(0xFF112233)), '#112233');
    expect(colorFromHex('#80FF0000')!.a, closeTo(0.5, 0.01));
  });

  testWidgets('font family chip stores the chosen family for the part', (
    tester,
  ) async {
    final values = await _pump(tester);
    await tester.tap(find.text('DejaVu Serif'));
    await tester.pump();
    expect(values['Farth_FatherNo_NameFontFamily'], 'DejaVu Serif');
    await tester.tap(find.text('Default').first);
    await tester.pump();
    expect(values.containsKey('Farth_FatherNo_NameFontFamily'), isFalse);
  });

  testWidgets('switching part edits that part\'s keys, bold and align work', (
    tester,
  ) async {
    final values = await _pump(tester);
    await tester.tap(find.text('Ring number'));
    await tester.pump();
    // Bold is three-state: Default (no override) / Bold / Regular.
    expect(values.containsKey('Farth_FatherNo_RingBold'), isFalse);
    await tester.tap(find.text('Bold').last);
    await tester.pump();
    expect(values['Farth_FatherNo_RingBold'], 'true');
    await tester.tap(find.text('Regular'));
    await tester.pump();
    expect(values['Farth_FatherNo_RingBold'], 'false');
    await tester.tap(find.text('Default').last);
    await tester.pump();
    expect(values.containsKey('Farth_FatherNo_RingBold'), isFalse);
    await tester.tap(find.byIcon(Icons.format_align_right_rounded));
    await tester.pump();
    expect(values['Farth_FatherNo_RingHAlign'], 'Right');
    // Tapping the selected alignment again clears it.
    await tester.tap(find.byIcon(Icons.format_align_right_rounded));
    await tester.pump();
    expect(values.containsKey('Farth_FatherNo_RingHAlign'), isFalse);
    expect(values.keys.where((k) => k.contains('_Name')), isEmpty);
  });

  testWidgets('word and paragraph spacing sliders store their own keys', (
    tester,
  ) async {
    final values = await _pump(tester);
    await tester.scrollUntilVisible(
      find.text('Paragraph spacing'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Word spacing'), findsOneWidget);
    // Sliders in order: size, move sideways, move up/down, line, word, paragraph.
    await tester.drag(find.byType(Slider).last, const Offset(40, 0));
    await tester.pump();
    expect(
      values.keys.where((k) => k.endsWith('NameParagraphGap')),
      hasLength(1),
    );
    expect(values.keys.where((k) => k.endsWith('NameWordGap')), isEmpty);
  });

  testWidgets('reset clears only the selected part', (tester) async {
    final values = await _pump(
      tester,
      initial: {
        'Farth_FatherNo_NameFontSize': '14',
        'Farth_FatherNo_NameBold': 'true',
        'Farth_FatherNo_InfoFontSize': '9',
      },
    );
    await tester.scrollUntilVisible(
      find.text('Reset to default'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Reset to default'));
    await tester.pump();
    expect(values.keys, ['Farth_FatherNo_InfoFontSize']);
  });

  testWidgets('parts the template lacks are not offered', (tester) async {
    await _pump(
      tester,
      catalog: PedigreeStyleCatalog.fromParameterNames([
        'Farth_FatherNo_NameFontSize',
        'Farth_FatherNo_NameFontFamily',
      ]),
    );
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Ring number'), findsNothing);
    expect(find.text('Description'), findsNothing);
    expect(find.text('Regular'), findsNothing);
  });

  test('fonts offered are exactly the provider\'s installed fonts', () {
    expect(kPedigreeFontFamilies, [
      'Mada',
      'Cairo',
      'Arial',
      'Tahoma',
      'DejaVu Sans',
      'DejaVu Serif',
    ]);
  });

  test('slider ranges stay inside the provider\'s documented limits', () {
    expect(kPedigreeTextRanges[PedigreeTextProperty.fontSize], (4.0, 40.0));
    expect(kPedigreeTextRanges[PedigreeTextProperty.offsetX], (-50.0, 50.0));
    expect(kPedigreeTextRanges[PedigreeTextProperty.offsetY], (-50.0, 50.0));
    expect(kPedigreeTextRanges[PedigreeTextProperty.lineGap], (-5.0, 20.0));
    expect(kPedigreeTextRanges[PedigreeTextProperty.wordGap], (0.0, 8.0));
    expect(kPedigreeTextRanges[PedigreeTextProperty.paragraphGap], (0.0, 20.0));
  });

  test('clampToRanges pulls old out-of-range values into the limits', () {
    final clamped = PedigreeTextStyleKeys.clampToRanges({
      'Farth_FatherNo_NameOffsetX': '-60',
      'Farth_FatherNo_NameOffsetY': '55',
      'Farth_FatherNo_InfoWordGap': '-12',
      'Farth_FatherNo_InfoParagraphGap': '40',
      'Farth_FatherNo_InfoLineGap': '33',
      'Farth_FatherNo_NameFontSize': '60',
      'Farth_FatherNo_RingFontSize': '12',
      // Not numeric / not a range property: left alone.
      'Farth_FatherNo_NameFontFamily': 'Mada',
      'Farth_FatherNo_NameBold': 'true',
      'Farth_FatherNo_TextColor': '#112233',
      'Farth_FatherNo_InfoOffsetX': 'oops',
    });
    expect(clamped, {
      'Farth_FatherNo_NameOffsetX': '-50',
      'Farth_FatherNo_NameOffsetY': '50',
      'Farth_FatherNo_InfoWordGap': '0',
      'Farth_FatherNo_InfoParagraphGap': '20',
      'Farth_FatherNo_InfoLineGap': '20',
      'Farth_FatherNo_NameFontSize': '40',
      'Farth_FatherNo_RingFontSize': '12',
      'Farth_FatherNo_NameFontFamily': 'Mada',
      'Farth_FatherNo_NameBold': 'true',
      'Farth_FatherNo_TextColor': '#112233',
      'Farth_FatherNo_InfoOffsetX': 'oops',
    });
  });

  testWidgets('every provider font is offered and Mada can be picked', (
    tester,
  ) async {
    final values = await _pump(tester);
    for (final family in kPedigreeFontFamilies) {
      expect(find.text(family), findsOneWidget);
    }
    await tester.tap(find.text('Mada'));
    await tester.pump();
    expect(values['Farth_FatherNo_NameFontFamily'], 'Mada');
  });

  testWidgets('negative slider values keep the minus sign in front', (
    tester,
  ) async {
    await _pump(
      tester,
      initial: {
        'Farth_FatherNo_NameOffsetX': '-50',
        'Farth_FatherNo_NameLineGap': '-5',
      },
    );
    await tester.scrollUntilVisible(
      find.text('Line spacing'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    // The mark (U+200E) in front of the digits is what keeps "-50" from
    // showing as "50-" in a right-to-left layout.
    for (final text in ['‎-50', '‎-5']) {
      final label = tester.widget<Text>(find.text(text));
      expect(label.textDirection, TextDirection.ltr, reason: text);
    }
  });

  testWidgets('scrolling the panel never sets a style value', (tester) async {
    final values = await _pump(tester);
    await tester.drag(
      find.byType(Scrollable).first,
      const Offset(0, -300),
    );
    await tester.pump();
    await tester.drag(
      find.byType(Scrollable).first,
      const Offset(0, 300),
    );
    await tester.pump();
    expect(values, isEmpty);
  });

  testWidgets('a saved value outside the new limits still renders', (
    tester,
  ) async {
    await _pump(
      tester,
      initial: {
        'Farth_FatherNo_NameOffsetX': '-60',
        'Farth_FatherNo_NameWordGap': '-12',
        'Farth_FatherNo_NameParagraphGap': '40',
        'Farth_FatherNo_NameLineGap': '33',
        'Farth_FatherNo_NameFontSize': '60',
      },
    );
    await tester.scrollUntilVisible(
      find.text('Paragraph spacing'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });
}
