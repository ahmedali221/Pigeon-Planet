import 'subscription_model.dart';

/// Stateless, authoritative price breakdown returned by `POST /quote/` —
/// computed fresh right before showing the invoice (in addition to the
/// client's own running total computed live from the catalog for instant
/// per-tap feedback while building the subscription).
class QuoteModel {
  final String durationPrice;
  final String tierPrice;
  final String addonsPrice;
  final String totalPrice;
  final String currency;
  final List<AddOnLineModel> addonLines;

  const QuoteModel({
    required this.durationPrice,
    required this.tierPrice,
    required this.addonsPrice,
    required this.totalPrice,
    required this.currency,
    required this.addonLines,
  });

  double get durationPriceValue => double.tryParse(durationPrice) ?? 0;
  double get tierPriceValue => double.tryParse(tierPrice) ?? 0;
  double get addonsPriceValue => double.tryParse(addonsPrice) ?? 0;
  double get totalPriceValue => double.tryParse(totalPrice) ?? 0;

  factory QuoteModel.fromJson(Map<String, dynamic> j) => QuoteModel(
    durationPrice: j['duration_price']?.toString() ?? '0',
    tierPrice: j['tier_price']?.toString() ?? '0',
    addonsPrice: j['addons_price']?.toString() ?? '0',
    totalPrice: j['total_price']?.toString() ?? '0',
    currency: j['currency'] as String? ?? 'EGP',
    addonLines: ((j['addon_lines'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => AddOnLineModel.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
  );
}
