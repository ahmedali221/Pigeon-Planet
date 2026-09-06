import 'pedigree_bird_model.dart';
import 'pedigree_birds_repository.dart';

/// Recursive ancestor/descendant birthday-chain walker backing the pedigree
/// bird form's "birthday must be after every ancestor and before every
/// descendant" rule — mirrors the backend's recursive
/// `_ancestor_birthday_conflicts`/`_validate_descendants`
/// (`PedigreeBirdValidator`, services.py).
///
/// Extracted out of `PedigreeBirdFormPage` (which only wires this to
/// `BuildContext`/localized error text) so the walk — network I/O via the
/// repository — and the comparison rule — pure — can each be unit-tested
/// without a widget.
class PedigreeBirthdayChainValidator {
  final PedigreeBirdsRepository repository;

  const PedigreeBirthdayChainValidator(this.repository);

  /// Walks father/mother links upward from [fatherId]/[motherId], collecting
  /// every ancestor's birthday. Depth-capped and cycle-guarded, same as the
  /// backend.
  Future<List<String>> collectAncestorBirthdays(
    int? fatherId,
    int? motherId, {
    Set<int>? visited,
    int depth = 0,
  }) async {
    if (depth > 20) return const []; // safety cap; backend also blocks cycles.
    visited ??= <int>{};
    final birthdays = <String>[];
    for (final parentId in [fatherId, motherId]) {
      if (parentId == null || !visited.add(parentId)) continue;
      final result = await repository.getBird(parentId);
      final parent = result.fold((_) => null, (bird) => bird);
      if (parent == null) continue;
      if (parent.birthday != null) birthdays.add(parent.birthday!);
      birthdays.addAll(
        await collectAncestorBirthdays(
          parent.father,
          parent.mother,
          visited: visited,
          depth: depth + 1,
        ),
      );
    }
    return birthdays;
  }

  /// Walks father/mother links downward (birds that reference [birdId] as a
  /// parent), collecting every descendant's birthday.
  Future<List<String>> collectDescendantBirthdays(
    int birdId, {
    Set<int>? visited,
    int depth = 0,
  }) async {
    visited ??= <int>{};
    if (depth > 20 || !visited.add(birdId)) return const [];

    final fatherRes = await repository.listAllBirds(
      filters: {'father': birdId},
    );
    final motherRes = await repository.listAllBirds(
      filters: {'mother': birdId},
    );
    final children = <PedigreeBirdModel>[
      ...fatherRes.fold((_) => const <PedigreeBirdModel>[], (b) => b),
      ...motherRes.fold((_) => const <PedigreeBirdModel>[], (b) => b),
    ];

    final birthdays = <String>[];
    for (final child in children) {
      if (child.birthday != null) birthdays.add(child.birthday!);
      birthdays.addAll(
        await collectDescendantBirthdays(
          child.id,
          visited: visited,
          depth: depth + 1,
        ),
      );
    }
    return birthdays;
  }

  /// True when [birthday] does not fall strictly after every ancestor
  /// birthday — i.e. the bird would be born on or before one of its own
  /// ancestors.
  static bool ancestorBirthdayConflicts(
    String birthday,
    List<String> ancestorBirthdays,
  ) => ancestorBirthdays.any((b) => b.compareTo(birthday) >= 0);

  /// True when [birthday] does not fall strictly before every descendant
  /// birthday — i.e. the bird would be born on or after one of its own
  /// descendants.
  static bool descendantBirthdayConflicts(
    String birthday,
    List<String> descendantBirthdays,
  ) => descendantBirthdays.any((b) => b.compareTo(birthday) <= 0);
}
