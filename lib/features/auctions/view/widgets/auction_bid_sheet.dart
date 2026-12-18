import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pigeon_planet/core/constants/app_colors.dart';
import 'package:pigeon_planet/core/currency/currency_catalog.dart';
import 'package:pigeon_planet/core/currency/currency_cubit.dart';
import 'package:pigeon_planet/core/widgets/price_text.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

import '../../model/auction_item_model.dart';
import '../../model/auction_model.dart';
import '../../model/bid_model.dart';
import '../../viewmodel/auctions_bloc.dart';

void showAuctionBidSheet(
  BuildContext context,
  AuctionItemModel item,
  AuctionModel auction,
) {
  final minBid = item.minNextBid(
    isSilent: auction.isSilent,
    minBidIncrement: auction.minBidIncrement,
  );
  final bloc = context.read<AuctionsBloc>();

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) => BlocProvider.value(
      value: bloc,
      child: _BidSheet(item: item, auction: auction, minBid: minBid),
    ),
  );
}

// ── Bid bottom sheet ──────────────────────────────────────────────────────────
class _BidSheet extends StatefulWidget {
  final AuctionItemModel item;
  final AuctionModel auction;
  final double minBid;

  const _BidSheet({
    required this.item,
    required this.auction,
    required this.minBid,
  });

  @override
  State<_BidSheet> createState() => _BidSheetState();
}

class _BidSheetState extends State<_BidSheet> {
  late final TextEditingController _ctrl;
  final _amountFocusNode = FocusNode();
  double _maxViewportHeight = 0;
  String? _validationError;

  /// Per-bid payment-mode choice. Only relevant when the auction is
  /// conditional, where it starts on the conditional (deposit) mode.
  String? _bidMode;

  bool get _needsModeChoice => widget.item.isConditional;
  bool get _canSubmit =>
      _validationError == null && (!_needsModeChoice || _bidMode != null);

  /// [widget.minBid] is already the lowest valid bid. For open auctions it
  /// includes the required increment, so equality must remain valid. [v] is
  /// compared in the listing's native currency.
  bool _isBelowMin(double v) => v < widget.minBid;

  /// The viewer's own profile currency, captured once when the sheet opens
  /// (it won't change while it's open). Every amount shown in this sheet —
  /// pills, chips, the editable field itself — is displayed and typed in
  /// this currency so the bidder always reasons in money they understand;
  /// only the amount actually submitted is converted back to the listing's
  /// native currency, since that's what the backend compares bids in.
  /// Falls back to the native currency when no live rate connects the two
  /// (profile currency not loaded yet, or an unsupported pair).
  late final CurrencyState _currencyState;
  late final bool _canConvert;
  late final String _displayCurrency;

  /// Converts a native-currency amount (e.g. the minimum bid, a chip preset)
  /// into the display currency, rounded UP to its smallest unit. Rounding up
  /// guarantees a preset always converts back to at least the real
  /// native-currency requirement — never silently under it.
  double _nativeToDisplay(double nativeAmount) {
    if (!_canConvert) return nativeAmount;
    final raw = _currencyState.convertBetween(
      nativeAmount,
      widget.item.currency,
      _displayCurrency,
    );
    final factor = math.pow(
      10,
      CurrencyCatalog.of(_displayCurrency).decimalDigits,
    );
    return (raw * factor).ceilToDouble() / factor;
  }

  /// Converts a typed display-currency amount back into the listing's native
  /// currency — the only form the backend accepts a bid in.
  double _displayToNative(double displayAmount) {
    final raw = _canConvert
        ? _currencyState.convertBetween(
            displayAmount,
            _displayCurrency,
            widget.item.currency,
          )
        : displayAmount;
    return double.parse(
      raw.toStringAsFixed(
        CurrencyCatalog.of(widget.item.currency).decimalDigits,
      ),
    );
  }

  /// Plain parseable number for the editable field — no thousands grouping,
  /// no symbol, trimmed to the display currency's natural precision.
  String _formatEditable(double value) {
    final digits = CurrencyCatalog.of(_displayCurrency).decimalDigits;
    final rounded = double.parse(value.toStringAsFixed(digits));
    return rounded == rounded.roundToDouble()
        ? rounded.toStringAsFixed(0)
        : rounded.toStringAsFixed(digits);
  }

