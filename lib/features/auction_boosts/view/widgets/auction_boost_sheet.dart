import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pigeon_planet/core/constants/app_colors.dart';
import 'package:pigeon_planet/core/di/injection.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
import 'package:pigeon_planet/core/widgets/file_source_sheet.dart';
import 'package:pigeon_planet/core/widgets/price_text.dart';
import '../../../point_purchases/view/widgets/platform_payment_method_picker.dart';
import '../../../promotions/model/user_promotion_grant_model.dart';
import '../../../promotions/view/widgets/promotion_grant_picker.dart';
import '../../model/auction_boost_models.dart';
import '../../viewmodel/auction_boost_bloc.dart';
import '../../viewmodel/auction_boost_event.dart';
import '../../viewmodel/auction_boost_state.dart';

/// Lets a seller buy a limited-duration "boost" for one of their own active
/// auctions — spec §6.1. Mirrors the point-purchases proof-of-payment flow:
/// pick a plan, attach a payment proof, submit for manager review. A boost is
/// sold by the platform, so the seller may redeem one of their own discount
/// grants here (like packages and clocks).
Future<void> showAuctionBoostSheet(
  BuildContext context, {
  required int auctionId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider(
      create: (_) => AuctionBoostBloc(datasource: sl())
        ..add(AuctionBoostPlansLoadRequested(auctionId)),
      child: _AuctionBoostSheetContent(auctionId: auctionId),
    ),
  );
}

class _AuctionBoostSheetContent extends StatefulWidget {
  final int auctionId;
  const _AuctionBoostSheetContent({required this.auctionId});

  @override
  State<_AuctionBoostSheetContent> createState() =>
      _AuctionBoostSheetContentState();
}

