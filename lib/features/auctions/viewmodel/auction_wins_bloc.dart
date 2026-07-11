import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/auction_item_model.dart';
import '../model/auctions_repository.dart';

// ── Events ──────────────────────────────────────────────────────────────────

abstract class AuctionWinsEvent extends Equatable {
  const AuctionWinsEvent();

  @override
  List<Object?> get props => [];
}

/// Load a single won item (Auction Won page).
class AuctionWinLoadRequested extends AuctionWinsEvent {
  final int itemId;
  const AuctionWinLoadRequested(this.itemId);

  @override
  List<Object?> get props => [itemId];
}

/// Load all items the customer has won (My Wins page).
class MyWinsLoadRequested extends AuctionWinsEvent {
  const MyWinsLoadRequested();
}

/// Winner submits the deposit (عربون) proof with the chosen tier.
class DepositSubmitRequested extends AuctionWinsEvent {
  final int itemId;
  final int tierDays;
  final String paymentMethod;
  final PlatformFile proofFile;

  const DepositSubmitRequested({
    required this.itemId,
    required this.tierDays,
    required this.paymentMethod,
    required this.proofFile,
  });

  @override
  List<Object?> get props => [itemId, tierDays, paymentMethod, proofFile];
}

/// Seller approves the winner's deposit proof.
class DepositApproveRequested extends AuctionWinsEvent {
  final int proofId;
  final int itemId;
  const DepositApproveRequested({required this.proofId, required this.itemId});

  @override
  List<Object?> get props => [proofId, itemId];
}

/// Seller rejects the winner's deposit proof.
class DepositRejectRequested extends AuctionWinsEvent {
  final int proofId;
  final int itemId;
  final String? reason;
  const DepositRejectRequested({
    required this.proofId,
    required this.itemId,
    this.reason,
  });

  @override
  List<Object?> get props => [proofId, itemId, reason];
}

// ── State ───────────────────────────────────────────────────────────────────

class AuctionWinsState extends Equatable {
  final AuctionItemModel? item;
  final bool isLoading;
  final String? loadError;
  final List<AuctionItemModel> myWins;
  final bool myWinsLoading;
  final String? myWinsError;
  final bool isSubmittingDeposit;
  final String? depositError;
  final bool depositSubmitted;
  final bool isReviewing;
  final String? reviewError;
  final bool reviewCompleted;

  const AuctionWinsState({
    this.item,
    this.isLoading = false,
    this.loadError,
    this.myWins = const [],
    this.myWinsLoading = false,
    this.myWinsError,
    this.isSubmittingDeposit = false,
    this.depositError,
    this.depositSubmitted = false,
    this.isReviewing = false,
    this.reviewError,
    this.reviewCompleted = false,
  });

  AuctionWinsState copyWith({
    AuctionItemModel? item,
    bool? isLoading,
    String? loadError,
    bool clearLoadError = false,
    List<AuctionItemModel>? myWins,
    bool? myWinsLoading,
    String? myWinsError,
    bool clearMyWinsError = false,
    bool? isSubmittingDeposit,
    String? depositError,
    bool clearDepositError = false,
    bool? depositSubmitted,
    bool? isReviewing,
    String? reviewError,
    bool clearReviewError = false,
    bool? reviewCompleted,
  }) =>
      AuctionWinsState(
        item: item ?? this.item,
        isLoading: isLoading ?? this.isLoading,
        loadError: clearLoadError ? null : (loadError ?? this.loadError),
        myWins: myWins ?? this.myWins,
        myWinsLoading: myWinsLoading ?? this.myWinsLoading,
        myWinsError:
            clearMyWinsError ? null : (myWinsError ?? this.myWinsError),
        isSubmittingDeposit: isSubmittingDeposit ?? this.isSubmittingDeposit,
        depositError:
            clearDepositError ? null : (depositError ?? this.depositError),
        depositSubmitted: depositSubmitted ?? this.depositSubmitted,
        isReviewing: isReviewing ?? this.isReviewing,
        reviewError:
            clearReviewError ? null : (reviewError ?? this.reviewError),
        reviewCompleted: reviewCompleted ?? this.reviewCompleted,
      );

