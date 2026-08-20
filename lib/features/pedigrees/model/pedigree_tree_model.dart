import 'package:equatable/equatable.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class PedigreeNode extends Equatable {
  // Position encoding: '' = subject, 'f' = father, 'm' = mother,
  // 'ff' = father's father, 'fm' = father's mother, etc. Up to 9 chars (Gen 9).
  final String position;
  final String ringNumber;
  final String? name;
  final String? owner;
  final String? photo;
  final String? gender; // 'male' | 'female' | null
  final String? breed;
  final String? notes;
  final List<String> raceResults;
  // Backend PedigreeBird primary key once persisted (null before first save).
  final int? birdId;

  const PedigreeNode({
    required this.position,
    required this.ringNumber,
    this.name,
    this.owner,
    this.photo,
    this.gender,
    this.breed,
    this.notes,
    this.raceResults = const [],
    this.birdId,
  });

  int get generation => position.length;
  String get fatherKey => '${position}f';
  String get motherKey => '${position}m';
  String get parentKey =>
      position.isEmpty ? '' : position.substring(0, position.length - 1);

  static String positionLabel(String pos) {
    if (pos.isEmpty) return localizedText(ar: 'الطائر', en: 'Bird');
    return _buildLabel(pos);
  }

  static String _buildLabel(String pos) {
    if (pos.length == 1) {
      return pos == 'f'
          ? localizedText(ar: 'الأب', en: 'Father')
          : localizedText(ar: 'الأم', en: 'Mother');
    }
    final last = pos[pos.length - 1];
    final prefix = last == 'f'
        ? localizedText(ar: 'أب ', en: "Father's ")
        : localizedText(ar: 'أم ', en: "Mother's ");
    return prefix + _buildLabel(pos.substring(0, pos.length - 1));
  }

  static String generationName(int gen) {
    return switch (gen) {
      0 => localizedText(ar: 'الطائر', en: 'Bird'),
      1 => localizedText(ar: 'الجيل الأول', en: 'First generation'),
      2 => localizedText(ar: 'الجيل الثاني', en: 'Second generation'),
      3 => localizedText(ar: 'الجيل الثالث', en: 'Third generation'),
      4 => localizedText(ar: 'الجيل الرابع', en: 'Fourth generation'),
      5 => localizedText(ar: 'الجيل الخامس', en: 'Fifth generation'),
      6 => localizedText(ar: 'الجيل السادس', en: 'Sixth generation'),
      7 => localizedText(ar: 'الجيل السابع', en: 'Seventh generation'),
      8 => localizedText(ar: 'الجيل الثامن', en: 'Eighth generation'),
      9 => localizedText(ar: 'الجيل التاسع', en: 'Ninth generation'),
      _ => localizedText(ar: 'الجيل $gen', en: 'Generation $gen'),
    };
  }

  // Slot index within a generation (f=0, m=1 at each level → binary number).
  static int slotIndex(String pos) {
    int result = 0;
    for (int i = 0; i < pos.length; i++) {
      result = result * 2 + (pos[i] == 'm' ? 1 : 0);
    }
    return result;
  }

  // All positions for a given generation in slot order.
  static List<String> positionsForGeneration(int gen) {
    if (gen == 0) return [''];
    final result = <String>[];
    for (final p in positionsForGeneration(gen - 1)) {
      result.add('${p}f');
      result.add('${p}m');
    }
    return result;
  }

  Map<String, dynamic> toJson() => {
    'position': position,
    'ringNumber': ringNumber,
    if (name != null) 'name': name,
    if (owner != null) 'owner': owner,
    if (photo != null) 'photo': photo,
    if (gender != null) 'gender': gender,
    if (breed != null) 'breed': breed,
    if (notes != null) 'notes': notes,
    'raceResults': raceResults,
    if (birdId != null) 'birdId': birdId,
  };

  factory PedigreeNode.fromJson(Map<String, dynamic> json) => PedigreeNode(
    position: json['position'] as String,
    ringNumber: json['ringNumber'] as String,
    name: json['name'] as String?,
    owner: json['owner'] as String?,
    photo: json['photo'] as String?,
    gender: json['gender'] as String?,
    breed: json['breed'] as String?,
    notes: json['notes'] as String?,
    raceResults: (json['raceResults'] as List<dynamic>? ?? [])
        .map((e) => e as String)
        .toList(),
    birdId: json['birdId'] as int?,
  );

  @override
  List<Object?> get props => [
    position,
    ringNumber,
    name,
    owner,
    photo,
    gender,
    breed,
    notes,
    raceResults,
    birdId,
  ];
}

class PedigreeTree extends Equatable {
  final Map<String, PedigreeNode> nodes;
  // The root bird's raw backend `ancestor_tree` JSON (nested father/mother,
  // see `PedigreeReviewedBirdService` backend) — non-null (possibly `{}`)
  // once the root bird has been through AI/OCR scan review, `null` for a
  // bird whose ancestors are real, FK-linked `PedigreeBird`s (the manual
  // tree editor). Kept around — not just the flattened [nodes] — so
  // re-saving a scanned tree can merge edits into it (`PedigreeTreeCubit`)
  // without dropping OCR-only fields the tree canvas doesn't expose (ring
  // code, colour, life status, dates, ...) and without creating real
  // `PedigreeBird` rows for ancestors.
  final Map<String, dynamic>? rawAncestorTree;

  const PedigreeTree({required this.nodes, this.rawAncestorTree});

  List<PedigreeNode> nodesForGeneration(int gen) =>
      nodes.values.where((n) => n.generation == gen).toList();

  int get maxGeneration {
    if (nodes.isEmpty) return 0;
    return nodes.keys.map((k) => k.length).reduce((a, b) => a > b ? a : b);
  }

  Map<String, dynamic> toJson() => {
    'nodes': nodes.map((k, v) => MapEntry(k, v.toJson())),
  };

  factory PedigreeTree.fromJson(Map<String, dynamic> json) {
    final raw = json['nodes'] as Map<String, dynamic>? ?? {};
    return PedigreeTree(
      nodes: raw.map(
        (k, v) => MapEntry(k, PedigreeNode.fromJson(v as Map<String, dynamic>)),
      ),
    );
  }

  @override
  List<Object?> get props => [nodes, rawAncestorTree];
}
