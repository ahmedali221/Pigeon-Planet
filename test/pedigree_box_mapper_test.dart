import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon_planet/features/pedigrees/viewmodel/pedigree_box_mapper.dart';

PedigreeBox box(int index) => PedigreeBox(
  index: index,
  boxId: 'b${index + 1}',
  lines: ['RING-$index'],
  ocrError: null,
  x0: index * 0.1,
  y0: 0,
  x1: index * 0.1 + 0.05,
  y1: 0.05,
);

void main() {
  test('reassignBox swaps occupied positions without duplicating boxes', () {
    final first = box(0);
    final second = box(1);

    final result = PedigreeBoxMapper.reassignBox(
      {'': first, 'f': second},
      box: second,
      targetPath: '',
    );

    expect(result[''], same(second));
    expect(result['f'], same(first));
    expect(result.values.toSet(), hasLength(2));
  });

  test('reassignBox moves into an empty position and clears its source', () {
    final first = box(0);

    final result = PedigreeBoxMapper.reassignBox(
      {'': first},
      box: first,
      targetPath: 'm',
    );

    expect(result, {'m': first});
  });

  test('reassignBox maps a previously unassigned box', () {
    final first = box(0);
    final unassigned = box(1);

    final result = PedigreeBoxMapper.reassignBox(
      {'': first},
      box: unassigned,
      targetPath: 'f',
    );

    expect(result[''], same(first));
    expect(result['f'], same(unassigned));
  });
}
