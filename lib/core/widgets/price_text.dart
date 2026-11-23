import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../constants/app_colors.dart';
import '../currency/currency_amount.dart';
import '../currency/currency_catalog.dart';
import '../currency/currency_cubit.dart';
import '../../l10n/app_localizations.dart';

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
        if (!state.hasCurrency ||
            !state.canConvertBetween(
              CurrencyCatalog.baseCurrency,
              state.currencyCode,
            )) {
          return Text(
            '—',
            style: style,
            textAlign: textAlign,
            maxLines: maxLines,
            overflow: overflow,
          );
        }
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
    if (!state.hasCurrency ||
        !state.canConvertBetween(
          CurrencyCatalog.baseCurrency,
          state.currencyCode,
        )) {
      return '—';
    }
    return state.format(amountEgp, isArabic: isArabic);
  }

  /// Like [DualPriceText] but returns a plain string — for embedding a
  /// seller-priced amount (its own [currency], no EGP-base assumption)
  /// inside a larger localized sentence. Converted into the viewer's own
  /// profile currency — no native amount, no approx note (there's no room
  /// for a second line inline). Pass [isOwner]: true when the viewer is the
  /// seller who owns this listing — returns the native amount unconverted
  /// instead, same guarantee as [DualPriceText].
  String dualPriceString(num amount, String currency, {bool isOwner = false}) {
    final isArabic = Localizations.localeOf(this).languageCode == 'ar';
    final state = watch<CurrencyCubit>().state;
    if (isOwner ||
        !state.hasCurrency ||
        !state.canConvertBetween(currency, state.currencyCode)) {
      return state.formatIn(amount, currency, isArabic: isArabic);
    }
    final converted = state.convertBetween(
      amount,
      currency,
      state.currencyCode,
    );
    return state.formatIn(converted, state.currencyCode, isArabic: isArabic);
  }

  /// Collapses a currency-grouped total (a cart/order that may span sellers
  /// with different currencies — see [CurrencyAmount]) into one compact,
  /// live-rate-converted number in the viewer's own currency. For summary
  /// rows where a full per-currency breakdown doesn't fit; prefer
  /// [CurrencyGroupedTotal] wherever there's room to show native amounts too.
  String groupedTotalString(List<CurrencyAmount> amounts) {
    final isArabic = Localizations.localeOf(this).languageCode == 'ar';
    final state = watch<CurrencyCubit>().state;
    if (!state.hasCurrency ||
        amounts.any(
          (a) => !state.canConvertBetween(a.currency, state.currencyCode),
        )) {
      return '—';
    }
    final total = amounts.fold<double>(
      0,
      (sum, a) =>
          sum + state.convertBetween(a.amount, a.currency, state.currencyCode),
    );
    return state.formatIn(total, state.currencyCode, isArabic: isArabic);
  }
}

/// Shows a total that may span multiple currencies (a cart/order with items
/// from sellers who picked different currencies) collapsed into one number,
/// converted at live rates into the viewer's own profile currency — never a
/// per-currency breakdown, since the viewer only ever cares what they'd
/// actually pay in their own currency.
class CurrencyGroupedTotal extends StatelessWidget {
  final List<CurrencyAmount> amounts;
  final TextStyle? style;
  final TextStyle? approxStyle;
  final TextAlign? textAlign;
  final CrossAxisAlignment crossAxisAlignment;

  const CurrencyGroupedTotal(
    this.amounts, {
    super.key,
    this.style,
    this.approxStyle,
    this.textAlign,
    this.crossAxisAlignment = CrossAxisAlignment.end,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return BlocBuilder<CurrencyCubit, CurrencyState>(
      buildWhen: (prev, curr) =>
          prev.currencyCode != curr.currencyCode || prev.rates != curr.rates,
      builder: (context, state) {
        if (!state.hasCurrency ||
            amounts.any(
              (a) => !state.canConvertBetween(a.currency, state.currencyCode),
            )) {
          return Text('—', style: style, textAlign: textAlign);
        }
        final convertedTotal = amounts.fold<double>(
          0,
          (sum, a) =>
              sum +
              state.convertBetween(a.amount, a.currency, state.currencyCode),
        );
        return Text(
          state.formatIn(
            convertedTotal,
            state.currencyCode,
            isArabic: isArabic,
          ),
          style: style,
          textAlign: textAlign,
        );
      },
    );
  }
}

/// Shows a listing/bid price (auctions only — stored in whatever currency
/// the seller picked for that listing, which need not match anyone's
/// profile currency) with rendering that depends on who's looking:
/// - Owner (seller): a single amount converted into their own profile
///   currency — sellers think in their own currency, not the listing's.
/// - Everyone else (bidders/customers): two plain lines — the seller's
///   native amount on top, the same amount converted into the viewer's own
///   profile currency underneath. Skipped when the viewer's currency
///   already matches the native one (nothing to convert).
class OwnerAwarePriceText extends StatelessWidget {
  final num amount;
  final String currency;
  final bool isOwner;
  final TextStyle? style;
  final TextStyle? approxStyle;
  final TextAlign? textAlign;
  final CrossAxisAlignment crossAxisAlignment;
  final String prefix;
  final String suffix;

