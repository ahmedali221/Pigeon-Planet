import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../currency/currency_cubit.dart';

/// Drop-in replacement for a `Text` showing a price. Give it the raw amount
/// as stored by the backend (always EGP) and it converts + formats into the
/// active profile's currency, rebuilding automatically when that currency
/// (or exchange rates) changes.
class PriceText extends StatelessWidget {
  final num amountEgp;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final String prefix;
  final String suffix;

  const PriceText(
    this.amountEgp, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.prefix = '',
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return BlocBuilder<CurrencyCubit, CurrencyState>(
      buildWhen: (prev, curr) =>
          prev.currencyCode != curr.currencyCode || prev.rates != curr.rates,
      builder: (context, state) {
        return Text(
          '$prefix${state.format(amountEgp, isArabic: isArabic)}$suffix',
          style: style,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
        );
      },
    );
  }
}

/// For prices that must be embedded inside a larger `Text`/`RichText`/string
/// (rather than standing alone as their own `Text` widget). Subscribes to
/// [CurrencyCubit] via `context.watch`, so the enclosing widget rebuilds
/// whenever the active currency or rates change.
extension PriceFormatting on BuildContext {
  String priceString(num amountEgp) {
    final isArabic = Localizations.localeOf(this).languageCode == 'ar';
    final state = watch<CurrencyCubit>().state;
    return state.format(amountEgp, isArabic: isArabic);
  }
}
