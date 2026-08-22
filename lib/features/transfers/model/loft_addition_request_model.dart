import 'package:pigeon_planet/core/locale/localized_text.dart';

enum LoftAdditionRequestStatus {
  pending('pending'),
  approved('approved'),
  rejected('rejected');

  const LoftAdditionRequestStatus(this.apiValue);
  final String apiValue;

  static LoftAdditionRequestStatus fromApi(String? value) {
    switch (value) {
      case 'approved':
        return LoftAdditionRequestStatus.approved;
      case 'rejected':
        return LoftAdditionRequestStatus.rejected;
      default:
        return LoftAdditionRequestStatus.pending;
    }
  }

  String get label => switch (this) {
    LoftAdditionRequestStatus.pending => localizedText(ar: 'قيد الانتظار', en: 'Pending'),
    LoftAdditionRequestStatus.approved => localizedText(ar: 'تمت الموافقة', en: 'Approved'),
    LoftAdditionRequestStatus.rejected => localizedText(ar: 'مرفوض', en: 'Rejected'),
  };
}

class LoftRequestProfileModel {
  final int id;
  final String type;
  final String displayName;

  const LoftRequestProfileModel({
    required this.id,
    required this.type,
    required this.displayName,
  });

  factory LoftRequestProfileModel.fromJson(Map<String, dynamic> json) {
    return LoftRequestProfileModel(
      id: json['id'] as int,
      type: json['type'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
    );
  }
}

class LoftRequestBirdModel {
  final int id;
  final String publicId;
  final String ringNumber;
  final String name;
  final String gender;
  final String colour;
  final String? thumbnailUrl;

  const LoftRequestBirdModel({
    required this.id,
    required this.publicId,
    required this.ringNumber,
    required this.name,
    required this.gender,
    required this.colour,
    this.thumbnailUrl,
  });

  factory LoftRequestBirdModel.fromJson(Map<String, dynamic> json) {
    return LoftRequestBirdModel(
      id: json['id'] as int,
      publicId: json['public_id'] as String? ?? '',
      ringNumber: json['ring_number'] as String? ?? '',
      name: json['name'] as String? ?? '',
      gender: json['gender'] as String? ?? '',
      colour: json['colour'] as String? ?? '',
      thumbnailUrl: json['thumbnail_url'] as String?,
    );
  }
}

class LoftAdditionRequestModel {
  final int id;
  final LoftRequestBirdModel bird;
  final LoftRequestProfileModel requester;
  final LoftRequestProfileModel owner;
  final LoftAdditionRequestStatus status;
  final String ownerNote;
  final DateTime createdAt;
  final DateTime? decidedAt;

  const LoftAdditionRequestModel({
    required this.id,
    required this.bird,
    required this.requester,
    required this.owner,
    required this.status,
    required this.ownerNote,
    required this.createdAt,
    this.decidedAt,
  });

  bool get isPending => status == LoftAdditionRequestStatus.pending;

  factory LoftAdditionRequestModel.fromJson(Map<String, dynamic> json) {
    return LoftAdditionRequestModel(
      id: json['id'] as int,
      bird: LoftRequestBirdModel.fromJson(json['bird'] as Map<String, dynamic>),
      requester: LoftRequestProfileModel.fromJson(
        json['requester'] as Map<String, dynamic>,
      ),
      owner: LoftRequestProfileModel.fromJson(
        json['owner'] as Map<String, dynamic>,
      ),
      status: LoftAdditionRequestStatus.fromApi(json['status'] as String?),
      ownerNote: json['owner_note'] as String? ?? '',
      createdAt: DateTime.parse(json['created'] as String),
      decidedAt: json['decided_at'] != null
          ? DateTime.tryParse(json['decided_at'] as String)
          : null,
    );
  }
}
