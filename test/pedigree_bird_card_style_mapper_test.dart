import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/pedigrees/model/pedigree_card_style_fields.dart';

void main() {
  const style = {'name_BackColor': '#123456', 'ring_TextColor': '#ABCDEF'};

  test('same bird colours map to father and grandfather positions', () {
    expect(PedigreeBirdCardStyleMapper.toPositionKeys('f', style), {
      'Father_Name_BackColor': '#123456',
      'Farth_FatherNo_TextColor': '#ABCDEF',
    });
    expect(PedigreeBirdCardStyleMapper.toPositionKeys('ff', style), {
      'Father1_Name_BackColor': '#123456',
      'Father1_NO_TextColor': '#ABCDEF',
    });
  });

  test('position keys read back as the bird card style', () {
    final values = {
      'Father1_Name_BackColor': '#123456',
      'Father1_NO_TextColor': '#ABCDEF',
      'Mother1_Name_BackColor': '#000000',
    };
    expect(PedigreeBirdCardStyleMapper.fromPositionKeys('ff', values), style);
  });

  test('unknown parts and roles are ignored', () {
    expect(
      PedigreeBirdCardStyleMapper.toPositionKeys('m', {
        'wing_BackColor': '#111111',
        'name_BoxShape': 'Round',
      }),
      isEmpty,
    );
  });

  test('position keys cover every part and colour role', () {
    final keys = PedigreeBirdCardStyleMapper.positionKeys('');
    expect(keys, contains('Farth_No_BorderColor'));
    expect(keys, contains('Esmah_FullNo_TextColor'));
    expect(keys.length, 12);
  });
}
