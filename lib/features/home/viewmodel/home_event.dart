part of 'home_bloc.dart';

abstract class HomeEvent extends Equatable {
  final bool isSeller;

  const HomeEvent({this.isSeller = false});

  @override
  List<Object?> get props => [isSeller];
}

class HomeStarted extends HomeEvent {
  const HomeStarted({super.isSeller});
}

class HomeRefreshRequested extends HomeEvent {
  const HomeRefreshRequested({super.isSeller});
}

/// Scoped alternative to [HomeRefreshRequested] for interactions that can
/// only change the points balance / summary (closing the points-spend
/// modal, returning from Profile after a badge purchase) — refetches just
/// that instead of all 7+ homepage sections.
class HomePointsRefreshRequested extends HomeEvent {
  const HomePointsRefreshRequested({super.isSeller});
}

/// A homepage section whose fetch is deferred until it first scrolls into
/// view (see [HomeLazySection]), instead of firing on every Home mount
/// regardless of whether the user ever scrolls down to it.
enum HomeSection {
  activeAuctions,
  endingSoon,
  comingSoon,
  breeders,
  featuredBirds,
  sellerPrivate,
}

class HomeSectionRequested extends HomeEvent {
  final HomeSection section;
  const HomeSectionRequested(this.section, {super.isSeller});

  @override
  List<Object?> get props => [section, isSeller];
}
