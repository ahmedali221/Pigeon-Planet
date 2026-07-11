part of 'seller_sponsors_bloc.dart';

abstract class SellerSponsorsEvent {}

class SellerSponsorsListLoaded extends SellerSponsorsEvent {}

class SellerSponsorVisibilityToggled extends SellerSponsorsEvent {
  final int sponsorId;
  final bool show;

  SellerSponsorVisibilityToggled({required this.sponsorId, required this.show});
}

class SellerSponsorsBulkVisibilityChanged extends SellerSponsorsEvent {
  final bool show;

  SellerSponsorsBulkVisibilityChanged({required this.show});
}
