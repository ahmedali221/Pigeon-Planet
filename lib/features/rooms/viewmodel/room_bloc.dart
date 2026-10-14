import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../auctions/model/auction_model.dart';
import '../../auctions/model/auctions_repository.dart';
import '../../market/model/market_repository.dart';
import '../../market/model/product_model.dart';

part 'room_event.dart';
part 'room_state.dart';

/// Drives the customer-facing "room" (seller profile) page: one seller room
/// is a specific `SellerProfile`, and its birds/auctions/products are already
/// scoped to that exact room on the backend (owner FK), never merged across
/// a seller's other rooms. This bloc just fetches that one room's content
/// split into the three categories the seller can list under.
class RoomBloc extends Bloc<RoomEvent, RoomState> {
  final AuctionsRepository _auctionsRepository;
  final MarketRepository _marketRepository;

  // 'supplies' is deliberately excluded — that asset type is forced to
  // sale_channel=PLATFORM (see SupplyViewSet), so it's never owned by an
  // individual seller room and would only ever return an empty list here.
  static const _productAssetTypes = ['accessories', 'feeds', 'supplements'];

  RoomBloc({
    required AuctionsRepository auctionsRepository,
    required MarketRepository marketRepository,
  }) : _auctionsRepository = auctionsRepository,
       _marketRepository = marketRepository,
       super(const RoomState()) {
    on<RoomContentStarted>(_onStarted);
    on<RoomTabChanged>(_onTabChanged);
  }

  Future<void> _onStarted(
    RoomContentStarted event,
    Emitter<RoomState> emit,
  ) async {
    emit(state.copyWith(sellerId: event.sellerId, loading: true, clearError: true));

    // Backend scopes a room's public auction list to active-or-sold (excludes
    // cancelled/closed/ended-unsold) — no status param needed. Sold-but-ended
    // auctions are included as a trust signal, but this tab is literally
    // labelled "Active Auctions" (see BreederProfilePage's stat + tab), so
    // only auction.isActive rows belong here — matches the home feed card's
    // active_auctions_count definition (status=active AND end_time in future).
    final auctionsFuture = _auctionsRepository.getRoomAuctions(
      ownerId: event.sellerId,
    );
    final birdsFuture = _marketRepository.getProducts(
      'birds',
      owner: event.sellerId,
      isForAuction: false,
    );
    final productsFuture = Future.wait(
      _productAssetTypes.map(
        (type) => _marketRepository.getProducts(type, owner: event.sellerId),
      ),
    );

    final auctionsResult = await auctionsFuture;
    final birdsResult = await birdsFuture;
    final productsResults = await productsFuture;

    if (state.sellerId != event.sellerId) return;

    final activeAuctions = auctionsResult
        .getOrElse(() => const [])
        .where((a) => a.isActive)
        .toList();
    final fixedPriceBirds = birdsResult.getOrElse(() => const []);
    final products = <ProductModel>[
      for (final result in productsResults) ...result.getOrElse(() => const []),
    ];

    emit(
      state.copyWith(
        loading: false,
        activeAuctions: activeAuctions,
        products: products,
        fixedPriceBirds: fixedPriceBirds,
      ),
    );
  }

  void _onTabChanged(RoomTabChanged event, Emitter<RoomState> emit) {
    emit(state.copyWith(selectedTab: event.tab));
  }
}
