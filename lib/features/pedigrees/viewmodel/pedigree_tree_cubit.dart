import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../model/pedigree_bird_model.dart';
import '../model/pedigree_birds_repository.dart';
import '../model/pedigree_tree_model.dart';

enum PedigreeTreeStatus { initial, loading, ready, saving, error }

class PedigreeTreeState extends Equatable {
  final Map<String, PedigreeTree> trees; // key = subject/root ring number
  final PedigreeTreeStatus status;
  final String? errorMessage;

  const PedigreeTreeState({
    this.trees = const {},
    this.status = PedigreeTreeStatus.initial,
    this.errorMessage,
  });

  List<PedigreeNode> get birds => trees.values
      .where((t) => t.nodes.containsKey(''))
      .map((t) => t.nodes['']!)
      .toList();

  bool get isBusy =>
      status == PedigreeTreeStatus.loading ||
      status == PedigreeTreeStatus.saving;

  PedigreeTreeState copyWith({
    Map<String, PedigreeTree>? trees,
    PedigreeTreeStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PedigreeTreeState(
      trees: trees ?? this.trees,
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [trees, status, errorMessage];
}

/// Backend-backed pedigree tree store. Replaces the former on-device
/// `pedigree_tree.json` persistence with the `/pedigrees/birds/` graph.
///
/// The position-keyed [PedigreeTree]/[PedigreeNode] view models are preserved,
/// so the tree UI is unchanged. Field mapping to the backend `PedigreeBird`:
///   ringNumber → ring_number, name → name, owner → external_owner_name,
///   gender → sex ('male'/'female'/unknown), breed → description.
/// Race results have no backend field and are not persisted (display-only).
class PedigreeTreeCubit extends Cubit<PedigreeTreeState> {
  final PedigreeBirdsRepository _repository;

  PedigreeTreeCubit(this._repository) : super(const PedigreeTreeState()) {
    load();
  }

  // ── Load / assembly ─────────────────────────────────────────────────────────

  Future<void> load() async {
    emit(state.copyWith(status: PedigreeTreeStatus.loading, clearError: true));
    final result = await _repository.listAllBirds();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: PedigreeTreeStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (birds) => emit(
        PedigreeTreeState(
          status: PedigreeTreeStatus.ready,
          trees: _assembleTrees(birds),
        ),
      ),
    );
  }

  // Every bird gets its own subject-rooted tree (walked up its father/mother
  // chain), keyed by its own ring number — so any bird (not just ones nobody
  // else references as a parent) can be looked up and shown as a tree. This
  // is what lets `PedigreeBirdDetailPage`'s "شجرة النسب" button and the PPS
  // tab's tree view share the exact same tree for the same bird.
  Map<String, PedigreeTree> _assembleTrees(List<PedigreeBirdModel> birds) {
    final byId = {for (final b in birds) b.id: b};

    final trees = <String, PedigreeTree>{};
    for (final bird in birds) {
      if (bird.ringNumber.trim().isEmpty) continue;
      final nodes = <String, PedigreeNode>{};
      _walk(bird, '', byId, nodes, <int>{});
      trees[bird.ringNumber] = PedigreeTree(nodes: nodes);
    }
    return trees;
  }

  void _walk(
    PedigreeBirdModel bird,
    String position,
    Map<int, PedigreeBirdModel> byId,
    Map<String, PedigreeNode> out,
    Set<int> seen,
  ) {
    if (position.length > 6) return; // Generation 6 cap
    if (seen.contains(bird.id)) return; // cycle guard
    seen.add(bird.id);
    out[position] = _birdToNode(bird, position);

    final father = bird.father != null ? byId[bird.father] : null;
    final mother = bird.mother != null ? byId[bird.mother] : null;
    if (father != null) _walk(father, '${position}f', byId, out, {...seen});
    if (mother != null) _walk(mother, '${position}m', byId, out, {...seen});
  }

  PedigreeNode _birdToNode(PedigreeBirdModel bird, String position) {
    return PedigreeNode(
      position: position,
      ringNumber: bird.ringNumber,
      name: bird.name.isEmpty ? null : bird.name,
      owner: bird.externalOwnerName.isEmpty ? null : bird.externalOwnerName,
      photo: bird.photo.isEmpty ? null : bird.photo,
      gender: bird.sex == 'male'
          ? 'male'
          : bird.sex == 'female'
          ? 'female'
          : null,
      breed: bird.description.isEmpty ? null : bird.description,
      notes: bird.notes.isEmpty ? null : bird.notes,
      birdId: bird.id,
    );
  }

  // ── Mutations (public API preserved from the old file-based cubit) ────────────

  /// Persists an entire wizard-built tree, then reloads the graph.
  Future<void> saveTree(PedigreeTree tree) async {
    final root = tree.nodes[''];
    if (root == null || root.ringNumber.trim().isEmpty) return;
    await _syncNodes(tree.nodes);
  }

  /// Creates/updates one node within a tree, then reloads the graph.
  Future<void> upsertNode(String treeKey, PedigreeNode node) async {
    final current = state.trees[treeKey];
    if (current == null) return;
    final merged = {...current.nodes, node.position: node};
    await _syncNodes(merged);
  }

  /// Removes a node and its ancestor branch, then reloads the graph.
  Future<void> removeNode(String treeKey, String position) async {
    final current = state.trees[treeKey];
    if (current == null) return;

    // Delete the node and everything above it in that branch (positions that
    // start with `position`), deepest first so parents outlive children.
    final toDelete =
        current.nodes.entries.where((e) => e.key.startsWith(position)).toList()
          ..sort((a, b) => b.key.length.compareTo(a.key.length));

    emit(state.copyWith(status: PedigreeTreeStatus.saving, clearError: true));
    for (final entry in toDelete) {
      final id = entry.value.birdId;
      if (id == null) continue;
      final result = await _repository.deleteBird(id);
      final failure = result.fold<Failure?>((f) => f, (_) => null);
      if (failure != null) {
        emit(
          state.copyWith(
            status: PedigreeTreeStatus.error,
            errorMessage: failure.message,
          ),
        );
        return;
      }
    }
    await load();
  }

  /// Deletes every bird in a tree, then reloads the graph.
  Future<void> deleteTree(String treeKey) async {
    final current = state.trees[treeKey];
    if (current == null) return;

    final ids = current.nodes.values
        .map((n) => n.birdId)
        .whereType<int>()
        .toList();

    emit(state.copyWith(status: PedigreeTreeStatus.saving, clearError: true));
    for (final id in ids) {
      final result = await _repository.deleteBird(id);
      final failure = result.fold<Failure?>((f) => f, (_) => null);
      if (failure != null) {
        emit(
          state.copyWith(
            status: PedigreeTreeStatus.error,
            errorMessage: failure.message,
          ),
        );
        return;
      }
    }
    await load();
  }

  // ── Persistence core ──────────────────────────────────────────────────────────

  // Upserts every node bottom-up so parents exist before children link to them,
  // wiring father/mother foreign keys as it goes. Reloads on success.
  Future<void> _syncNodes(Map<String, PedigreeNode> nodes) async {
    emit(state.copyWith(status: PedigreeTreeStatus.saving, clearError: true));

    // Existing birds let us reuse a record when a ring number already exists.
    final existingResult = await _repository.listAllBirds();
    final existingByRing = existingResult.fold<Map<String, PedigreeBirdModel>>(
      (_) => {},
      (birds) => {for (final b in birds) _normalizeRing(b.ringNumber): b},
    );

    // Deepest positions first (longest strings) → parents before children.
    final positions = nodes.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));

    final positionToId = <String, int>{};

    for (final position in positions) {
      final node = nodes[position]!;
      final payload = <String, dynamic>{
        'ring_number': node.ringNumber,
        'name': node.name ?? '',
        'external_owner_name': node.owner ?? '',
        'sex': node.gender ?? 'unknown',
        'description': node.breed ?? '',
        'notes': node.notes ?? '',
        'father': positionToId['${position}f'],
        'mother': positionToId['${position}m'],
      };

      final targetId =
          node.birdId ?? existingByRing[_normalizeRing(node.ringNumber)]?.id;

      final result = targetId != null
          ? await _repository.updateBird(targetId, payload)
          : await _repository.createBird(payload);

      final bird = result.fold<PedigreeBirdModel?>((failure) {
        emit(
          state.copyWith(
            status: PedigreeTreeStatus.error,
            errorMessage: failure.message,
          ),
        );
        return null;
      }, (bird) => bird);

      if (bird == null) return; // aborted on failure
      positionToId[position] = bird.id;
    }

    await load();
  }

  // Mirrors backend normalize_ring_number: upper-case, collapse whitespace.
  String _normalizeRing(String value) => value
      .trim()
      .toUpperCase()
      .split(RegExp(r'\s+'))
      .where((s) => s.isNotEmpty)
      .join(' ');
}
