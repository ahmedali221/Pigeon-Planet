import 'package:equatable/equatable.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class AdRequestMessageModel extends Equatable {
  final int id;
  final int senderId;
  final String senderType;
  final String body;
  final DateTime createdAt;

  const AdRequestMessageModel({
    required this.id,
    required this.senderId,
    required this.senderType,
    required this.body,
    required this.createdAt,
  });

  factory AdRequestMessageModel.fromJson(Map<String, dynamic> json) {
    final sender = json['sender'] as Map<String, dynamic>? ?? const {};
    return AdRequestMessageModel(
      id: json['id'] as int,
      senderId: sender['id'] as int? ?? 0,
      senderType: sender['type'] as String? ?? '',
      body: json['body'] as String? ?? '',
      createdAt: DateTime.tryParse(json['created'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  /// A manager sent this message — never true on the mobile app's own
  /// composed messages, since the sender here is always the support team.
  bool get isFromManager => senderType == 'Manager';

  @override
  List<Object?> get props => [id, senderId, senderType, body, createdAt];
}

class AdRequestModel extends Equatable {
  final int id;
  final String message;
  final String status; // 'pending' | 'in_review' | 'answered' | 'rejected'
  final String? adminReply;
  final DateTime createdAt;
  final DateTime? answeredAt;
  final List<AdRequestMessageModel> messages;

  const AdRequestModel({
    required this.id,
    required this.message,
    required this.status,
    this.adminReply,
    required this.createdAt,
    this.answeredAt,
    this.messages = const [],
  });

  factory AdRequestModel.fromJson(Map<String, dynamic> json) {
    final rawMessages = json['messages'] as List? ?? const [];
    return AdRequestModel(
      id: json['id'] as int,
      message: json['message'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      adminReply: (json['admin_reply'] as String?)?.isEmpty == true
          ? null
          : json['admin_reply'] as String?,
      createdAt: DateTime.tryParse(json['created'] as String? ?? '') ??
          DateTime.now(),
      answeredAt: DateTime.tryParse(json['answered_at'] as String? ?? ''),
      messages: rawMessages
          .map((e) =>
              AdRequestMessageModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Reply is only offered once the support team has actually responded
  /// (an admin reply or a manager chat message) — before that there's
  /// nothing to reply to, the request is just pending/in review.
  bool get canReply =>
      adminReply != null || messages.any((m) => m.isFromManager);

  String get statusLabel => switch (status) {
        'pending' => localizedText(ar: 'قيد الانتظار', en: 'Pending'),
        'in_review' => localizedText(ar: 'قيد المراجعة', en: 'Under review'),
        'answered' => localizedText(ar: 'تم الرد', en: 'Answered'),
        'rejected' => localizedText(ar: 'مرفوض', en: 'Rejected'),
        _ => status,
      };

  @override
  List<Object?> get props =>
      [id, message, status, adminReply, createdAt, answeredAt, messages];
}
