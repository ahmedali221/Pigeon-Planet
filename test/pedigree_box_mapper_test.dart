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

PedigreeBox positionedBox(
  int index, {
  required double x0,
  required double y0,
  required double x1,
  required double y1,
}) => PedigreeBox(
  index: index,
  boxId: 'b${index + 1}',
  lines: ['RING-$index'],
  ocrError: null,
  x0: x0,
  y0: y0,
  x1: x1,
  y1: y1,
);

void main() {
  test('mapToPositions ignores a small fragment left of the real subject', () {
    final fragment = positionedBox(
      0,
      x0: 0.01,
      y0: 0.02,
      x1: 0.10,
      y1: 0.10,
    );
    final subject = positionedBox(
      1,
      x0: 0.03,
      y0: 0.30,
      x1: 0.25,
      y1: 0.70,
    );
    final father = positionedBox(
      2,
      x0: 0.35,
      y0: 0.10,
      x1: 0.55,
      y1: 0.45,
    );

    final result = PedigreeBoxMapper.mapToPositions([
      fragment,
      subject,
      father,
    ]);

    expect(result[''], same(subject));
  });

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
