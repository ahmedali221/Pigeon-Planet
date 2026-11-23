import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/app_localizations.dart';
import 'currency_catalog.dart';
import 'currency_cubit.dart';

/// Label for a seller's price input, e.g. "السعر (ر.س)". The backend saves a
/// new listing in the seller's profile currency, so the label follows that
/// currency (or [currency] when editing an existing listing) instead of a
/// hardcoded EGP. Falls back to a plain "Price" until the currency loads.
String priceFieldLabel(BuildContext context, {String? currency}) {
  final l = AppLocalizations.of(context);
  final code = (currency != null && currency.isNotEmpty)
      ? currency
      : context.watch<CurrencyCubit>().state.currencyCode;
  final info = CurrencyCatalog.all[code];
  if (info == null) return l.price;
  final isArabic = Localizations.localeOf(context).languageCode == 'ar';
  return l.priceWithCurrency(isArabic ? info.symbolAr : info.symbolEn);
}