class _AuctionBoostSheetContentState
    extends State<_AuctionBoostSheetContent> {
  int? _selectedPlanId;
  PlatformFile? _proofFile;
  String? _paymentMethod;
  bool _paymentMethodsAvailable = false;
  int? _selectedGrantId;
  UserPromotionGrantModel? _selectedGrant;

  bool get _canSubmit =>
      _selectedPlanId != null &&
      _proofFile != null &&
      (!_paymentMethodsAvailable || _paymentMethod != null);

  BoostPlanModel? _selectedPlan(AuctionBoostState state) {
    for (final plan in state.plans) {
      if (plan.id == _selectedPlanId) return plan;
    }
    return null;
  }

  Future<void> _pickProof() async {
    final file = await FileSourceSheet.show(
      context,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (file != null && mounted) setState(() => _proofFile = file);
  }

  void _submit(BuildContext context) {
    if (!_canSubmit) return;
    context.read<AuctionBoostBloc>().add(
          AuctionBoostPurchaseSubmitted(
            auctionId: widget.auctionId,
            planId: _selectedPlanId!,
            proofFile: _proofFile!,
            paymentMethod: _paymentMethod,
            promotionGrantId: _selectedGrantId,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuctionBoostBloc, AuctionBoostState>(
      listenWhen: (prev, curr) =>
          (curr.requestSuccess && !prev.requestSuccess) ||
          (curr.requestError != null &&
              curr.requestError != prev.requestError),
      listener: (context, state) {
        if (state.requestSuccess) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                localizedText(
                  ar: 'تم إرسال طلب صدارة المزاد، بانتظار مراجعة الإدارة',
                  en: 'Boost request submitted — pending admin review',
                ),
              ),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (state.requestError != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.requestError!),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.rocket_launch_outlined,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        localizedText(ar: 'صدارة المزاد', en: 'Boost Auction'),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    localizedText(
                      ar: 'خلي مزادك في المقدمة واحصل على ظهور أقوى أمام المشترين',
                      en: 'Put your auction in front and get stronger exposure to buyers',
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (state.status == AuctionBoostStatus.loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (state.pendingPurchase != null)
                    _PendingBanner(purchase: state.pendingPurchase!)
                  else ...[
                    for (final plan in state.plans)
                      _PlanTile(
                        plan: plan,
                        selected: _selectedPlanId == plan.id,
                        onTap: () => setState(() {
                          if (_selectedPlanId != plan.id) {
                            // The grant picker filters by this plan's price,
                            // so a grant chosen for another plan is dropped.
                            _selectedGrantId = null;
                            _selectedGrant = null;
                          }
                          _selectedPlanId = plan.id;
                        }),
                      ),
                    if (state.plans.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          localizedText(
                            ar: 'لا توجد باقات صدارة متاحة حالياً.',
                            en: 'No boost plans are available right now.',
                          ),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    if (_selectedPlan(state) case final plan?) ...[
                      _GrantSection(
                        key: ValueKey('grant-${plan.id}'),
                        grossAmount: double.tryParse(plan.price) ?? 0,
                        selectedGrantId: _selectedGrantId,
                        selectedGrant: _selectedGrant,
                        onSelected: (id) =>
                            setState(() => _selectedGrantId = id),
                        onGrantResolved: (grant) =>
                            setState(() => _selectedGrant = grant),
                      ),
                    ],
                    PlatformPaymentMethodPicker(
                      selected: _paymentMethod,
                      onSelected: (v) => setState(() => _paymentMethod = v),
                      onAvailabilityResolved: (available) {
                        if (mounted) {
                          setState(() => _paymentMethodsAvailable = available);
                        }
                      },
                    ),
                    OutlinedButton.icon(
                      onPressed: _pickProof,
                      icon: const Icon(Icons.attach_file_rounded, size: 18),
                      label: Text(
                        _proofFile == null
                            ? localizedText(
                                ar: 'اختر إثبات الدفع',
                                en: 'Attach payment proof',
                              )
                            : _proofFile!.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        minimumSize: const Size(double.infinity, 46),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed:
                            (!_canSubmit ||
                                    state.status ==
                                        AuctionBoostStatus.requesting)
                                ? null
                                : () => _submit(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              AppColors.primary.withValues(alpha: 0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: state.status == AuctionBoostStatus.requesting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                localizedText(ar: 'إرسال الطلب', en: 'Submit'),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Discount-grant picker plus the price after the picked discount. A boost
/// plan has no currency of its own, so only currency-free grants apply.
class _GrantSection extends StatelessWidget {
  final double grossAmount;
  final int? selectedGrantId;
  final UserPromotionGrantModel? selectedGrant;
  final ValueChanged<int?> onSelected;
  final ValueChanged<UserPromotionGrantModel?> onGrantResolved;

  const _GrantSection({
    super.key,
    required this.grossAmount,
    required this.selectedGrantId,
    required this.selectedGrant,
    required this.onSelected,
    required this.onGrantResolved,
  });

  @override
  Widget build(BuildContext context) {
    final discounted = selectedGrant?.finalAmountAfter(grossAmount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PromotionGrantPicker(
          selectedGrantId: selectedGrantId,
          onSelected: onSelected,
          onGrantResolved: onGrantResolved,
          isEligible: (grant) =>
              grant.discountCurrency == null &&
              (grant.discountMinimumOrderPrice == null ||
                  grossAmount >= grant.discountMinimumOrderPrice!),
        ),
        if (discounted != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  localizedText(
                    ar: 'المبلغ بعد الخصم',
                    en: 'Amount after discount',
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  context.priceString(discounted),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PlanTile extends StatelessWidget {
  final BoostPlanModel plan;
  final bool selected;
  final VoidCallback onTap;

  const _PlanTile({
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : Colors.white,
          borderRadius: BorderRadius.circular(12),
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
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    localizedText(
                      ar: '${plan.durationDays} يوم',
                      en: '${plan.durationDays} days',
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              context.priceString(double.tryParse(plan.price) ?? 0),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingBanner extends StatelessWidget {
  final AuctionBoostPurchaseModel purchase;
  const _PendingBanner({required this.purchase});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.orangeLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.orange.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.hourglass_top_rounded, color: AppColors.orange),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              localizedText(
                ar: 'لديك طلب صدارة معلّق لهذا المزاد بانتظار مراجعة الإدارة.',
                en: 'You already have a pending boost request for this auction.',
              ),
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
