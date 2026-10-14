import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/locale/localized_text.dart';
import '../../../../core/widgets/file_source_sheet.dart';
import '../../../../core/widgets/price_text.dart';
import '../../../../shared/widgets/payment_method_selector.dart';
import '../../../promotions/model/user_promotion_grant_model.dart';
import '../../../promotions/view/widgets/promotion_grant_picker.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

class PointPurchaseProofSheet extends StatefulWidget {
  final double priceEgp;
  final Map<String, String> paymentMethods;
  final void Function(
    PlatformFile? file,
    String? paymentMethod,
    int? promotionGrantId,
  )
  onConfirm;

  const PointPurchaseProofSheet({
    super.key,
    required this.priceEgp,
    required this.paymentMethods,
    required this.onConfirm,
  });

  @override
  State<PointPurchaseProofSheet> createState() =>
      _PointPurchaseProofSheetState();
}

class _PointPurchaseProofSheetState extends State<PointPurchaseProofSheet> {
  PlatformFile? _file;
  String? _selectedMethod;
  int? _selectedGrantId;
  UserPromotionGrantModel? _selectedGrant;

  Future<void> _pick() async {
    final file = await FileSourceSheet.show(
      context,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (file != null) setState(() => _file = file);
  }

  bool get _canConfirm =>
      _file != null &&
      (widget.paymentMethods.isEmpty || _selectedMethod != null);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final discountedAmount = _selectedGrant?.finalAmountAfter(widget.priceEgp);
    return NotificationListener<DraggableScrollableNotification>(
      onNotification: (notification) {
        if (notification.extent <= notification.minExtent + 0.01) {
          Navigator.of(context).maybePop();
        }
        return false;
      },
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.pageBackground,
                  borderRadius: BorderRadius.circular(12),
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
                            ar: discountedAmount != null
                                ? 'السعر الأصلي'
                                : 'المبلغ المطلوب',
                            en: discountedAmount != null
                                ? 'Original price'
                                : 'Amount due',
                          ),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        PriceText(
                          widget.priceEgp,
                          style: TextStyle(
                            fontSize: discountedAmount != null ? 13 : 17,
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
                      const SizedBox(height: 6),
                      Row(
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
                          PriceText(
                            discountedAmount,
                            style: const TextStyle(
                              fontSize: 17,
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
              const SizedBox(height: 16),
              Text(
                localizedText(
                  ar: 'اختر طريقة الدفع',
                  en: 'Choose a payment method',
                ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              if (widget.paymentMethods.isEmpty)
                Text(
                  localizedText(
                    ar: 'لم يتم تحديد طرق دفع بعد، يرجى التواصل مع الدعم.',
                    en: 'No payment methods configured yet — please contact support.',
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                )
              else
                PaymentMethodSelector(
                  methods: widget.paymentMethods,
                  selected: _selectedMethod,
                  onSelected: (v) => setState(() => _selectedMethod = v),
                ),
              const SizedBox(height: 20),
              PromotionGrantPicker(
                selectedGrantId: _selectedGrantId,
                onSelected: (id) => setState(() => _selectedGrantId = id),
                onGrantResolved: (grant) =>
                    setState(() => _selectedGrant = grant),
                isEligible: (grant) =>
                    grant.discountMinimumOrderPrice == null ||
                    widget.priceEgp >= grant.discountMinimumOrderPrice!,
              ),
              Text(
                l.paymentProofTitle,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l.migratedText182,
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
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
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _canConfirm
                      ? () => widget.onConfirm(
                          _file,
                          _selectedMethod,
                          _selectedGrantId,
                        )
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.primary.withValues(
                      alpha: 0.4,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    l.orderConfirmationTitle,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
