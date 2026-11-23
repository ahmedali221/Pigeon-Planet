import 'package:equatable/equatable.dart';

import 'pedigree_gender_counts.dart';

/// Bird counts per status and sex from `GET /pedigrees/birds/counts/`.
/// [all] leaves out ancestor records; an empty status is counted as stock.
class PedigreeBirdCountsModel extends Equatable {
  final PedigreeGenderCounts all;
  final Map<String, PedigreeGenderCounts> statuses;

  const PedigreeBirdCountsModel({required this.all, required this.statuses});

  factory PedigreeBirdCountsModel.fromJson(Map<String, dynamic> json) {
    final rawStatuses = json['statuses'] as Map<String, dynamic>? ?? const {};
    return PedigreeBirdCountsModel(
      all: PedigreeGenderCounts.fromJson(
        json['all'] as Map<String, dynamic>? ?? const {},
      ),
      statuses: {
        for (final entry in rawStatuses.entries)
          entry.key: PedigreeGenderCounts.fromJson(
            entry.value as Map<String, dynamic>,
          ),
      },
    );
  }

  PedigreeGenderCounts forStatus(String status) =>
      statuses[status] ?? PedigreeGenderCounts.zero;

  @override
  List<Object?> get props => [all, statuses];
}
