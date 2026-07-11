class SupportContactModel {
  final int? id;
  final String? phoneNumber;

  const SupportContactModel({this.id, this.phoneNumber});

  factory SupportContactModel.fromJson(Map<String, dynamic> json) {
    return SupportContactModel(
      id: json['id'] as int?,
      phoneNumber: json['phone_number'] as String?,
    );
  }

  bool get hasContact => phoneNumber != null && phoneNumber!.isNotEmpty;
}
