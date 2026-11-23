import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/datasources/promotions_remote_datasource.dart';
import '../../model/user_promotion_grant_model.dart';

/// Lets the user explicitly pick one of their own active discount grants
/// (Lucky Wheel win, post-auction raffle, referral, etc.) to redeem against
/// the purchase currently being made — never auto-applied. Renders nothing
/// when the user has no eligible active discount grants.
class PromotionGrantPicker extends StatefulWidget {
  const PromotionGrantPicker({
    super.key,
    required this.selectedGrantId,
    required this.onSelected,
    this.currency,
    this.isEligible,
    this.preferredGrantMatcher,
    this.onGrantResolved,
  });

  final int? selectedGrantId;
  final ValueChanged<int?> onSelected;

  /// Fired alongside [onSelected] with the full grant object (or null) —
  /// lets the caller read the offer's value/type to show a live
  /// price-after-discount preview without re-fetching the grants list.
  final ValueChanged<UserPromotionGrantModel?>? onGrantResolved;

  /// When set, grants whose offer is scoped to a different currency are
  /// hidden — a lightweight client-side pre-filter; the backend always
  /// re-validates eligibility regardless.
  final String? currency;

  /// Optional full eligibility check (currency, minimum order price,
  /// target scope) against the purchase being made — see
  /// [UserPromotionGrantModel.isEligibleFor]. When omitted, only [currency]
  /// filtering (if set) applies.
  final bool Function(UserPromotionGrantModel grant)? isEligible;

  /// Optional match for the grant that should come pre-selected the first
  /// time eligible grants load (e.g. the discount just won from this
  /// auction's post-raffle prize) — the user can still change or clear the
  /// selection afterwards. Only applied once per picker instance, and only
  /// when nothing is already selected.
  final bool Function(UserPromotionGrantModel grant)? preferredGrantMatcher;

  @override
  State<PromotionGrantPicker> createState() => _PromotionGrantPickerState();
}

class _PromotionGrantPickerState extends State<PromotionGrantPicker> {
  late final Future<List<UserPromotionGrantModel>> _future;
  bool _autoSelectAttempted = false;

  @override
  void initState() {
    super.initState();
    _future = sl<PromotionsRemoteDataSource>().fetchMyGrants().then(
      (result) => result.items
          .where(
            (g) =>
                g.isDiscount &&
                g.isActive &&
                (widget.currency == null ||
                    g.discountCurrency == null ||
                    g.discountCurrency == widget.currency) &&
                (widget.isEligible?.call(g) ?? true),
          )
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FutureBuilder<List<UserPromotionGrantModel>>(
      future: _future,
      builder: (context, snap) {
        final grants = snap.data ?? const [];
        if (snap.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }
        // A previously selected grant may have been consumed elsewhere
        // (another purchase, another device) while this dialog was open.
        // Drop the stale selection instead of letting the user resubmit it.
        if (widget.selectedGrantId != null &&
            !grants.any((g) => g.id == widget.selectedGrantId)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            widget.onSelected(null);
            widget.onGrantResolved?.call(null);
          });
        }
        if (!_autoSelectAttempted &&
            widget.selectedGrantId == null &&
            widget.preferredGrantMatcher != null) {
          _autoSelectAttempted = true;
          final preferred = grants
              .where(widget.preferredGrantMatcher!)
              .firstOrNull;
          if (preferred != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              widget.onSelected(preferred.id);
              widget.onGrantResolved?.call(preferred);
            });
          }
        }
        if (grants.isEmpty) {
          return const SizedBox.shrink();
        }
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.useMyDiscountLabel,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l.discountGrantsPersonalHint,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l.discountNonStackableNote,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              _OptionTile(
                label: l.noDiscountOptionLabel,
                selected: widget.selectedGrantId == null,
                onTap: () {
                  widget.onSelected(null);
                  widget.onGrantResolved?.call(null);
                },
              ),
              for (final g in grants)
                _OptionTile(
                  label: g.discountValueLabel != null
                      ? l.discountOfferValueOff(g.discountValueLabel!)
                      : g.displayTitle,
                  selected: widget.selectedGrantId == g.id,
                  onTap: () {
                    widget.onSelected(g.id);
                    widget.onGrantResolved?.call(g);
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? AppColors.primary : AppColors.textHint,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