  const OwnerAwarePriceText(
    this.amount,
    this.currency, {
    super.key,
    required this.isOwner,
    this.style,
    this.approxStyle,
    this.textAlign,
    this.crossAxisAlignment = CrossAxisAlignment.start,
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
        final nativeText = Text(
          '$prefix${state.formatIn(amount, currency, isArabic: isArabic)}$suffix',
          style: style,
          textAlign: textAlign,
        );

        if (isOwner ||
            !state.hasCurrency ||
            currency == state.currencyCode ||
            !state.canConvertBetween(currency, state.currencyCode)) {
          return nativeText;
        }

        final converted = state.convertBetween(
          amount,
          currency,
          state.currencyCode,
        );

        return Column(
          crossAxisAlignment: crossAxisAlignment,
          mainAxisSize: MainAxisSize.min,
          children: [
            nativeText,
            Text(
              '${AppLocalizations.of(context).priceInYourCurrency}: '
              '≈ ${state.formatIn(converted, state.currencyCode, isArabic: isArabic)}',
              style:
                  approxStyle ??
                  style?.copyWith(
                    fontSize: (style?.fontSize ?? 14) * 0.7,
                    fontWeight: FontWeight.normal,
                    color: AppColors.textSecondary,
                  ),
              textAlign: textAlign,
            ),
          ],
        );
      },
    );
  }
}

/// Inline-string counterpart to [OwnerAwarePriceText], for prices embedded
/// inside a larger localized sentence (chip labels, pills, validation text).
/// Non-owners see it converted into their own profile currency. The owner
/// always sees the auction's native currency — a seller can price a single
/// auction in a currency other than their account's (spec §1.2), and must
/// see exactly the amounts they entered.
extension OwnerAwarePriceFormatting on BuildContext {
  String ownerAwarePriceString(
    num amount,
    String currency, {
    required bool isOwner,
  }) {
    final isArabic = Localizations.localeOf(this).languageCode == 'ar';
    final state = watch<CurrencyCubit>().state;
    if (isOwner ||
        !state.hasCurrency ||
        !state.canConvertBetween(currency, state.currencyCode)) {
      return state.formatIn(amount, currency, isArabic: isArabic);
    }
    final converted = state.convertBetween(
      amount,
      currency,
      state.currencyCode,
    );
    return state.formatIn(converted, state.currencyCode, isArabic: isArabic);
  }
}

/// Shows a price that was submitted by a seller in their own currency
/// (e.g. a product/auction/bid amount): the native amount as the primary
/// line, plus a smaller "≈ converted" line in the viewer's own profile
/// currency underneath when they differ. Same two-line shape as
/// [OwnerAwarePriceText]'s non-owner view.
///
/// Pass [isOwner]: true when the viewer is the seller who owns this exact
/// listing — always a single native-currency line then, no conversion, no
/// matter what the seller's *current* profile currency is (mirrors
/// [OwnerAwarePriceText]'s auction behavior). Defaults to false so existing
/// call sites — which show this to a buyer/other viewer — are unaffected.
class DualPriceText extends StatelessWidget {
  final num amount;
  final String currency;
  final bool isOwner;
  final TextStyle? style;
  final TextStyle? approxStyle;
  final TextAlign? textAlign;
  final CrossAxisAlignment crossAxisAlignment;
  final String prefix;
  final String suffix;

  const DualPriceText(
    this.amount,
    this.currency, {
    super.key,
    this.isOwner = false,
    this.style,
    this.approxStyle,
    this.textAlign,
    this.crossAxisAlignment = CrossAxisAlignment.start,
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
        final nativeText = Text(
          '$prefix${state.formatIn(amount, currency, isArabic: isArabic)}$suffix',
          style: style,
          textAlign: textAlign,
        );

        if (isOwner ||
            !state.hasCurrency ||
            currency == state.currencyCode ||
            !state.canConvertBetween(currency, state.currencyCode)) {
          return nativeText;
        }

        final converted = state.convertBetween(
          amount,
          currency,
          state.currencyCode,
        );

        return Column(
          crossAxisAlignment: crossAxisAlignment,
          mainAxisSize: MainAxisSize.min,
          children: [
            nativeText,
            Text(
              '${AppLocalizations.of(context).priceInYourCurrency}: '
              '≈ ${state.formatIn(converted, state.currencyCode, isArabic: isArabic)}',
              style:
                  approxStyle ??
                  style?.copyWith(
                    fontSize: (style?.fontSize ?? 14) * 0.7,
                    fontWeight: FontWeight.normal,
                    color: AppColors.textSecondary,
                  ),
              textAlign: textAlign,
            ),
          ],
        );
      },
    );
  }
}
