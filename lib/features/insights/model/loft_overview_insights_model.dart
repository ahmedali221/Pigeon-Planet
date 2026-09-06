class LoftOverviewInsightsModel {
  final int subscribersCount;
  final int totalBirdsCount;

  const LoftOverviewInsightsModel({
    required this.subscribersCount,
    required this.totalBirdsCount,
  });

  factory LoftOverviewInsightsModel.fromJson(Map<String, dynamic> json) =>
      LoftOverviewInsightsModel(
        subscribersCount:
            (json['active_subscribed_customers_count'] as num?)?.toInt() ??
                0,
        totalBirdsCount:
            (json['subscribed_customers_birds_count'] as num?)?.toInt() ?? 0,
      );
}
