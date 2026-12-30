import 'package:equatable/equatable.dart';

class InvitePrizeModel extends Equatable {
  final int rank;
  final String name;
  final String image;
  final int pointsRequired;
  final bool reached;

  const InvitePrizeModel({
    required this.rank,
    required this.name,
    required this.image,
    required this.pointsRequired,
    required this.reached,
  });

  factory InvitePrizeModel.fromJson(Map<String, dynamic> json) =>
      InvitePrizeModel(
        rank: (json['rank'] as num?)?.toInt() ?? 0,
        name: json['name'] as String? ?? '',
        image: json['image'] as String? ?? '',
        pointsRequired: (json['points_required'] as num?)?.toInt() ?? 0,
        reached: json['reached'] as bool? ?? false,
      );

  @override
  List<Object?> get props => [rank, name, image, pointsRequired, reached];
}

/// The home-screen "invite friends and win prizes" section for the active
/// profile. Null from the repository means the section must stay hidden.
class InviteCampaignModel extends Equatable {
  final DateTime? endsAt;
  final int pointsPerInvite;
  final List<InvitePrizeModel> prizes;
  final int balance;
  final int qualifiedInvites;
  final int pendingInvites;
  final String? nextPrizeName;
  final int remainingPoints;
  final double progress;

  const InviteCampaignModel({
    required this.endsAt,
    required this.pointsPerInvite,
    required this.prizes,
    required this.balance,
    required this.qualifiedInvites,
    required this.pendingInvites,
    required this.nextPrizeName,
    required this.remainingPoints,
    required this.progress,
  });

  /// Returns null when the server says the section is hidden or empty.
  static InviteCampaignModel? tryParse(Map<String, dynamic> json) {
    if (json['visible'] != true) return null;
    final prizes = ((json['prizes'] as List?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(InvitePrizeModel.fromJson)
        .toList();
    if (prizes.isEmpty) return null;
    return InviteCampaignModel(
      endsAt: json['ends_at'] != null
          ? DateTime.tryParse(json['ends_at'] as String)?.toLocal()
          : null,
      pointsPerInvite: (json['points_per_invite'] as num?)?.toInt() ?? 0,
      prizes: prizes,
      balance: (json['balance'] as num?)?.toInt() ?? 0,
      qualifiedInvites: (json['qualified_invites'] as num?)?.toInt() ?? 0,
      pendingInvites: (json['pending_invites'] as num?)?.toInt() ?? 0,
      nextPrizeName: json['next_prize_name'] as String?,
      remainingPoints: (json['remaining_points'] as num?)?.toInt() ?? 0,
      progress: ((json['progress'] as num?)?.toDouble() ?? 0).clamp(0.0, 1.0),
    );
  }

  @override
  List<Object?> get props => [
    endsAt,
    pointsPerInvite,
    prizes,
    balance,
    qualifiedInvites,
    pendingInvites,
    nextPrizeName,
    remainingPoints,
    progress,
  ];
}
