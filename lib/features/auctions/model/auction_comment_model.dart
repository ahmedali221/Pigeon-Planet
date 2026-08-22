class AuctionCommentParentModel {
  final int id;
  final String body;
  final int senderId;
  final String senderNickname;
  final String senderType;

  const AuctionCommentParentModel({
    required this.id,
    required this.body,
    required this.senderId,
    required this.senderNickname,
    required this.senderType,
  });

  factory AuctionCommentParentModel.fromJson(Map<String, dynamic> json) {
    return AuctionCommentParentModel(
      id: json['id'] as int,
      body: json['body'] as String? ?? '',
      senderId: json['sender_id'] as int,
      senderNickname: json['sender_nickname'] as String? ?? '',
      senderType: json['sender_type'] as String? ?? '',
    );
  }
}

class AuctionCommentModel {
  final int id;
  final String body;
  final bool isAnnouncement;
  final int senderId;
  final String senderNickname;
  final String senderType;
  final bool isMine;
  final DateTime createdAt;
  // Null once the quoted comment is deleted — the mobile UI should just
  // drop the quote preview, not show an error.
  final AuctionCommentParentModel? parent;

  const AuctionCommentModel({
    required this.id,
    required this.body,
    required this.isAnnouncement,
    required this.senderId,
    required this.senderNickname,
    required this.senderType,
    required this.isMine,
    required this.createdAt,
    this.parent,
  });

  factory AuctionCommentModel.fromJson(Map<String, dynamic> json) {
    final parentJson = json['parent'];
    return AuctionCommentModel(
      id: json['id'] as int,
      body: json['body'] as String? ?? '',
      isAnnouncement: json['is_announcement'] as bool? ?? false,
      senderId: json['sender_id'] as int,
      senderNickname: json['sender_nickname'] as String? ?? '',
      senderType: json['sender_type'] as String? ?? '',
      isMine: json['is_mine'] as bool? ?? false,
      createdAt: DateTime.parse(json['created'] as String),
      parent: parentJson is Map<String, dynamic>
          ? AuctionCommentParentModel.fromJson(parentJson)
          : null,
    );
  }
}
