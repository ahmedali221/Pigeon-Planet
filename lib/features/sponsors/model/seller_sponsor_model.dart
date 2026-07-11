class SellerSponsorModel {
  final int id;
  final String name;
  final String image;
  final bool isVisible;

  const SellerSponsorModel({
    required this.id,
    required this.name,
    required this.image,
    required this.isVisible,
  });

  factory SellerSponsorModel.fromJson(Map<String, dynamic> json) =>
      SellerSponsorModel(
        id: json['id'] as int,
        name: json['name'] as String,
        image: json['image'] as String? ?? '',
        isVisible: json['is_visible'] as bool? ?? true,
      );

  SellerSponsorModel copyWith({bool? isVisible}) => SellerSponsorModel(
        id: id,
        name: name,
        image: image,
        isVisible: isVisible ?? this.isVisible,
      );
}
