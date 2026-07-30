import '../../../core/locale/backend_content_localizer.dart';

class CashbackTransactionModel {
  final int id;
  final double amount;
  final String
  transactionType; // earned | redeemed | refunded | admin_adjustment
  final String? _description;
  final DateTime created;

  const CashbackTransactionModel({
    required this.id,
    required this.amount,
    required this.transactionType,
    String? description,
    required this.created,
  }) : _description = description;

  String? get description {
    if ((_description ?? '').trim().isEmpty) return null;
    return BackendContentLocalizer.cashbackTransactionDescription(
      _description!,
      transactionType: transactionType,
    );
  }

  bool get isCredit =>
      transactionType == 'earned' ||
      transactionType == 'refunded' ||
      (transactionType == 'admin_adjustment' && amount > 0);

  factory CashbackTransactionModel.fromJson(Map<String, dynamic> json) =>
      CashbackTransactionModel(
        id: json['id'] as int? ?? 0,
        amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
        transactionType: json['transaction_type'] as String? ?? 'earned',
        description: json['note'] as String? ?? json['description'] as String?,
        created:
            DateTime.tryParse(json['created'] as String? ?? '') ??
            DateTime.now(),
      );

  String get typeLabel =>
      BackendContentLocalizer.cashbackTransactionType(transactionType);
}
