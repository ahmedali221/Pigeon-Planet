enum PopupAdSize { small, half, full }

class PopupAdModel {
  final int id;
  final String imageUrl;
  final String linkUrl;
  final String screen;
  final PopupAdSize size;

  const PopupAdModel({
    required this.id,
    required this.imageUrl,
    required this.linkUrl,
    required this.screen,
    required this.size,
  });

  factory PopupAdModel.fromJson(Map<String, dynamic> json) {
    return PopupAdModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      imageUrl: json['image']?.toString() ?? '',
      linkUrl: json['link_url']?.toString() ?? '',
      screen: json['screen']?.toString() ?? '',
      size: switch (json['size']?.toString()) {
        'small' => PopupAdSize.small,
        'full' => PopupAdSize.full,
        _ => PopupAdSize.half,
      },
    );
  }
}
