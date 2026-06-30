import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../home/model/datasources/points_remote_datasource.dart';

// ── Events ────────────────────────────────────────────────────────────────────

abstract class BadgesEvent extends Equatable {
  const BadgesEvent();
  @override
  List<Object?> get props => [];
}

class BadgesLoadRequested extends BadgesEvent {
  const BadgesLoadRequested();
}

// ── States ────────────────────────────────────────────────────────────────────

enum BadgesStatus { initial, loading, loaded, error }

class BadgesState extends Equatable {
  final BadgesStatus status;
  final List<BadgeAwardModel> badges;
  final List<BadgeCatalogItem> catalog;
  final String? errorMessage;

  const BadgesState({
    this.status = BadgesStatus.initial,
    this.badges = const [],
    this.catalog = const [],
    this.errorMessage,
  });

  List<BadgeCatalogItem> get unearnedCatalog => catalog
      .where((c) => !badges.any((b) => b.badgeType == c.badgeType))
      .toList();

  BadgesState copyWith({
    BadgesStatus? status,
    List<BadgeAwardModel>? badges,
    List<BadgeCatalogItem>? catalog,
    String? errorMessage,
    bool clearError = false,
  }) =>
      BadgesState(
        status: status ?? this.status,
        badges: badges ?? this.badges,
        catalog: catalog ?? this.catalog,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props => [status, badges, catalog, errorMessage];
}

// ── Bloc ──────────────────────────────────────────────────────────────────────

class BadgesBloc extends Bloc<BadgesEvent, BadgesState> {
  final PointsRemoteDataSource _datasource;

  BadgesBloc({required PointsRemoteDataSource datasource})
      : _datasource = datasource,
        super(const BadgesState()) {
    on<BadgesLoadRequested>(_onLoad);
  }

  Future<void> _onLoad(
    BadgesLoadRequested event,
    Emitter<BadgesState> emit,
  ) async {
    emit(state.copyWith(status: BadgesStatus.loading, clearError: true));
    try {
      final results = await Future.wait([
        _datasource.fetchMyBadges(includeExpired: false),
        _datasource.fetchBadgeCatalog(),
      ]);
      emit(state.copyWith(
        status: BadgesStatus.loaded,
        badges: results[0] as List<BadgeAwardModel>,
        catalog: results[1] as List<BadgeCatalogItem>,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: BadgesStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}
