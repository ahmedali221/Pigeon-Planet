class SellerTermModel {
  final int id;
  final String title;
  final String body;
  final bool isActive;
  final DateTime created;

  const SellerTermModel({
    required this.id,
    required this.title,
    required this.body,
    required this.isActive,
    required this.created,
  });

  factory SellerTermModel.fromJson(Map<String, dynamic> json) => SellerTermModel(
        id: json['id'] as int,
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        isActive: json['is_active'] as bool? ?? true,
        created: DateTime.parse(json['created'] as String),
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'body': body,
        'is_active': isActive,
      };
}
