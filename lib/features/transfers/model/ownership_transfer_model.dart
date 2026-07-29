import 'package:pigeon_planet/core/locale/localized_text.dart';
class TransferProfileModel {
  final int id;
  final String? nickname;
  final String? phone;
  final String type;

  const TransferProfileModel({
    required this.id,
    this.nickname,
    this.phone,
    required this.type,
  });

  String get displayName =>
      nickname?.isNotEmpty == true ? nickname! : phone ?? localizedText(ar: 'غير معروف', en: 'unknown');

  factory TransferProfileModel.fromJson(Map<String, dynamic> json) {
    return TransferProfileModel(
      id: json['id'] as int,
      nickname: json['nickname'] as String?,
      phone: json['phone'] as String?,
      type: json['type'] as String? ?? '',
    );
  }
}

class OwnershipTransferModel {
  final int id;
  // Market/direct transfers reference assets.Asset; auction transfers
  // reference an AuctionBird instead (auctionBirdId), never both.
  final int? assetId;
  final int? auctionBirdId;
  final String assetTitle;
  final TransferProfileModel? fromProfile;
  final TransferProfileModel toProfile;
  final String transferType; // direct | market | auction
  final String? note;
  final DateTime createdAt;

  const OwnershipTransferModel({
    required this.id,
    this.assetId,
    this.auctionBirdId,
    required this.assetTitle,
    this.fromProfile,
    required this.toProfile,
    required this.transferType,
    this.note,
    required this.createdAt,
  });

  String get typeLabel => switch (transferType) {
    'direct' => localizedText(ar: 'تحويل مباشر', en: 'Direct conversion'),
    'market' => localizedText(ar: 'شراء من المتجر', en: 'Buy from store'),
    'auction' => localizedText(ar: 'فوز في مزاد', en: 'Win an auction'),
    _ => transferType,
  };

  bool get isDirect => transferType == 'direct';
  bool get isMarket => transferType == 'market';
  bool get isAuction => transferType == 'auction';

  factory OwnershipTransferModel.fromJson(Map<String, dynamic> json) {
    final from = json['from_profile'];
    final to = json['to_profile'];
    return OwnershipTransferModel(
      id: json['id'] as int,
      assetId: json['asset_id'] as int?,
      auctionBirdId: json['auction_bird_id'] as int?,
      assetTitle: json['asset_title'] as String? ?? '',
      fromProfile: from != null
          ? TransferProfileModel.fromJson(from as Map<String, dynamic>)
          : null,
      toProfile: TransferProfileModel.fromJson(to as Map<String, dynamic>),
      transferType: json['transfer_type'] as String? ?? 'direct',
      note: (json['note'] as String?)?.isEmpty == true
          ? null
          : json['note'] as String?,
      createdAt: DateTime.parse(json['created'] as String),
    );
  }
}
