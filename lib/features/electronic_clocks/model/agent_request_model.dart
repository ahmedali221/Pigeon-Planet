class AgentConditionModel {
  final int id;
  final String text;
  final int order;

  const AgentConditionModel({
    required this.id,
    required this.text,
    required this.order,
  });

  factory AgentConditionModel.fromJson(Map<String, dynamic> json) =>
      AgentConditionModel(
        id: json['id'] as int,
        text: json['text'] as String,
        order: json['order'] as int? ?? 0,
      );
}

class AvailableGovernorate {
  final String value;
  final String label;

  const AvailableGovernorate({required this.value, required this.label});

  factory AvailableGovernorate.fromJson(Map<String, dynamic> json) =>
      AvailableGovernorate(
        value: json['value'] as String,
        label: json['label'] as String,
      );
}

class AgentRequestModel {
  final int id;
  final String name;
  final String imageUrl;
  final String phone;
  final String whatsappNumber;
  final String email;
  final String country;
  final String clubName;
  final String description;
  final String governorate;
  final String documentUrl;
  final String status; // pending | approved | rejected
  final String adminNote;
  final DateTime createdAt;

  const AgentRequestModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.phone,
    required this.whatsappNumber,
    required this.email,
    required this.country,
    required this.clubName,
    required this.description,
    required this.governorate,
    required this.documentUrl,
    required this.status,
    required this.adminNote,
    required this.createdAt,
  });

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isRevoked => status == 'revoked';

  factory AgentRequestModel.fromJson(Map<String, dynamic> json) =>
      AgentRequestModel(
        id: json['id'] as int,
        name: json['name'] as String,
        imageUrl: json['image_url'] as String? ?? '',
        phone: json['phone'] as String,
        whatsappNumber: json['whatsapp_number'] as String? ?? '',
        email: json['email'] as String? ?? '',
        country: json['country'] as String? ?? '',
        clubName: json['club_name'] as String? ?? '',
        description: json['description'] as String,
        governorate: json['governorate'] as String,
        documentUrl: json['document_url'] as String,
        status: json['status'] as String? ?? 'pending',
        adminNote: json['admin_note'] as String? ?? '',
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
