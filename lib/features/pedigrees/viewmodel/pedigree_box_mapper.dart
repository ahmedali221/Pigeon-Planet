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
  // Max ancestor path length the backend accepts (generation depth 6).
  static const int maxGeneration = 5;

  /// Returns `path (lowercase f/m) → box`. Positions with no detected box are
  /// simply absent.
  static Map<String, PedigreeBox> mapToPositions(List<PedigreeBox> boxes) {
    if (boxes.isEmpty) return {};

    final columns = _clusterColumns(boxes);
    if (columns.isEmpty) return {};

    final result = <String, PedigreeBox>{};
    for (int gen = 0; gen < columns.length && gen <= maxGeneration; gen++) {
      final column = [...columns[gen]]
        ..sort((a, b) => a.centerY.compareTo(b.centerY));
      final slots = PedigreeNode.positionsForGeneration(gen);
      for (int i = 0; i < column.length && i < slots.length; i++) {
        result[slots[i]] = column[i];
      }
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
