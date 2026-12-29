import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_text_style.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_tree_model.dart';
import 'package:pigeon_planet/features/pedigrees/view/widgets/pedigree_tree_inline_card.dart';
import 'package:pigeon_planet/features/pedigrees/viewmodel/pedigree_tree_cubit.dart';

class _FakeTreeCubit extends Cubit<PedigreeTreeState>
    implements PedigreeTreeCubit {
  _FakeTreeCubit() : super(const PedigreeTreeState());

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  group('PedigreeTextPreview.fromValues', () {
    const base = 'Farth_FatherNo';

    test('is empty while no Font tab option is set', () {
      final preview = PedigreeTextPreview.fromValues(
        const {},
        base,
        PedigreeTextPart.name,
      );
      expect(preview.isEmpty, isTrue);
    });

    test('reads size, font, bold and alignment of the chosen part only', () {
      final preview = PedigreeTextPreview.fromValues(
        const {
          'Farth_FatherNo_NameFontSize': '16',
          'Farth_FatherNo_NameFontFamily': 'Cairo',
          'Farth_FatherNo_NameBold': 'true',
          'Farth_FatherNo_NameHAlign': 'Center',
          'Farth_FatherNo_InfoFontSize': '30',
        },
        base,
        PedigreeTextPart.name,
      );
      expect(preview.fontSize, 16);
      expect(preview.fontFamily, 'Cairo');
      expect(preview.bold, isTrue);
      expect(preview.hAlign, 'Center');
    });

    test('"false" is regular, anything else unknown is ignored', () {
      final preview = PedigreeTextPreview.fromValues(
        const {
          'Farth_FatherNo_RingBold': 'false',
          'Farth_FatherNo_RingHAlign': 'Diagonal',
          'Farth_FatherNo_RingFontSize': 'big',
        },
        base,
        PedigreeTextPart.ring,
      );
      expect(preview.bold, isFalse);
      expect(preview.hAlign, isNull);
      expect(preview.fontSize, isNull);
    });
  });

  group('PedigreeInlineEditableTreeCard shows the Font tab choices', () {
    Future<void> pump(
      WidgetTester tester, {
      PedigreeTextPreview? name,
      PedigreeTextPreview? ring,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: PedigreeInlineEditableTreeCard(
                treeKey: 't',
                position: 'f',
                node: const PedigreeNode(
                  position: 'f',
                  ringNumber: 'NL 18-1392049',
                  name: 'Amazing Harry',
                ),
                selected: false,
                width: 200,
                height: 80,
                cubit: _FakeTreeCubit(),
                styleNameText: name,
                styleRingText: ring,
              ),
            ),
          ),
        ),
      );
    }

    TextStyle styleOf(WidgetTester tester, String text) =>
        tester.widget<Text>(find.text(text)).style!;

    testWidgets('keeps the card look when nothing is chosen', (tester) async {
      await pump(tester);
      expect(styleOf(tester, 'Amazing Harry').fontSize, 9.5);
      expect(styleOf(tester, 'NL 18-1392049').fontFamily, 'monospace');
    });

    testWidgets('size, bold, font and alignment change the text', (
      tester,
    ) async {
      await pump(
        tester,
        name: const PedigreeTextPreview(
          fontSize: 18,
          bold: true,
          fontFamily: 'Mada',
          hAlign: 'Center',
        ),
      );
      final text = tester.widget<Text>(find.text('Amazing Harry'));
      expect(text.style!.fontSize, closeTo(9.5 * 1.5, 0.01));
      expect(text.style!.fontWeight, FontWeight.w800);
      expect(text.style!.fontFamily, 'Mada');
      expect(text.textAlign, TextAlign.center);
    });

    testWidgets('regular turns the bold ring number off', (tester) async {
      await pump(tester, ring: const PedigreeTextPreview(bold: false));
      expect(styleOf(tester, 'NL 18-1392049').fontWeight, FontWeight.w400);
    });
  });
}
