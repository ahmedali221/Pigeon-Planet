import 'package:equatable/equatable.dart';

/// One currency's worth of a total that may span multiple currencies (a
/// cart/order with items from sellers who picked different currencies).
/// Backend groups by currency instead of collapsing everything into one
/// meaningless summed number — see `group_amounts_by_currency` in
/// `PPW/apps/orders/serializers.py`.
class CurrencyAmount extends Equatable {
  final String currency;
  final double amount;

  const CurrencyAmount({required this.currency, required this.amount});

  factory CurrencyAmount.fromJson(Map<String, dynamic> json) => CurrencyAmount(
        currency: json['currency'] as String? ?? '',
        amount: double.tryParse(json['amount']?.toString() ?? '') ?? 0.0,
      );

  static List<CurrencyAmount> listFromJson(dynamic json) =>
      (json as List<dynamic>? ?? [])
          .map((e) => CurrencyAmount.fromJson(e as Map<String, dynamic>))
          .toList();

  @override
  List<Object?> get props => [currency, amount];
}
