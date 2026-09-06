import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/currency/currency_cubit.dart';
import '../../auctions/model/auction_model.dart';
import '../../auctions/model/auctions_repository.dart';
import '../../auctions/model/bird_summary_model.dart';
import '../../notifications/viewmodel/app_notifications_cubit.dart';
import '../../profile/viewmodel/account_activation_cubit.dart';
import '../model/announcement_model.dart';
import '../model/customer_home_summary.dart';
import '../model/datasources/points_remote_datasource.dart';
import '../model/datasources/seller_home_remote_datasource.dart';
import '../model/seller_home_summary.dart';
import '../model/seller_model.dart';

part 'home_event.dart';
part 'home_state.dart';

class _NotificationsUpdated extends HomeEvent {
  final int unreadCount;
  const _NotificationsUpdated(this.unreadCount);
}

class _ActivationUpdated extends HomeEvent {
  final bool isPending;
  const _ActivationUpdated(this.isPending);
}

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final AuctionsRepository _auctionsRepository;
  final SellerHomeRemoteDataSource _sellerHomeRemote;
  final PointsRemoteDataSource _pointsRemote;
  final AppNotificationsCubit _notificationsCubit;
  final AccountActivationCubit _activationCubit;
  final CurrencyCubit _currencyCubit;
  late final StreamSubscription<AppNotificationsState> _notificationsSub;
  late final StreamSubscription<bool> _activationSub;

  // Bumped on every HomeStarted/HomeRefreshRequested. Lets an in-flight load
  // detect that a newer one has superseded it and stop emitting — otherwise
  // an overlapping refresh (e.g. triggered while the initial load is still
  // in flight) can race and have its stale results overwrite fresher ones.
  int _loadGeneration = 0;

  HomeBloc({
    required AuctionsRepository auctionsRepository,
    required SellerHomeRemoteDataSource sellerHomeRemote,
    required PointsRemoteDataSource pointsRemote,
    required AppNotificationsCubit notificationsCubit,
    required AccountActivationCubit activationCubit,
    required CurrencyCubit currencyCubit,
  }) : _auctionsRepository = auctionsRepository,
       _sellerHomeRemote = sellerHomeRemote,
       _pointsRemote = pointsRemote,
       _notificationsCubit = notificationsCubit,
       _activationCubit = activationCubit,
       _currencyCubit = currencyCubit,
       super(const HomeState()) {
    on<HomeStarted>(_onStarted);
    on<HomeRefreshRequested>(_onStarted);
    on<_NotificationsUpdated>(_onNotificationsUpdated);
    on<_ActivationUpdated>(_onActivationUpdated);
    _notificationsSub = _notificationsCubit.stream.listen(
      (s) => add(_NotificationsUpdated(s.unreadCount)),
    );
    _activationSub = _activationCubit.stream.listen(
      (isPending) => add(_ActivationUpdated(isPending)),
    );
  }

  @override
  Future<void> close() {
    _notificationsSub.cancel();
    _activationSub.cancel();
    return super.close();
  }

  void _onNotificationsUpdated(
    _NotificationsUpdated event,
    Emitter<HomeState> emit,
  ) {
    emit(state.copyWith(unreadNotificationCount: event.unreadCount));
  }

  void _onActivationUpdated(_ActivationUpdated event, Emitter<HomeState> emit) {
    emit(state.copyWith(isProfilePending: event.isPending));
  }

  Future<void> _onStarted(HomeEvent event, Emitter<HomeState> emit) async {
    final isSeller = event.isSeller;
    final generation = ++_loadGeneration;
    bool isCurrent() => generation == _loadGeneration;

    // Re-check activation on every load/refresh — it's flipped by an admin
    // on the dashboard, so a manual pull-to-refresh is the only way this
    // bloc would otherwise notice approval happened mid-session.
    _activationCubit.refresh();

    // Immediately render the page with skeletons in every section.
    emit(
      state.copyWith(
        status: HomeStatus.loading,
        clearError: true,
        activeAuctionsLoading: true,
        endingSoonLoading: true,
        comingSoonLoading: true,
        sellersLoading: true,
        announcementsLoading: true,
        summaryLoading: true,
        sellerPrivateLoading: isSeller,
        featuredBirdsLoading: true,
        isProfilePending: _activationCubit.state,
      ),
    );

    // Fire all independent sections in parallel — each emits as soon as it resolves.
    await Future.wait([
      _loadActiveAuctions(emit, isCurrent),
      _loadEndingSoon(emit, isCurrent),
      _loadComingSoon(emit, isCurrent),
      _loadSellers(emit, isCurrent),
      _loadAnnouncements(emit, isCurrent),
      _loadSummary(emit, isSeller, isCurrent),
      _loadFeaturedBirds(emit, isCurrent),
    ]);

    // Seller-only private data (sequential by design — birds before auctions).
    if (isSeller && isCurrent()) {
      await _loadSellerPrivate(emit, isSeller, isCurrent);
    }

    if (isCurrent()) {
      emit(state.copyWith(status: HomeStatus.loaded));
    }
  }

  Future<void> _loadFeaturedBirds(
    Emitter<HomeState> emit,
    bool Function() isCurrent,
  ) async {
    final result = await _auctionsRepository.getSellerBirds(
      isMarketListed: true,
    );
    final birds = result.fold((_) => <BirdSummaryModel>[], (list) => list);
    if (!isCurrent()) return;
    emit(state.copyWith(featuredBirds: birds, featuredBirdsLoading: false));
  }

  Future<void> _loadActiveAuctions(
    Emitter<HomeState> emit,
    bool Function() isCurrent,
  ) async {
    String? errorMsg;
    final result = await _auctionsRepository.getActiveAuctions();
    final auctions = result.fold((failure) {
      errorMsg = failure.toString();
      return <AuctionModel>[];
    }, (list) => list);
    if (!isCurrent()) return;
    emit(
      state.copyWith(
        activeAuctions: auctions,
        activeAuctionsLoading: false,
        errorMessage: errorMsg,
        clearError: errorMsg == null,
      ),
    );
  }

  Future<void> _loadEndingSoon(
    Emitter<HomeState> emit,
    bool Function() isCurrent,
  ) async {
    final result = await _auctionsRepository.getEndingSoon();
    final auctions = result.fold((_) => <AuctionModel>[], (list) => list);
    if (!isCurrent()) return;
    emit(
      state.copyWith(endingSoonAuctions: auctions, endingSoonLoading: false),
    );
  }

  Future<void> _loadComingSoon(
    Emitter<HomeState> emit,
    bool Function() isCurrent,
  ) async {
    final result = await _auctionsRepository.getUpcomingAuctions();
    final auctions = result.fold((_) => <AuctionModel>[], (list) => list);
    if (!isCurrent()) return;
    emit(
      state.copyWith(comingSoonAuctions: auctions, comingSoonLoading: false),
    );
  }

  Future<void> _loadSellers(
    Emitter<HomeState> emit,
    bool Function() isCurrent,
  ) async {
    try {
      final sellers = await _sellerHomeRemote.fetchSellers();
      if (!isCurrent()) return;
      emit(state.copyWith(sellers: sellers, sellersLoading: false));
    } catch (_) {
      if (!isCurrent()) return;
      emit(state.copyWith(sellers: const [], sellersLoading: false));
    }
  }

  Future<void> _loadAnnouncements(
    Emitter<HomeState> emit,
    bool Function() isCurrent,
  ) async {
    try {
      final announcements = await _sellerHomeRemote.fetchAnnouncements();
      if (!isCurrent()) return;
      emit(
        state.copyWith(
          announcements: announcements,
          announcementsLoading: false,
        ),
      );
    } catch (_) {
      if (!isCurrent()) return;
      emit(
        state.copyWith(announcements: const [], announcementsLoading: false),
      );
    }
  }

  Future<void> _loadSummary(
    Emitter<HomeState> emit,
    bool isSeller,
    bool Function() isCurrent,
  ) async {
    SellerHomeSummary? remoteSellerSummary;
    CustomerHomeSummary? remoteCustomerSummary;
    final unreadCount = _notificationsCubit.state.unreadCount;
    int? pointsBalance;
    bool sellerSummaryFetchFailed = false;

    await Future.wait([
      () async {
        if (!isSeller) return;
        try {
          remoteSellerSummary = await _sellerHomeRemote.fetchHomeSummary();
          if (remoteSellerSummary == null) sellerSummaryFetchFailed = true;
        } catch (_) {
          sellerSummaryFetchFailed = true;
        }
      }(),
      () async {
        try {
          remoteCustomerSummary = await _sellerHomeRemote
              .fetchCustomerHomeSummary();
        } catch (_) {}
      }(),
      () async {
        try {
          pointsBalance = isSeller
              ? await _pointsRemote.fetchBalance()
              : await _pointsRemote.fetchLoyaltyBalance();
        } catch (_) {}
      }(),
    ]);

    if (!isCurrent()) return;

    final sellerSummary =
        remoteSellerSummary ??
        _buildSellerSummary(
          myAuctions: const [],
          myBirds: const [],
          pointsBalance: pointsBalance,
          unreadCount: unreadCount,
        );
    final customerSummary =
        remoteCustomerSummary ??
        _buildCustomerSummary(
          pointsBalance: pointsBalance,
          unreadCount: unreadCount,
        );

    emit(
      state.copyWith(
        sellerSummary: sellerSummary,
        customerSummary: customerSummary,
        unreadNotificationCount: unreadCount,
        pointsBalance: pointsBalance,
        summaryLoading: false,
        sellerSummaryFetchFailed: sellerSummaryFetchFailed,
      ),
    );
  }

  Future<void> _loadSellerPrivate(
    Emitter<HomeState> emit,
    bool isSeller,
    bool Function() isCurrent,
  ) async {
    final birdsResult = await _auctionsRepository.getSellerBirds(
      mineOnly: true,
    );
    final myBirds = birdsResult.fold(
      (_) => <BirdSummaryModel>[],
      (list) => list,
    );
    if (!isCurrent()) return;
    // Emit birds immediately so the metrics count updates as soon as possible.
    emit(state.copyWith(myBirds: myBirds));

    final auctionsResult = await _auctionsRepository.getMyAuctions();
    final myAuctions = auctionsResult.fold(
      (_) => <AuctionModel>[],
      (list) => list,
    );
    if (!isCurrent()) return;

    // If the summary API failed, build a fallback from local data but
    // preserve any notifications that were already fetched from the API.
    final existingSummary = state.sellerSummary;
    final needsFallback =
        existingSummary == null || state.sellerSummaryFetchFailed;
    emit(
      state.copyWith(
        myAuctions: myAuctions,
        sellerSummary: needsFallback
            ? _buildSellerSummary(
                myAuctions: myAuctions,
                myBirds: myBirds,
                pointsBalance: state.pointsBalance,
                unreadCount: state.unreadNotificationCount,
                existingNotifications: existingSummary?.notifications,
              )
            : null, // keep the API-fetched summary
        sellerPrivateLoading: false,
      ),
    );
  }

  SellerHomeSummary _buildSellerSummary({
    required List<AuctionModel> myAuctions,
    required List<BirdSummaryModel> myBirds,
    required int? pointsBalance,
    required int unreadCount,
    List<SellerHomeNotification>? existingNotifications,
  }) {
    final activeAuctions = myAuctions.where((a) => a.isActive).length;
    final closedAuctions = myAuctions.where((a) => a.isEnded).length;
    return SellerHomeSummary(
      nickname: '',
      balance: '0',
      currency: _currencyCubit.state.currencyCode,
      profileActivated: true,
      pointsBalance: pointsBalance,
      activeLiveAuctions: activeAuctions,
      auctionClosedCount: closedAuctions,
      myActiveListings: myBirds.length,
      pendingOrderItems: 0,
      notifications: existingNotifications ?? const [],
      notificationsNewCount: unreadCount,
      providerNotes: const [],
    );
  }

  CustomerHomeSummary _buildCustomerSummary({
    required int? pointsBalance,
    required int unreadCount,
  }) {
    return CustomerHomeSummary(
      nickname: '',
      balance: '0',
      currency: _currencyCubit.state.currencyCode,
      openOrders: 0,
      pendingOrderItems: 0,
      notifications: const [],
      notificationsNewCount: unreadCount,
    );
  }
}
