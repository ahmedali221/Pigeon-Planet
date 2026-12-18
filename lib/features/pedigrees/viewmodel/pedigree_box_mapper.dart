import '../model/pedigree_tree_model.dart';

/// A detected OCR box paired with its geometry, ready to place on the tree.
class PedigreeBox {
  final int index;
  final String boxId;
  final List<String> lines;
  final String? ocrError;
  // Normalized bounding box (0..1) relative to the previewed image.
  final double x0;
  final double y0;
  final double x1;
  final double y1;

  const PedigreeBox({
    required this.index,
    required this.boxId,
    required this.lines,
    required this.ocrError,
    required this.x0,
    required this.y0,
    required this.x1,
    required this.y1,
  });

  double get centerX => (x0 + x1) / 2;
  double get centerY => (y0 + y1) / 2;
  double get width => x1 - x0;
  double get height => y1 - y0;
  double get area => width * height;

  String get ringGuess => lines.isNotEmpty ? lines.first : '';
  String get nameGuess => lines.length > 1 ? lines[1] : '';
  // Each OCR line is a distinct pedigree entry (a race result, a lineage
  // note, etc.) — joined with '\n' rather than ' ' so that boundary survives
  // into the editable description, instead of collapsing into one run-on
  // sentence the reviewer can no longer tell apart.
  String get descriptionGuess =>
      lines.length > 2 ? lines.sublist(2).join('\n') : '';

