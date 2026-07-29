import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/auction_entry_deposit_model.dart';
import '../model/auctions_repository.dart';

// ── Events ──────────────────────────────────────────────────────────────────

abstract class AuctionEntryDepositEvent extends Equatable {
  const AuctionEntryDepositEvent();

  @override
  List<Object?> get props => [];
}

/// Customer submits the pre-bid entry-deposit proof for an auction.
class EntryDepositSubmitRequested extends AuctionEntryDepositEvent {
  final int auctionId;
  final String paymentMethod;
  final PlatformFile proofFile;

  const EntryDepositSubmitRequested({
    required this.auctionId,
    required this.paymentMethod,
    required this.proofFile,
  });

  @override
  List<Object?> get props => [auctionId, paymentMethod, proofFile];
}

/// Seller loads the entry-deposit requests queue for one of their auctions.
class EntryDepositListRequested extends AuctionEntryDepositEvent {
  final int auctionId;
  const EntryDepositListRequested(this.auctionId);

  @override
  List<Object?> get props => [auctionId];
}

/// Seller approves an entry-deposit request.
class EntryDepositApproveRequested extends AuctionEntryDepositEvent {
  final int id;
  final int auctionId;
  const EntryDepositApproveRequested({required this.id, required this.auctionId});

  @override
  List<Object?> get props => [id, auctionId];
}

/// Seller rejects an entry-deposit request.
class EntryDepositRejectRequested extends AuctionEntryDepositEvent {
  final int id;
  final int auctionId;
  final String? reason;
  const EntryDepositRejectRequested({
    required this.id,
    required this.auctionId,
    this.reason,
  });

  @override
  List<Object?> get props => [id, auctionId, reason];
}

/// Seller marks an approved entry deposit as refunded.
class EntryDepositMarkRefundedRequested extends AuctionEntryDepositEvent {
  final int id;
  final int auctionId;
  const EntryDepositMarkRefundedRequested({
    required this.id,
    required this.auctionId,
  });

  @override
  List<Object?> get props => [id, auctionId];
}

// ── State ───────────────────────────────────────────────────────────────────

class AuctionEntryDepositState extends Equatable {
  final List<AuctionEntryDepositModel> deposits;
  final bool isListLoading;
  final String? listError;
  final bool isSubmitting;
  final String? submitError;
  final bool submitted;
  final AuctionEntryDepositModel? lastSubmitted;
  final bool isReviewing;
  final String? reviewError;
  final bool reviewCompleted;

  const AuctionEntryDepositState({
    this.deposits = const [],
    this.isListLoading = false,
    this.listError,
    this.isSubmitting = false,
    this.submitError,
    this.submitted = false,
    this.lastSubmitted,
    this.isReviewing = false,
    this.reviewError,
    this.reviewCompleted = false,
  });

  AuctionEntryDepositState copyWith({
    List<AuctionEntryDepositModel>? deposits,
    bool? isListLoading,
    String? listError,
    bool clearListError = false,
    bool? isSubmitting,
    String? submitError,
    bool clearSubmitError = false,
    bool? submitted,
    AuctionEntryDepositModel? lastSubmitted,
    bool? isReviewing,
    String? reviewError,
    bool clearReviewError = false,
    bool? reviewCompleted,
  }) =>
      AuctionEntryDepositState(
        deposits: deposits ?? this.deposits,
        isListLoading: isListLoading ?? this.isListLoading,
        listError: clearListError ? null : (listError ?? this.listError),
        isSubmitting: isSubmitting ?? this.isSubmitting,
        submitError:
            clearSubmitError ? null : (submitError ?? this.submitError),
        submitted: submitted ?? this.submitted,
        lastSubmitted: lastSubmitted ?? this.lastSubmitted,
        isReviewing: isReviewing ?? this.isReviewing,
        reviewError:
            clearReviewError ? null : (reviewError ?? this.reviewError),
        reviewCompleted: reviewCompleted ?? this.reviewCompleted,
      );