  @override
  List<Object?> get props => [
        item,
        isLoading,
        loadError,
        myWins,
        myWinsLoading,
        myWinsError,
        isSubmittingDeposit,
        depositError,
        depositSubmitted,
        isReviewing,
        reviewError,
        reviewCompleted,
      ];
}

// ── Bloc ────────────────────────────────────────────────────────────────────

class AuctionWinsBloc extends Bloc<AuctionWinsEvent, AuctionWinsState> {
  final AuctionsRepository _repository;

  AuctionWinsBloc({required AuctionsRepository repository})
      : _repository = repository,
        super(const AuctionWinsState()) {
    on<AuctionWinLoadRequested>(_onLoadItem);
    on<MyWinsLoadRequested>(_onLoadMyWins);
    on<DepositSubmitRequested>(_onSubmitDeposit);
    on<DepositApproveRequested>(_onApproveDeposit);
    on<DepositRejectRequested>(_onRejectDeposit);
  }

  Future<void> _onLoadItem(
    AuctionWinLoadRequested event,
    Emitter<AuctionWinsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearLoadError: true));
    final result = await _repository.getAuctionItemDetail(event.itemId);
    result.fold(
      (f) => emit(state.copyWith(isLoading: false, loadError: f.message)),
      (item) => emit(state.copyWith(isLoading: false, item: item)),
    );
  }

  Future<void> _onLoadMyWins(
    MyWinsLoadRequested event,
    Emitter<AuctionWinsState> emit,
  ) async {
    emit(state.copyWith(myWinsLoading: true, clearMyWinsError: true));
    final result = await _repository.getMyWins();
    result.fold(
      (f) => emit(state.copyWith(myWinsLoading: false, myWinsError: f.message)),
      (wins) => emit(state.copyWith(myWinsLoading: false, myWins: wins)),
    );
  }

  Future<void> _onSubmitDeposit(
    DepositSubmitRequested event,
    Emitter<AuctionWinsState> emit,
  ) async {
    emit(state.copyWith(
      isSubmittingDeposit: true,
      clearDepositError: true,
      depositSubmitted: false,
    ));
    final result = await _repository.submitDepositProof(
      itemId: event.itemId,
      tierDays: event.tierDays,
      paymentMethod: event.paymentMethod,
      proofFile: event.proofFile,
    );
    await result.fold(
      (f) async => emit(state.copyWith(
        isSubmittingDeposit: false,
        depositError: f.message,
      )),
      (_) async {
        emit(state.copyWith(
          isSubmittingDeposit: false,
          depositSubmitted: true,
        ));
        add(AuctionWinLoadRequested(event.itemId));
      },
    );
  }

  Future<void> _onApproveDeposit(
    DepositApproveRequested event,
    Emitter<AuctionWinsState> emit,
  ) async {
    emit(state.copyWith(
      isReviewing: true,
      clearReviewError: true,
      reviewCompleted: false,
    ));
    final result = await _repository.approveDepositProof(event.proofId);
    await result.fold(
      (f) async =>
          emit(state.copyWith(isReviewing: false, reviewError: f.message)),
      (_) async {
        emit(state.copyWith(isReviewing: false, reviewCompleted: true));
        add(AuctionWinLoadRequested(event.itemId));
      },
    );
  }

  Future<void> _onRejectDeposit(
    DepositRejectRequested event,
    Emitter<AuctionWinsState> emit,
  ) async {
    emit(state.copyWith(
      isReviewing: true,
      clearReviewError: true,
      reviewCompleted: false,
    ));
    final result =
        await _repository.rejectDepositProof(event.proofId, reason: event.reason);
    await result.fold(
      (f) async =>
          emit(state.copyWith(isReviewing: false, reviewError: f.message)),
      (_) async {
        emit(state.copyWith(isReviewing: false, reviewCompleted: true));
        add(AuctionWinLoadRequested(event.itemId));
      },
    );
  }
}
