import 'package:equatable/equatable.dart';

import 'pedigree_bird_model.dart';

/// Male/female/unknown breakdown for a set of birds — backs both the
/// category-card badges (my_birds_page) and the per-list summary card
/// (loft_filtered_birds_page, sibling/offspring search results).
class PedigreeGenderCounts extends Equatable {
  final int male;
  final int female;
  final int unknown;

  const PedigreeGenderCounts({
    required this.male,
    required this.female,
    required this.unknown,
  });

  factory PedigreeGenderCounts.fromBirds(Iterable<PedigreeBirdModel> birds) {
    var male = 0, female = 0, unknown = 0;
    for (final bird in birds) {
      switch (bird.sex) {
        case 'male':
          male++;
        case 'female':
          female++;
        default:
          unknown++;
      }
    }
    return PedigreeGenderCounts(male: male, female: female, unknown: unknown);
  }

  factory PedigreeGenderCounts.fromJson(Map<String, dynamic> json) =>
      PedigreeGenderCounts(
        male: (json['male'] as num?)?.toInt() ?? 0,
        female: (json['female'] as num?)?.toInt() ?? 0,
        unknown: (json['unknown'] as num?)?.toInt() ?? 0,
      );

  static const zero = PedigreeGenderCounts(male: 0, female: 0, unknown: 0);

  int get total => male + female + unknown;

  @override
  List<Object?> get props => [male, female, unknown];
}
