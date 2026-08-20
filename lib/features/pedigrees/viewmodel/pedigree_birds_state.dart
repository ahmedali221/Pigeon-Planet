import 'package:equatable/equatable.dart';

import '../model/pedigree_bird_model.dart';

enum PedigreeBirdsStatus { initial, loading, loaded, saving, error }

class PedigreeBirdsState extends Equatable {
  final PedigreeBirdsStatus status;
  final List<PedigreeBirdModel> birds;
  final String nameFilter;
  final String ringFilter;
  final String statusFilter;
  final String colourFilter;
  final String searchFilter;
  final String sexFilter;
  final String? errorMessage;
  // Bumped after a successful save/delete so listeners can react (e.g. pop).
  final int saveTick;
  // The bird returned by the most recent successful create/update — lets a
  // listener (e.g. the post-save "what next?" chooser) act on it without a
  // separate fetch.
  final PedigreeBirdModel? lastSavedBird;

  const PedigreeBirdsState({
    this.status = PedigreeBirdsStatus.initial,
    this.birds = const [],
    this.nameFilter = '',
    this.ringFilter = '',
    this.statusFilter = '',
    this.colourFilter = '',
    this.searchFilter = '',
    this.sexFilter = '',
    this.errorMessage,
    this.saveTick = 0,
    this.lastSavedBird,
  });

  bool get isBusy =>
      status == PedigreeBirdsStatus.loading ||
      status == PedigreeBirdsStatus.saving;

  bool get hasActiveFilters =>
      nameFilter.isNotEmpty ||
      ringFilter.isNotEmpty ||
      statusFilter.isNotEmpty ||
      colourFilter.isNotEmpty ||
      searchFilter.isNotEmpty ||
      sexFilter.isNotEmpty;

  PedigreeBirdsState copyWith({
    PedigreeBirdsStatus? status,
    List<PedigreeBirdModel>? birds,
    String? nameFilter,
    String? ringFilter,
    String? statusFilter,
    String? colourFilter,
    String? searchFilter,
    String? sexFilter,
    String? errorMessage,
    bool clearError = false,
    int? saveTick,
    PedigreeBirdModel? lastSavedBird,
  }) {
    return PedigreeBirdsState(
      status: status ?? this.status,
      birds: birds ?? this.birds,
      nameFilter: nameFilter ?? this.nameFilter,
      ringFilter: ringFilter ?? this.ringFilter,
      statusFilter: statusFilter ?? this.statusFilter,
      colourFilter: colourFilter ?? this.colourFilter,
      searchFilter: searchFilter ?? this.searchFilter,
      sexFilter: sexFilter ?? this.sexFilter,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      saveTick: saveTick ?? this.saveTick,
      lastSavedBird: lastSavedBird ?? this.lastSavedBird,
    );
  }

  @override
  List<Object?> get props => [
    status,
    birds,
    nameFilter,
    ringFilter,
    statusFilter,
    colourFilter,
    searchFilter,
    sexFilter,
    errorMessage,
    saveTick,
    lastSavedBird,
  ];
}
