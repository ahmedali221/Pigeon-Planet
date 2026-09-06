import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

import 'currency_catalog.dart';

class CurrencyState extends Equatable {
  /// Profile currency code (e.g. 'EGP', 'SAR'). Empty until the active
  /// profile's actual currency is loaded; it never falls back to EGP.
  final String currencyCode;

  /// Units of [currencyCode] (and every other known code) per 1 EGP.
  final Map<String, double> rates;

  final bool ratesLoaded;

  const CurrencyState({
    this.currencyCode = '',
    this.rates = const {},
    this.ratesLoaded = false,
  });

  CurrencyState copyWith({
    String? currencyCode,
    Map<String, double>? rates,
    bool? ratesLoaded,
  }) => CurrencyState(
    currencyCode: currencyCode ?? this.currencyCode,
    rates: rates ?? this.rates,
    ratesLoaded: ratesLoaded ?? this.ratesLoaded,
  );

  bool get hasCurrency => CurrencyCatalog.all.containsKey(currencyCode);

  /// Converts an amount stored in [CurrencyCatalog.baseCurrency] into the
  /// current profile currency. Missing profile currency or rates are errors;
  /// callers must not relabel the raw amount as another currency.
  double convert(num amountInBaseCurrency) {
    if (!hasCurrency) {
      throw StateError('The active profile currency has not loaded');
    }
    if (currencyCode == CurrencyCatalog.baseCurrency) {
      return amountInBaseCurrency.toDouble();
    }
    final rate = rates[currencyCode];
    if (rate == null) {
      throw StateError('No exchange rate is available for $currencyCode');
    }
    return amountInBaseCurrency * rate;
  }

  /// Converts and formats an EGP amount for display, e.g. `"1,250 ر.س"` or
  /// `"$45.30"`. Digits are always Western/grouped (matching the app's
  /// existing ad-hoc formatters) — only the symbol and its placement follow
  /// the active language.
  String format(num amountInBaseCurrency, {required bool isArabic}) {
    return formatIn(
      convert(amountInBaseCurrency),
      currencyCode,
      isArabic: isArabic,
    );
  }

  /// Converts [amount] from [from] to [to] using the EGP-based rates table
  /// (every rate is "units of X per 1 EGP"). Falls back to the raw amount if
  /// a rate isn't known yet (e.g. rates still loading).
  double convertBetween(num amount, String from, String to) {
    CurrencyCatalog.of(from);
    CurrencyCatalog.of(to);
    if (from == to) return amount.toDouble();
    final fromRate = from == CurrencyCatalog.baseCurrency ? 1.0 : rates[from];
    final toRate = to == CurrencyCatalog.baseCurrency ? 1.0 : rates[to];
    if (fromRate == null || toRate == null) {
      throw StateError('No exchange rate is available for $from -> $to');
    }
    return (amount / fromRate) * toRate;
  }

  bool canConvertBetween(String from, String to) {
    if (!CurrencyCatalog.all.containsKey(from) ||
        !CurrencyCatalog.all.containsKey(to)) {
      return false;
    }
    if (from == to) return true;
    final hasFrom = from == CurrencyCatalog.baseCurrency || rates[from] != null;
    final hasTo = to == CurrencyCatalog.baseCurrency || rates[to] != null;
    return hasFrom && hasTo;
  }

  /// Formats [amount] as-is in [currencyCode] — no conversion. Used to show
  /// a price in the currency it actually originated in (e.g. a seller's own
  /// listing currency), as opposed to [format] which always converts from
  /// the EGP base into the active profile currency.
  ///
  /// Whole-number amounts drop their decimal places (e.g. `"2,500"` instead
  /// of `"2,500.00"`); amounts with real fractional value still show them,
  /// up to [CurrencyInfo.decimalDigits].
  String formatIn(num amount, String currencyCode, {required bool isArabic}) {
    final info = CurrencyCatalog.of(currencyCode);
    final symbol = isArabic ? info.symbolAr : info.symbolEn;
    final rounded = double.parse(amount.toStringAsFixed(info.decimalDigits));
    final isWhole = rounded == rounded.roundToDouble();
    final number = NumberFormat.decimalPatternDigits(
      locale: 'en',
      decimalDigits: isWhole ? 0 : info.decimalDigits,
    ).format(rounded);
    return isArabic ? '$number $symbol' : '$symbol$number';
  }

  @override
  List<Object?> get props => [currencyCode, rates, ratesLoaded];
}
