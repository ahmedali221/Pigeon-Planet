part of 'room_bloc.dart';

enum RoomContentTab { activeAuctions, products, fixedPriceBirds, otherRooms }

class RoomState extends Equatable {
  final int? sellerId;
  final RoomContentTab selectedTab;
  final bool loading;
  final String? error;
  final List<AuctionModel> activeAuctions;
  final List<ProductModel> products;
  final List<ProductModel> fixedPriceBirds;

  const RoomState({
    this.sellerId,
    this.selectedTab = RoomContentTab.activeAuctions,
    this.loading = false,
    this.error,
    this.activeAuctions = const [],
    this.products = const [],
    this.fixedPriceBirds = const [],
  });

  RoomState copyWith({
    int? sellerId,
    RoomContentTab? selectedTab,
    bool? loading,
    String? error,
    bool clearError = false,
    List<AuctionModel>? activeAuctions,
    List<ProductModel>? products,
    List<ProductModel>? fixedPriceBirds,
  }) => RoomState(
    sellerId: sellerId ?? this.sellerId,
    selectedTab: selectedTab ?? this.selectedTab,
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
    activeAuctions: activeAuctions ?? this.activeAuctions,
    products: products ?? this.products,
    fixedPriceBirds: fixedPriceBirds ?? this.fixedPriceBirds,
  );

  @override
  List<Object?> get props => [
    sellerId,
    selectedTab,
    loading,
    error,
    activeAuctions,
    products,
    fixedPriceBirds,
  ];
}
