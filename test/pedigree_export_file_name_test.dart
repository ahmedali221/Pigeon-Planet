import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_export_file_name.dart';

void main() {
  group('sanitizePedigreeExportFileName', () {
    test('keeps a user-selected readable file name', () {
      expect(
        sanitizePedigreeExportFileName(
          'Blue champion 2026',
          fallback: 'pedigree',
        ),
        'Blue champion 2026',
      );
    });

    test('removes a supplied export extension', () {
      expect(
        sanitizePedigreeExportFileName('My pedigree.PDF', fallback: 'pedigree'),
        'My pedigree',
      );
    });

    test('replaces characters that are unsafe in file names', () {
      expect(
        sanitizePedigreeExportFileName(
          r'EG/2026:champion*',
          fallback: 'pedigree',
        ),
        'EG_2026_champion_',
      );
    });

    test('uses the fallback for an empty name', () {
      expect(
        sanitizePedigreeExportFileName('   ', fallback: 'pedigree_EG_1'),
        'pedigree_EG_1',
      );
    });

    test('makes reserved Windows names portable', () {
      expect(
        sanitizePedigreeExportFileName('CON', fallback: 'pedigree'),
        'pedigree_CON',
      );
    });
  });
}