  @override
  void initState() {
    super.initState();
    // The seller made this auction conditional, so a deposit bid is the
    // expected path: preselect it. The bidder can still switch to a normal
    // (full-payment) bid with one tap.
    if (widget.item.isConditional) _bidMode = BidMode.conditional;
    _currencyState = context.read<CurrencyCubit>().state;
    _canConvert =
        _currencyState.hasCurrency &&
        _currencyState.canConvertBetween(
          widget.item.currency,
          _currencyState.currencyCode,
        );
    _displayCurrency = _canConvert
        ? _currencyState.currencyCode
        : widget.item.currency;
    _ctrl = TextEditingController(
      text: _formatEditable(_nativeToDisplay(widget.minBid)),
    );
    // Field opens autofocused and pre-filled with the minimum bid. Without an
    // explicit selection, the cursor lands after the pre-filled digits, so
    // typing appends to the minimum instead of replacing it (e.g. minimum
    // "50" + typed "500" becomes "50500"). Select the whole value up front so
    // the first keystroke overwrites it.
    _ctrl.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _ctrl.text.length,
    );
    _ctrl.addListener(_validate);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _validate();
    });
  }

  @override
  void dispose() {
    _amountFocusNode.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  void _close(BuildContext context) {
    _amountFocusNode.unfocus();
    Navigator.pop(context);
  }

  /// Formats [widget.minBid] the same way `context.ownerAwarePriceString`
  /// would, but off the [_currencyState] snapshot instead of
  /// `context.watch<CurrencyCubit>()` — this runs from [_validate], which
  /// fires from a `TextEditingController` listener and from a post-frame
  /// callback, both outside the build phase, where `watch` isn't valid
  /// (Provider asserts `context.owner!.debugBuilding` and throws).
  String _formattedMinBid(bool isArabic) {
    if (!_currencyState.hasCurrency ||
        !_currencyState.canConvertBetween(
          widget.item.currency,
          _currencyState.currencyCode,
        )) {
      return _currencyState.formatIn(
        widget.minBid,
        widget.item.currency,
        isArabic: isArabic,
      );
    }
    final converted = _currencyState.convertBetween(
      widget.minBid,
      widget.item.currency,
      _currencyState.currencyCode,
    );
    return _currencyState.formatIn(
      converted,
      _currencyState.currencyCode,
      isArabic: isArabic,
    );
  }

  void _validate() {
    final displayValue = double.tryParse(_ctrl.text.trim());
    setState(() {
      if (displayValue == null) {
        _validationError = AppLocalizations.of(context).enterValidNumber2;
      } else if (_isBelowMin(_displayToNative(displayValue))) {
        final isArabic = Localizations.localeOf(context).languageCode == 'ar';
        _validationError = AppLocalizations.of(
          context,
        ).minimumBid(_formattedMinBid(isArabic));
      } else {
        _validationError = null;
      }
    });
  }

  /// [nativeAmount] is always in the listing's native currency (a chip
  /// preset) — converted to the display currency before it's written in.
  void _setAmount(double nativeAmount) {
    _ctrl.text = _formatEditable(_nativeToDisplay(nativeAmount));
    _ctrl.selection = TextSelection.collapsed(offset: _ctrl.text.length);
    _validate();
  }

  void _submit(BuildContext ctx) {
    final displayValue = double.tryParse(_ctrl.text.trim());
    if (displayValue == null) {
      _validate();
      return;
    }
    final nativeAmount = _displayToNative(displayValue);
    if (_isBelowMin(nativeAmount)) {
      _validate();
      return;
    }
    if (_needsModeChoice && _bidMode == null) return;
    ctx.read<AuctionsBloc>().add(
      AuctionBidPlaced(
        itemId: widget.item.id,
        amount: nativeAmount,
        bidMode: _needsModeChoice ? _bidMode : null,
      ),
    );
    _close(ctx);
  }

  @override
  Widget build(BuildContext context) {
    final inc = widget.auction.minBidIncrement;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    // Everything in this sheet — symbol, pills, chip labels and the editable
    // field — is shown in the viewer's own currency (_displayCurrency), so
    // the bidder always reasons in money they understand. Only the amount
    // actually submitted (see _submit) is converted back to the listing's
    // native currency, which is what the backend compares bids in.
    final currencySymbol = isArabic
        ? CurrencyCatalog.of(_displayCurrency).symbolAr
        : CurrencyCatalog.of(_displayCurrency).symbolEn;
    final chips = [
      (AppLocalizations.of(context).minimumBid2, widget.minBid),
      (
        '+${context.ownerAwarePriceString(inc * 2, widget.item.currency, isOwner: false)}',
        widget.minBid + inc,
      ),
      (
        '+${context.ownerAwarePriceString(inc * 5, widget.item.currency, isOwner: false)}',
        widget.minBid + inc * 4,
      ),
      (
        '+${context.ownerAwarePriceString(inc * 10, widget.item.currency, isOwner: false)}',
        widget.minBid + inc * 9,
      ),
    ];

    final mediaQuery = MediaQuery.of(context);
    final viewportHeight = mediaQuery.size.height;
    _maxViewportHeight = math.max(_maxViewportHeight, viewportHeight);
    final keyboardInset = mediaQuery.viewInsets.bottom;
    // Android can shrink the window and report a keyboard inset at the same
    // time. Only move the sheet by the part not already removed by the resize.
    final bottomInset = math.max(
      0.0,
      keyboardInset - (_maxViewportHeight - viewportHeight),
    );
    final maxSheetHeight = math.max(
      0.0,
      math.min(
        _maxViewportHeight * 0.9,
        viewportHeight - bottomInset - mediaQuery.padding.top,
      ),
    );
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _amountFocusNode.unfocus();
      },
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxSheetHeight),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Keep the amount and actions above the keyboard. The auction
                // details can scroll independently when vertical space shrinks.
                Flexible(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 12),
                        Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (widget.auction.isSilent)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Text(
                              AppLocalizations.of(context).silentEqualBidRule,
                              style: const TextStyle(
                                fontSize: 12,
                                height: 1.35,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.gavel_rounded,
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppLocalizations.of(context).placeBidTitle,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    widget.item.bird.name.isNotEmpty
                                        ? widget.item.bird.name
                                        : widget.auction.title,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.pageBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                _PricePill(
                                  label:
                                      widget.auction.isSilent &&
                                          !widget.auction.isOwner
                                      ? AppLocalizations.of(
                                          context,
                                        ).silentPriceHiddenLabel
                                      : AppLocalizations.of(
                                          context,
                                        ).currentPrice2,
                                  value:
                                      widget.auction.isSilent &&
                                          !widget.auction.isOwner
                                      ? (widget.item.myBidAmount != null
                                            ? context.ownerAwarePriceString(
                                                widget.item.myBidAmount!,
                                                widget.item.currency,
                                                isOwner: false,
                                              )
                                            : '—')
                                      : context.ownerAwarePriceString(
                                          widget.item.currentPrice!,
                                          widget.item.currency,
                                          isOwner: false,
                                        ),
                                  valueColor: AppColors.textPrimary,
                                ),
                                Container(
                                  width: 1,
                                  height: 32,
                                  color: AppColors.divider,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                ),
                                _PricePill(
                                  label: AppLocalizations.of(
                                    context,
                                  ).minimumBid3,
                                  value: context.ownerAwarePriceString(
                                    widget.minBid,
                                    widget.item.currency,
                                    isOwner: false,
                                  ),
                                  valueColor: AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                        // The details scroll while the amount and actions stay visible.
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_needsModeChoice) ...[
                              const SizedBox(height: 16),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                child: _BidModeSelector(
                                  item: widget.item,
                                  value: _bidMode,
                                  onChanged: (mode) =>
                                      setState(() => _bidMode = mode),
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 36,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                itemCount: chips.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (_, i) {
                                  final (label, nativeAmount) = chips[i];
                                  final current =
                                      double.tryParse(_ctrl.text.trim()) ??
                                      double.nan;
                                  // Both sides compared in the display currency —
                                  // the chip's native target converted the same
                                  // way _setAmount writes it into the field.
                                  final selected =
                                      (current - _nativeToDisplay(nativeAmount))
                                          .abs() <
                                      0.01;
                                  return GestureDetector(
                                    onTap: () => _setAmount(nativeAmount),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 150,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? AppColors.primary
                                            : AppColors.primaryLight,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: selected
                                              ? AppColors.primary
                                              : AppColors.border,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        label,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: selected
                                              ? Colors.white
                                              : AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    focusNode: _amountFocusNode,
                    controller: _ctrl,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.start,
                    decoration: InputDecoration(
                      prefixText: currencySymbol,
                      prefixStyle: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                      hintText: '0',
                      errorText: _validationError,
                      filled: true,
                      fillColor: AppColors.pageBackground,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 2,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.error,
                          width: 1.5,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.error,
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: BlocBuilder<AuctionsBloc, AuctionsState>(
                    builder: (blocCtx, state) => Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: OutlinedButton(
                            onPressed: () => _close(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side: const BorderSide(color: AppColors.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              AppLocalizations.of(context).cancel,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 5,
                          child: ElevatedButton(
                            onPressed: (state.isBidding || !_canSubmit)
                                ? null
                                : () => _submit(blocCtx),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              disabledBackgroundColor: AppColors.primary
                                  .withValues(alpha: 0.4),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: state.isBidding
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.gavel_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        AppLocalizations.of(context).bidNowBtn,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown only on conditional-enabled auctions. The bidder must pick, for
/// THIS bid, whether it's a normal bid (48h full payment if it wins) or a
/// conditional bid (deposit within 60 minutes after winning, then the balance
/// within the seller's fixed tier). No payment is taken while bidding. Every
/// bid choice is independent — picking one mode
/// here doesn't lock in future bids on the same item.
class _BidModeSelector extends StatelessWidget {
  final AuctionItemModel item;
  final String? value;
  final ValueChanged<String> onChanged;

  const _BidModeSelector({
    required this.item,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tier = item.auctionDepositTiers.isNotEmpty
        ? item.auctionDepositTiers.first
        : null;
    final conditionalSubtitle = tier != null
        ? AppLocalizations.of(context).no63(tier.percent, tier.days)
        : AppLocalizations.of(context).no64;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).migratedText028,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        _BidModeOption(
          title: AppLocalizations.of(context).mzaydaAadya,
          subtitle: AppLocalizations.of(context).no65,
          selected: value == BidMode.instant,
          onTap: () => onChanged(BidMode.instant),
        ),
        const SizedBox(height: 8),
        _BidModeOption(
          title: AppLocalizations.of(context).mzaydaMshrwtaBarbwn,
          subtitle: conditionalSubtitle,
          selected: value == BidMode.conditional,
          onTap: () => onChanged(BidMode.conditional),
        ),
      ],
    );
  }
}

class _BidModeOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _BidModeOption({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 20,
              color: selected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PricePill extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  const _PricePill({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
