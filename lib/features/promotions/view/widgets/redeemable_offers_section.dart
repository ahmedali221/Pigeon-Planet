import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/price_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/discount_offer_model.dart';
import '../../model/datasources/promotions_remote_datasource.dart';

class _RedeemableOffer {
  final DiscountOfferModel source;
  final bool isCashback;

  const _RedeemableOffer({required this.source, required this.isCashback});

  int get id => source.id;
  String get title => source.title;
  String get description => source.description;
  String get valueType => source.valueType;
  String get value => source.value;
  int get pointCost => source.pointCost ?? 0;

  String displayValue(BuildContext context) => valueType == 'percentage'
      ? '$value%'
      : context.priceString(double.tryParse(value) ?? 0);
}

/// Real customer-facing "spend points for a discount/cashback voucher"
/// section, backed by manager_grant DiscountOffer/CashbackOffer rows that
/// carry a point_cost.
class RedeemableOffersSection extends StatefulWidget {
  final int pointsBalance;
  final ValueChanged<int>? onBalanceChanged;

  const RedeemableOffersSection({
    super.key,
    required this.pointsBalance,
    this.onBalanceChanged,
  });

  @override
  State<RedeemableOffersSection> createState() =>
      _RedeemableOffersSectionState();
}

class _RedeemableOffersSectionState extends State<RedeemableOffersSection> {
  late Future<List<_RedeemableOffer>> _future;
  int? _redeemingId;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<_RedeemableOffer>> _load() async {
    final datasource = sl<PromotionsRemoteDataSource>();
    final discountsFuture = datasource.fetchRedeemableDiscountOffers();
    final cashbacksFuture = datasource.fetchRedeemableCashbackOffers();
    final discounts = (await discountsFuture)
        .map((o) => _RedeemableOffer(source: o, isCashback: false))
        .toList();
    final cashbacks = (await cashbacksFuture)
        .map((o) => _RedeemableOffer(source: o, isCashback: true))
        .toList();
    return [...discounts, ...cashbacks];
  }

  Future<void> _redeem(_RedeemableOffer offer) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmPurchaseTitle),
        content: Text(l10n.confirmRedeemOfferMessage(offer.pointCost)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              l10n.cancel,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: Text(
              l10n.confirm,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _redeemingId = offer.id);
    try {
      final datasource = sl<PromotionsRemoteDataSource>();
      final key = 'redeem-${offer.id}-${DateTime.now().microsecondsSinceEpoch}';
      final result = offer.isCashback
          ? await datasource.redeemCashbackOffer(offer.id, idempotencyKey: key)
          : await datasource.redeemDiscountOffer(offer.id, idempotencyKey: key);
      if (!mounted) return;
      widget.onBalanceChanged?.call(result.pointBalance);
      await _showSuccessDialog(result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.tryAgainError),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _redeemingId = null);
    }
  }

  Future<void> _showSuccessDialog(PromotionRedeemResult result) {
    final l10n = AppLocalizations.of(context);
    final expiresAt = DateTime.tryParse(result.grant.expiresAt ?? '');
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.success),
            const SizedBox(width: 8),
            Expanded(child: Text(l10n.redeemSuccessDialogTitle)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.redeemSuccessDialogVoucherAdded(result.grant.displayTitle),
            ),
            if (expiresAt != null) ...[
              const SizedBox(height: 8),
              Text(
                l10n.redeemSuccessDialogExpiresOn(
                  DateFormat('yyyy/MM/dd').format(expiresAt),
                ),
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              l10n.redeemSuccessDialogNewBalance(result.pointBalance),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: Text(l10n.close, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<List<_RedeemableOffer>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
            ),
          );
        }
        final offers = snapshot.data ?? const <_RedeemableOffer>[];
        if (offers.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.redeem_rounded,
                  color: AppColors.textSecondary,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.noRedeemableOffers,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return Column(
          children: offers
              .map(
                (offer) => _OfferCard(
                  offer: offer,
                  isRedeeming: _redeemingId == offer.id,
                  canAfford: widget.pointsBalance >= offer.pointCost,
                  onTap: () => _redeem(offer),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _OfferCard extends StatelessWidget {
  final _RedeemableOffer offer;
  final bool isRedeeming;
  final bool canAfford;
  final VoidCallback onTap;

  const _OfferCard({
    required this.offer,
    required this.isRedeeming,
    required this.canAfford,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = offer.isCashback ? AppColors.orange : AppColors.primary;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                offer.isCashback
                    ? Icons.currency_exchange_rounded
                    : Icons.local_offer_rounded,
                color: color,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          offer.title,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          offer.displayValue(context),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (offer.description.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      offer.description,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.monetization_on_rounded,
                        color: AppColors.orange,
                        size: 14,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        l10n.pointsAmount(offer.pointCost),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.orange,
                        ),
                      ),
                      Spacer(),
                      GestureDetector(
                        onTap: (isRedeeming || !canAfford) ? null : onTap,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: canAfford
                                ? LinearGradient(
                                    colors: [
                                      AppColors.primaryDark,
                                      AppColors.primary,
                                    ],
                                    begin: Alignment.centerRight,
                                    end: Alignment.centerLeft,
                                  )
                                : null,
                            color: canAfford ? null : AppColors.inputBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: isRedeeming
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  l10n.redeem,
                                  style: TextStyle(
                                    color: canAfford
                                        ? Colors.white
                                        : AppColors.textHint,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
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
