class SellerFollowerModel {
  final int followerId;
  final String username;
  final String country;
  final String? avatarUrl;
  final DateTime? followedAt;

  const SellerFollowerModel({
    required this.followerId,
    required this.username,
    required this.country,
    this.avatarUrl,
    this.followedAt,
  });

  factory SellerFollowerModel.fromJson(Map<String, dynamic> json) {
    return SellerFollowerModel(
      followerId: json['follower_id'] as int? ?? 0,
      username: json['username'] as String? ?? '',
      country: json['country'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      followedAt: DateTime.tryParse(json['followed_at'] as String? ?? ''),
    );
  }
}
