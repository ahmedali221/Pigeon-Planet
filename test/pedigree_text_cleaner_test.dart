import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/core/locale/locale_service.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_text_cleaner.dart';
import 'package:pigeon_planet/features/pedigrees/view/widgets/pedigree_clean_text_button.dart';

final _nbsp = String.fromCharCode(0xA0);
final _zeroWidthSpace = String.fromCharCode(0x200B);
final _zeroWidthJoiner = String.fromCharCode(0x200D);

void main() {
  group('cleanPedigreeText', () {
    test('drops empty lines and trims each line', () {
      expect(cleanPedigreeText('  a  \n\n   \n b\n\n'), 'a\nb');
    });

    test('collapses repeated spaces, tabs and non-breaking spaces', () {
      expect(
        cleanPedigreeText('one   two\t\tthree$_nbsp$_nbsp' 'four'),
        'one two three four',
      );
    });

    test('normalises Windows line endings and zero-width spaces', () {
      expect(cleanPedigreeText('a\r\n\r\nb$_zeroWidthSpace\rc'), 'a\nb\nc');
    });

    test('keeps zero-width joiners used by Arabic shaping', () {
      final text = 'ك$_zeroWidthJoinerتاب';
      expect(cleanPedigreeText(text), text);
    });

    test('is idempotent and keeps clean text unchanged', () {
      const clean = 'سطر أول\nسطر ثاني';
      expect(cleanPedigreeText(clean), clean);
      expect(cleanPedigreeText(cleanPedigreeText('x  \n\n y')), 'x\ny');
    });

    test('empty and whitespace-only text becomes empty', () {
      expect(cleanPedigreeText(''), '');
      expect(cleanPedigreeText(' \n\t \n'), '');
    });
  });

  group('PedigreeCleanTextButton', () {
    setUp(() => LocaleService.setLocale(const Locale('en')));
    tearDown(() => LocaleService.setLocale(const Locale('ar')));

    testWidgets('is enabled for dirty text, cleans on tap, then disables', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'a\n\n\n b  c');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: PedigreeCleanTextButton(controller: controller)),
        ),
      );
      final button = find.bySubtype<TextButton>();
      expect(tester.widget<TextButton>(button).onPressed, isNotNull);
      await tester.tap(button);
      await tester.pump();
      expect(controller.text, 'a\nb c');
      expect(tester.widget<TextButton>(button).onPressed, isNull);
    });
  });
}
