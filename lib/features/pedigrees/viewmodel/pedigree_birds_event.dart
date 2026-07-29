import 'package:equatable/equatable.dart';

abstract class PedigreeBirdsEvent extends Equatable {
  const PedigreeBirdsEvent();

  @override
  List<Object?> get props => [];
}

/// Load / reload the bird list with the given filters (empty = no filter).
class PedigreeBirdsRequested extends PedigreeBirdsEvent {
  final String name;
  final String ringNumber;
  final String status;
  final String colour;
  // Free-text match against both name and ring number server-side.
  final String search;
  final String sex;

  const PedigreeBirdsRequested({
    this.name = '',
    this.ringNumber = '',
    this.status = '',
    this.colour = '',
    this.search = '',
    this.sex = '',
  });

  @override
  List<Object?> get props => [name, ringNumber, status, colour, search, sex];
}

/// Create (id == null) or update an existing bird, then reload.
class PedigreeBirdSaveRequested extends PedigreeBirdsEvent {
  final int? id;
  final Map<String, dynamic> payload;

  const PedigreeBirdSaveRequested({this.id, required this.payload});

  @override
  List<Object?> get props => [id, payload];
}

class PedigreeBirdDeleteRequested extends PedigreeBirdsEvent {
  final int id;

  const PedigreeBirdDeleteRequested(this.id);

  @override
  List<Object?> get props => [id];
}
