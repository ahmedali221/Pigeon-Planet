import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pigeon_planet/core/error/error_message_resolver.dart';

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

class BadgePurchaseRequested extends BadgesEvent {
  final String badgeType;
  final String? buyerNote;
  const BadgePurchaseRequested(this.badgeType, {this.buyerNote});
  @override
  List<Object?> get props => [badgeType, buyerNote];
}

// ── States ────────────────────────────────────────────────────────────────────

enum BadgesStatus { initial, loading, loaded, error, purchasing, purchaseSuccess, purchaseError }

class BadgesState extends Equatable {
  final BadgesStatus status;
  final List<BadgeAwardModel> badges;
  final List<BadgeCatalogItem> catalog;
  final List<BadgePurchaseRequestModel> myRequests;
  final String? errorMessage;
  final String? purchaseErrorMessage;

  const BadgesState({
    this.status = BadgesStatus.initial,
    this.badges = const [],
    this.catalog = const [],
    this.myRequests = const [],
    this.errorMessage,
    this.purchaseErrorMessage,
  });

  /// Catalog entries the profile hasn't earned/purchased yet.
  List<BadgeCatalogItem> get unearnedCatalog => catalog
      .where((c) => !badges.any((b) => b.badgeType == c.badgeType))
      .toList();

  /// The active (pending) purchase request for a badge type, if any.
  BadgePurchaseRequestModel? pendingRequestFor(String badgeType) {
    for (final r in myRequests) {
      if (r.badgeType == badgeType && r.isPending) return r;
    }
    return null;
  }

  /// The most recent rejected request for a badge type, if any and not
  /// superseded by a newer pending one.
  BadgePurchaseRequestModel? lastRejectedRequestFor(String badgeType) {
    BadgePurchaseRequestModel? found;
    for (final r in myRequests) {
      if (r.badgeType != badgeType || !r.isRejected) continue;
      if (found == null || r.created.compareTo(found.created) > 0) found = r;
    }
    return found;
  }

  BadgesState copyWith({
    BadgesStatus? status,
    List<BadgeAwardModel>? badges,
    List<BadgeCatalogItem>? catalog,
    List<BadgePurchaseRequestModel>? myRequests,
    String? errorMessage,
    String? purchaseErrorMessage,
    bool clearError = false,
    bool clearPurchaseError = false,
  }) =>
      BadgesState(
        status: status ?? this.status,
        badges: badges ?? this.badges,
        catalog: catalog ?? this.catalog,
        myRequests: myRequests ?? this.myRequests,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
        purchaseErrorMessage: clearPurchaseError
            ? null
            : (purchaseErrorMessage ?? this.purchaseErrorMessage),
      );

  @override
  List<Object?> get props => [
        status,
        badges,
        catalog,
        myRequests,
        errorMessage,
        purchaseErrorMessage,
      ];
}

// ── Bloc ──────────────────────────────────────────────────────────────────────

class BadgesBloc extends Bloc<BadgesEvent, BadgesState> {
  final PointsRemoteDataSource _datasource;

  BadgesBloc({required PointsRemoteDataSource datasource})
      : _datasource = datasource,
        super(const BadgesState()) {
    on<BadgesLoadRequested>(_onLoad);
    on<BadgePurchaseRequested>(_onPurchase);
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
        _datasource.fetchMyBadgePurchaseRequests(),
      ]);
      emit(state.copyWith(
        status: BadgesStatus.loaded,
        badges: results[0] as List<BadgeAwardModel>,
        catalog: results[1] as List<BadgeCatalogItem>,
        myRequests: results[2] as List<BadgePurchaseRequestModel>,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: BadgesStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onPurchase(
    BadgePurchaseRequested event,
    Emitter<BadgesState> emit,
  ) async {
    emit(state.copyWith(
      status: BadgesStatus.purchasing,
      clearPurchaseError: true,
    ));
    try {
      await _datasource.createBadgePurchaseRequest(
        event.badgeType,
        buyerNote: event.buyerNote,
      );
      emit(state.copyWith(status: BadgesStatus.purchaseSuccess));
      add(const BadgesLoadRequested());
    } catch (e) {
      emit(state.copyWith(
        status: BadgesStatus.purchaseError,
        purchaseErrorMessage: resolveErrorMessage(e),
      ));
    }
  }
}