  static List<PedigreeBox> parseAll(List<dynamic> raw) {
    final boxes = <PedigreeBox>[];
    for (int i = 0; i < raw.length; i++) {
      final box = raw[i] as Map<String, dynamic>;
      final bbox = (box['bbox'] as Map<String, dynamic>?) ?? const {};
      final lines = (box['lines'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .where((s) => s.trim().isNotEmpty)
          .toList();
      boxes.add(
        PedigreeBox(
          index: i,
          boxId: box['box_id'] as String? ?? 'b${i + 1}',
          lines: lines,
          ocrError: (box['ocr_error'] as String?)?.isNotEmpty == true
              ? box['ocr_error'] as String
              : null,
          x0: (bbox['x0'] as num?)?.toDouble() ?? 0,
          y0: (bbox['y0'] as num?)?.toDouble() ?? 0,
          x1: (bbox['x1'] as num?)?.toDouble() ?? 0,
          y1: (bbox['y1'] as num?)?.toDouble() ?? 0,
        ),
      );
    }
    return boxes;
  }
}

/// Places detected boxes into pedigree positions by geometry, so the extracted
/// tree mirrors the original certificate. Reading order is fixed left→right:
/// the leftmost column is always the subject (generation 0), and each column
/// moving right is the next ancestor generation. Within a column, boxes are
/// ordered top→bottom, so the father branch is always above the mother
/// branch — matching `PedigreeNode.positionsForGeneration`'s slot order.
///
/// It is a best-effort default — the review editor lets the user reassign any
/// box to any position afterward.
class PedigreeBoxMapper {
  // Max ancestor path length the backend accepts (generation depth 10).
  static const int maxGeneration = 9;

  /// Returns `path (lowercase f/m) → box`. Positions with no detected box are
  /// simply absent.
  ///
  /// The subject is always singled out as the leftmost box first, rather
  /// than run through the same column clustering as everything else: real
  /// certificates routinely draw it closer to the generation-1 column than
  /// generation-1 is to generation-2 (a real sample measured 0.065 vs.
  /// 0.221, normalized), so folding it into the same fixed-tolerance pass
  /// merges the subject into generation 1 and drops it from the tree.
  static Map<String, PedigreeBox> mapToPositions(List<PedigreeBox> boxes) {
    if (boxes.isEmpty) return {};

    final sorted = [...boxes]..sort((a, b) => a.centerX.compareTo(b.centerX));
    final subject = _selectSubject(sorted);
    final ancestors = sorted
        .where((candidate) => candidate.index != subject.index)
        .toList();

    final result = <String, PedigreeBox>{'': subject};
    if (ancestors.isEmpty) return result;

    var columns = _clusterColumns(ancestors);
    // A single mis-detected/truncated box can land at an x-position between
    // two real columns and get counted as its own generation, which then
    // pushes every deeper generation past `maxGeneration` and silently drops
    // it from the tree. Folding the columns back down to the number of
    // ancestor generations the tree actually supports removes that box from
    // the count without losing a whole real generation to it.
    columns = _capColumnCount(columns, maxGeneration);

    for (int i = 0; i < columns.length; i++) {
      final gen = i + 1;
      if (gen > maxGeneration) break;
      final slots = PedigreeNode.positionsForGeneration(gen);
      var column = columns[i];
      if (column.length > slots.length) {
        // More candidates than real slots means some are stray artifacts
        // (a thin decorative rule, a sliver off a photo caption) rather
        // than real cells, not an extra ancestor — a real pedigree cell is
        // always substantially taller than these, so drop the shortest
        // ones instead of whichever happens to sort first by position
        // (which could just as easily cut a real entry).
        column = [...column]
          ..sort((a, b) => (b.y1 - b.y0).compareTo(a.y1 - a.y0));
        column = column.sublist(0, slots.length);
      }
      column = [...column]..sort((a, b) => a.centerY.compareTo(b.centerY));
      for (int j = 0; j < column.length && j < slots.length; j++) {
        result[slots[j]] = column[j];
      }
    }
    return result;
  }

  /// Ignores small logo/text fragments that happen to sit left of the real
  /// subject. The subject is still selected from the leftmost band, but must
  /// have dimensions comparable with the substantial boxes in that band.
  static PedigreeBox _selectSubject(List<PedigreeBox> sorted) {
    final leftEdge = sorted.first.centerX;
    final leftBand = sorted
        .where((box) => box.centerX <= leftEdge + 0.20)
        .toList();
    final maxHeight = leftBand
        .map((box) => box.height)
        .reduce((a, b) => a > b ? a : b);
    final maxArea = leftBand
        .map((box) => box.area)
        .reduce((a, b) => a > b ? a : b);
    final plausible =
        leftBand
            .where(
              (box) =>
                  box.height >= maxHeight * 0.55 && box.area >= maxArea * 0.45,
            )
            .toList()
          ..sort((a, b) => a.centerX.compareTo(b.centerX));
    return plausible.isEmpty ? sorted.first : plausible.first;
  }

  // Repeatedly merges whichever adjacent pair of columns has the smallest
  // gap between them until at most [maxColumns] remain.
  static List<List<PedigreeBox>> _capColumnCount(
    List<List<PedigreeBox>> columns,
    int maxColumns,
  ) {
    final result = [
      for (final column in columns) [...column],
    ];
    while (result.length > maxColumns) {
      var mergeAt = 0;
      var smallestGap = double.infinity;
      for (int i = 0; i < result.length - 1; i++) {
        final gap = result[i + 1].first.centerX - result[i].last.centerX;
        if (gap < smallestGap) {
          smallestGap = gap;
          mergeAt = i;
        }
      }
      result[mergeAt].addAll(result[mergeAt + 1]);
      result.removeAt(mergeAt + 1);
    }
    return result;
  }

  /// Moves [box] to [targetPath] while keeping every detected box unique.
  /// If both the source and target are occupied, their boxes are swapped.
  static Map<String, PedigreeBox> reassignBox(
    Map<String, PedigreeBox> current, {
    required PedigreeBox box,
    required String targetPath,
  }) {
    final updated = Map<String, PedigreeBox>.from(current);
    String? sourcePath;
    for (final entry in updated.entries) {
      if (entry.value.index == box.index) {
        sourcePath = entry.key;
        break;
      }
    }
    if (sourcePath == targetPath) return updated;

    final displaced = updated[targetPath];
    if (sourcePath != null) {
      if (displaced == null) {
        updated.remove(sourcePath);
      } else {
        updated[sourcePath] = displaced;
      }
    }
    updated[targetPath] = box;
    return updated;
  }

  // Greedy 1-D clustering of boxes by horizontal centre into columns.
  static List<List<PedigreeBox>> _clusterColumns(List<PedigreeBox> boxes) {
    final sorted = [...boxes]..sort((a, b) => a.centerX.compareTo(b.centerX));
    // Tolerance ~ half a typical column gap; normalized coordinates.
    const tolerance = 0.09;
    final columns = <List<PedigreeBox>>[];
    for (final box in sorted) {
      if (columns.isEmpty ||
          (box.centerX - columns.last.last.centerX).abs() > tolerance) {
        columns.add([box]);
      } else {
        columns.last.add(box);
      }
    }
    return columns;
  }

  /// Highest generation (path length) with an assigned box, floored so the
  /// grid always shows at least the subject + parents.
  static int maxAssignedGeneration(Map<String, PedigreeBox> mapping) {
    var maxGen = 1;
    for (final path in mapping.keys) {
      if (path.length > maxGen) maxGen = path.length;
    }
    return maxGen > maxGeneration ? maxGeneration : maxGen;
  }
}