  @override
  List<Object?> get props => [
        deposits,
        isListLoading,
        listError,
        isSubmitting,
        submitError,
        submitted,
        lastSubmitted,
        isReviewing,
        reviewError,
        reviewCompleted,
      ];
}

// ── Bloc ────────────────────────────────────────────────────────────────────

class AuctionEntryDepositBloc
    extends Bloc<AuctionEntryDepositEvent, AuctionEntryDepositState> {
  final AuctionsRepository _repository;

  AuctionEntryDepositBloc({required AuctionsRepository repository})
      : _repository = repository,
        super(const AuctionEntryDepositState()) {
    on<EntryDepositSubmitRequested>(_onSubmit);
    on<EntryDepositListRequested>(_onList);
    on<EntryDepositApproveRequested>(_onApprove);
    on<EntryDepositRejectRequested>(_onReject);
    on<EntryDepositMarkRefundedRequested>(_onMarkRefunded);
  }

  Future<void> _onSubmit(
    EntryDepositSubmitRequested event,
    Emitter<AuctionEntryDepositState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearSubmitError: true,
      submitted: false,
    ));
    final result = await _repository.submitEntryDeposit(
      auctionId: event.auctionId,
      paymentMethod: event.paymentMethod,
      proofFile: event.proofFile,
    );
    result.fold(
      (f) => emit(state.copyWith(isSubmitting: false, submitError: f.message)),
      (deposit) => emit(state.copyWith(
        isSubmitting: false,
        submitted: true,
        lastSubmitted: deposit,
      )),
    );
  }

  Future<void> _onList(
    EntryDepositListRequested event,
    Emitter<AuctionEntryDepositState> emit,
  ) async {
    emit(state.copyWith(isListLoading: true, clearListError: true));
    final result =
        await _repository.getEntryDeposits(auctionId: event.auctionId);
    result.fold(
      (f) => emit(state.copyWith(isListLoading: false, listError: f.message)),
      (deposits) =>
          emit(state.copyWith(isListLoading: false, deposits: deposits)),
    );
  }

  Future<void> _onApprove(
    EntryDepositApproveRequested event,
    Emitter<AuctionEntryDepositState> emit,
  ) async {
    emit(state.copyWith(
      isReviewing: true,
      clearReviewError: true,
      reviewCompleted: false,
    ));
    final result = await _repository.approveEntryDeposit(event.id);
    await result.fold(
      (f) async =>
          emit(state.copyWith(isReviewing: false, reviewError: f.message)),
      (_) async {
        emit(state.copyWith(isReviewing: false, reviewCompleted: true));
        add(EntryDepositListRequested(event.auctionId));
      },
    );
  }

  Future<void> _onReject(
    EntryDepositRejectRequested event,
    Emitter<AuctionEntryDepositState> emit,
  ) async {
    emit(state.copyWith(
      isReviewing: true,
      clearReviewError: true,
      reviewCompleted: false,
    ));
    final result =
        await _repository.rejectEntryDeposit(event.id, reason: event.reason);
    await result.fold(
      (f) async =>
          emit(state.copyWith(isReviewing: false, reviewError: f.message)),
      (_) async {
        emit(state.copyWith(isReviewing: false, reviewCompleted: true));
        add(EntryDepositListRequested(event.auctionId));
      },
    );
  }

  Future<void> _onMarkRefunded(
    EntryDepositMarkRefundedRequested event,
    Emitter<AuctionEntryDepositState> emit,
  ) async {
    emit(state.copyWith(
      isReviewing: true,
      clearReviewError: true,
      reviewCompleted: false,
    ));
    final result = await _repository.markEntryDepositRefunded(event.id);
    await result.fold(
      (f) async =>
          emit(state.copyWith(isReviewing: false, reviewError: f.message)),
      (_) async {
        emit(state.copyWith(isReviewing: false, reviewCompleted: true));
        add(EntryDepositListRequested(event.auctionId));
      },
    );
  }
}
