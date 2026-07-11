part of 'sponsors_bloc.dart';

abstract class SponsorsEvent {}

class SponsorsListLoaded extends SponsorsEvent {
  final int? sellerId;

  SponsorsListLoaded({this.sellerId});
}
