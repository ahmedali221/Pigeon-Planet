import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/locale/locale_service.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_rich_text.dart';
import 'package:pigeon_planet/features/pedigrees/view/widgets/pedigree_rich_text_editor.dart';

const _plain = 'Winner 1st Club 620km\n2nd Nat Ace Pigeon\n3rd Derby';

void main() {
  setUp(() => LocaleService.setLocale(const Locale('en')));

  group('PedigreeRichText', () {
    test('fromPlain splits lines and words and drops blank lines', () {
      final doc = PedigreeRichText.fromPlain('a  b\n\n  c \r\nd e');
      expect(doc.lines.map((l) => l.map((w) => w.text).toList()), [
        ['a', 'b'],
        ['c'],
        ['d', 'e'],
      ]);
      expect(doc.hasStyle, isFalse);
    });

    test('toJson merges same-style neighbours and keeps the space', () {
      final doc = PedigreeRichText.fromPlain('Winner 1st Club')
          .withStyle({(0, 0)}, color: '#D32F2F', bold: true)
          .withStyle({(0, 1), (0, 2)}, color: '#1565C0');
      final json = jsonDecode(doc.toJson()) as Map;
      expect(json['lines'], [
        {
          'runs': [
            {'text': 'Winner ', 'color': '#D32F2F', 'bold': true},
            {'text': '1st Club', 'color': '#1565C0'},
          ],
        },
      ]);
    });

    test('unstyled words carry no colour, so the box colour applies', () {
      final doc = PedigreeRichText.fromPlain(
        'a b c',
      ).withStyle({(0, 1)}, color: '#2E7D32');
      final runs =
          (jsonDecode(doc.toJson()) as Map)['lines'][0]['runs'] as List;
      expect(runs.map((r) => (r as Map).containsKey('color')), [
        false,
        true,
        false,
      ]);
    });

    test('round trip restores every word style', () {
      final doc = PedigreeRichText.fromPlain(_plain)
          .withStyle({(0, 0)}, color: '#D32F2F', bold: true)
          .withStyle({(1, 0), (1, 1), (1, 2), (1, 3)}, color: '#7B1FA2');
      final back = PedigreeRichText.tryParse(doc.toJson(), _plain)!;
      expect(back.lines[0][0].color, '#D32F2F');
      expect(back.lines[0][0].bold, isTrue);
      expect(back.lines[0][1].color, isNull);
      expect(back.lines[1].every((w) => w.color == '#7B1FA2'), isTrue);
      expect(back.toJson(), doc.toJson());
    });

    test('tryParse ignores spacing/blank-line differences', () {
      final doc = PedigreeRichText.fromPlain(
        _plain,
      ).withStyle({(2, 0)}, color: '#D32F2F');
      expect(
        PedigreeRichText.tryParse(
          doc.toJson(),
          'Winner   1st Club 620km\n\n'
          '2nd Nat Ace Pigeon\r\n3rd   Derby',
        ),
        isNotNull,
      );
    });

    test('tryParse rejects a stale or malformed document', () {
      final json = PedigreeRichText.fromPlain(
        _plain,
      ).withStyle({(0, 0)}, color: '#D32F2F').toJson();
      expect(PedigreeRichText.tryParse(json, '$_plain\n4th'), isNull);
      expect(PedigreeRichText.tryParse(json, 'Winner 1st Club'), isNull);
      expect(PedigreeRichText.tryParse('not json', _plain), isNull);
      expect(PedigreeRichText.tryParse('{"lines": 3}', _plain), isNull);
      expect(PedigreeRichText.tryParse(null, _plain), isNull);
      expect(PedigreeRichText.tryParse(json, ''), isNull);
    });

    test('Arabic words survive the round trip', () {
      const arabic = 'سباق الحمام الزاجل\nالمركز الأول';
      final doc = PedigreeRichText.fromPlain(
        arabic,
      ).withStyle({(0, 0), (0, 1)}, color: '#D32F2F', bold: true);
      final back = PedigreeRichText.tryParse(doc.toJson(), arabic)!;
      expect(back.lines[0][0].bold, isTrue);
      expect(back.lines[1][0].color, isNull);
    });

    test('pedigreeRichTextKey', () {
      expect(pedigreeRichTextKey('Father_Info'), 'Father_Info_RichText');
    });
  });

  group('PedigreeRichTextEditor', () {
    Future<List<String>> pump(
      WidgetTester tester, {
      String plain = _plain,
      String? initial,
    }) async {
      final emitted = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 420,
              child: PedigreeRichTextEditor(
                plainText: plain,
                initialJson: initial,
                onChanged: emitted.add,
              ),
            ),
          ),
        ),
      );
      return emitted;
    }

    testWidgets('swatches are disabled until a word is selected', (
      tester,
    ) async {
      final emitted = await pump(tester);
      await tester.tap(find.byKey(const Key('rich_swatch_D32F2F')));
      await tester.pump();
      expect(emitted, isEmpty);
    });

    testWidgets('tap word + colour emits rich JSON and clears selection', (
      tester,
    ) async {
      final emitted = await pump(tester);
      await tester.tap(find.byKey(const Key('rich_word_0_0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('rich_swatch_D32F2F')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('rich_word_0_0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('rich_bold')));
      await tester.pump();

      expect(emitted, hasLength(2));
      final last = PedigreeRichText.tryParse(emitted.last, _plain)!;
      expect(last.lines[0][0].color, '#D32F2F');
      expect(last.lines[0][0].bold, isTrue);
      expect(last.lines[0][1].hasStyle, isFalse);
    });

    testWidgets('line number selects the whole line', (tester) async {
      final emitted = await pump(tester);
      await tester.tap(find.byKey(const Key('rich_line_1')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('rich_swatch_2E7D32')));
      await tester.pump();

      final doc = PedigreeRichText.tryParse(emitted.single, _plain)!;
      expect(doc.lines[1].every((w) => w.color == '#2E7D32'), isTrue);
      expect(doc.lines[0].any((w) => w.hasStyle), isFalse);
    });

    testWidgets('clear all reports an empty value', (tester) async {
      final seeded = PedigreeRichText.fromPlain(
        _plain,
      ).withStyle({(0, 0)}, color: '#D32F2F').toJson();
      final emitted = await pump(tester, initial: seeded);
      await tester.tap(find.byKey(const Key('rich_reset')));
      await tester.pump();
      expect(emitted, ['']);
    });

    testWidgets('a stale saved value starts from the plain words', (
      tester,
    ) async {
      final stale = PedigreeRichText.fromPlain(
        'old text',
      ).withStyle({(0, 0)}, color: '#D32F2F').toJson();
      final emitted = await pump(tester, initial: stale);
      expect(find.text('Winner'), findsOneWidget);
      // Reset stays disabled: nothing is styled.
      await tester.tap(find.byKey(const Key('rich_reset')));
      await tester.pump();
      expect(emitted, isEmpty);
    });

    testWidgets('empty description shows a hint instead of words', (
      tester,
    ) async {
      await pump(tester, plain: '  ');
      expect(find.textContaining('Add a description'), findsOneWidget);
    });
  });
}
