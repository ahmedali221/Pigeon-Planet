import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

import 'currency_catalog.dart';

class CurrencyState extends Equatable {
  /// Profile currency code (e.g. 'EGP', 'SAR'). Defaults to the base
  /// currency until the active profile's real currency is loaded.
  final String currencyCode;

  /// Units of [currencyCode] (and every other known code) per 1 EGP.
  final Map<String, double> rates;

  final bool ratesLoaded;

  const CurrencyState({
    this.currencyCode = CurrencyCatalog.baseCurrency,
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

  /// Converts an amount stored in [CurrencyCatalog.baseCurrency] into the
  /// current profile currency. Falls back to the raw EGP amount if the rate
  /// for [currencyCode] isn't known yet (e.g. rates still loading).
  double convert(num amountInBaseCurrency) {
    if (currencyCode == CurrencyCatalog.baseCurrency) {
      return amountInBaseCurrency.toDouble();
    }
    final rate = rates[currencyCode];
    if (rate == null) return amountInBaseCurrency.toDouble();
    return amountInBaseCurrency * rate;
  }

  /// Converts and formats an EGP amount for display, e.g. `"1,250 ر.س"` or
  /// `"$45.30"`. Digits are always Western/grouped (matching the app's
  /// existing ad-hoc formatters) — only the symbol and its placement follow
  /// the active language.
  String format(num amountInBaseCurrency, {required bool isArabic}) {
    final converted = convert(amountInBaseCurrency);
    final info = CurrencyCatalog.of(currencyCode);
    final symbol = isArabic ? info.symbolAr : info.symbolEn;
    final number = NumberFormat.decimalPatternDigits(
      locale: 'en',
      decimalDigits: info.decimalDigits,
    ).format(converted);
    return isArabic ? '$number $symbol' : '$symbol$number';
  }

  @override
  List<Object?> get props => [currencyCode, rates, ratesLoaded];
}
