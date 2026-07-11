class SponsorModel {
  final int id;
  final String name;
  final String image;

  const SponsorModel({
    required this.id,
    required this.name,
    required this.image,
  });

  factory SponsorModel.fromJson(Map<String, dynamic> json) => SponsorModel(
        id: json['id'] as int,
        name: json['name'] as String,
        image: json['image'] as String? ?? '',
      );
}
