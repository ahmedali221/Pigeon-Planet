import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/currency/currency_amount.dart';
import '../../../../core/widgets/file_source_sheet.dart';
import '../../../../core/widgets/price_text.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
import '../../../point_purchases/view/widgets/platform_payment_method_picker.dart';
import '../../../promotions/model/user_promotion_grant_model.dart';
import '../../../promotions/view/widgets/promotion_grant_picker.dart';
import '../../viewmodel/subscription_builder_bloc.dart';
import '../../viewmodel/subscription_builder_event.dart';
import '../../viewmodel/subscription_builder_state.dart';
import 'my_subscription_page.dart';

/// Payment-proof upload step for a non-trial subscription — reuses the
/// same attach-file + Cloudinary pattern as the seller package purchase
/// flow. On success, submits `POST /my-subscriptions/` with the
/// uploaded proof and returns to [MySubscriptionPage].
class SubscriptionPaymentPage extends StatefulWidget {
  const SubscriptionPaymentPage({super.key});

  @override
  State<SubscriptionPaymentPage> createState() =>
      _SubscriptionPaymentPageState();
}

class _SubscriptionPaymentPageState extends State<SubscriptionPaymentPage> {
  PlatformFile? _file;
  int? _selectedGrantId;
  UserPromotionGrantModel? _selectedGrant;
  String? _paymentMethod;
  bool _paymentMethodsAvailable = false;

  bool get _canSubmit =>
      _file != null && (!_paymentMethodsAvailable || _paymentMethod != null);

  Future<void> _pick() async {
    final file = await FileSourceSheet.show(
      context,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (file != null && mounted) setState(() => _file = file);
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontSize: 14)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _submit(BuildContext context) {
    if (!_canSubmit) return;
    context.read<SubscriptionBuilderBloc>().add(
      BuilderSubmitRequested(
        proofFile: _file,
        promotionGrantId: _selectedGrantId,
        paymentMethod: _paymentMethod,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        showCartAction: false,
        titleWidget: Text(
          l.paymentProofTitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: BlocConsumer<SubscriptionBuilderBloc, SubscriptionBuilderState>(
        listenWhen: (prev, curr) =>
            (curr.createdSubscription != null &&
                prev.createdSubscription == null) ||
            (curr.submitError != null && curr.submitError != prev.submitError),
        listener: (context, state) {
          if (state.createdSubscription != null) {
            _showSnackBar(
              context,
              AppLocalizations.of(context).no29,
              AppColors.success,
            );
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const MySubscriptionPage()),
              (route) => route.isFirst,
            );
          } else if (state.submitError != null) {
            _showSnackBar(context, state.submitError!, AppColors.error);
          }
        },
        builder: (context, state) {
          final quote = state.quote;
          final grossAmounts = quote != null
              ? [CurrencyAmount(currency: quote.currency, amount: quote.totalPriceValue)]
              : state.runningTotalAmounts;
          final discountedAmount = (quote != null && _selectedGrant != null)
              ? _selectedGrant!.finalAmountAfter(quote.totalPriceValue)
              : null;
          final totalAmounts = (quote != null && discountedAmount != null)
              ? [CurrencyAmount(currency: quote.currency, amount: discountedAmount)]
              : grossAmounts;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                localizedText(
                                  ar: discountedAmount != null ? 'السعر الأصلي' : 'المبلغ المطلوب',
                                  en: discountedAmount != null ? 'Original price' : 'Amount due',
                                ),
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              CurrencyGroupedTotal(
                                grossAmounts,
                                style: TextStyle(
                                  fontSize: discountedAmount != null ? 14 : 18,
                                  fontWeight: FontWeight.bold,
                                  color: discountedAmount != null
                                      ? AppColors.textSecondary
                                      : AppColors.primary,
                                  decoration: discountedAmount != null
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ],
                          ),
                          if (discountedAmount != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  localizedText(
                                    ar: 'المبلغ المطلوب بعد الخصم',
                                    en: 'Amount due after discount',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                CurrencyGroupedTotal(
                                  totalAmounts,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.success,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    PlatformPaymentMethodPicker(
                      selected: _paymentMethod,
                      onSelected: (v) => setState(() => _paymentMethod = v),
                      onAvailabilityResolved: (available) {
                        if (mounted) {
                          setState(() => _paymentMethodsAvailable = available);
                        }
                      },
                    ),
                    if (quote != null &&
                        state.selectedDurationPlan?.isTrial != true)
                      PromotionGrantPicker(
                        selectedGrantId: _selectedGrantId,
                        onSelected: (id) =>
                            setState(() => _selectedGrantId = id),
                        onGrantResolved: (grant) =>
                            setState(() => _selectedGrant = grant),
                        currency: quote.currency,
                        isEligible: (grant) => grant.isEligibleFor(
                          currency: quote.currency,
                          amount: quote.totalPriceValue,
                        ),
                      ),
                    Text(
                      l.paymentProofTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l.migratedText182,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    OutlinedButton.icon(
                      onPressed: _pick,
                      icon: const Icon(Icons.attach_file_rounded, size: 18),
                      label: Text(
                        _file == null ? l.akhtrMlf : _file!.name,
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
                    if (_file != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${(_file!.size / 1024).toStringAsFixed(1)} KB',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SafeArea(
                minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: (state.submitting || !_canSubmit)
                        ? null
                        : () => _submit(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: AppColors.primary.withValues(
                        alpha: 0.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: state.submitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            l.orderConfirmationTitle,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
