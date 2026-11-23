import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/locale/localized_text.dart';
import '../../../../core/widgets/file_source_sheet.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../core/widgets/price_text.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/add_on_model.dart';
import '../../model/datasources/subscriptions_remote_datasource.dart';
import '../../../point_purchases/view/widgets/platform_payment_method_picker.dart';

/// Requests one more add-on on top of the profile's already-active
/// subscription — a lighter alternative to the full subscription builder,
/// reviewed by a manager the same way any other request is (payment proof
/// in, activate/reject out). Only reachable when an active subscription
/// already exists; [AddonRequiredDialog] routes elsewhere otherwise.
class RequestAddonPage extends StatefulWidget {
  final AddOnModel addOn;

  const RequestAddonPage({super.key, required this.addOn});

  @override
  State<RequestAddonPage> createState() => _RequestAddonPageState();
}

class _RequestAddonPageState extends State<RequestAddonPage> {
  PlatformFile? _file;
  bool _submitting = false;
  String? _error;
  String? _paymentMethod;
  bool _paymentMethodsAvailable = false;

  bool get _canSubmit =>
      _file?.path != null &&
      (!_paymentMethodsAvailable || _paymentMethod != null);

  Future<void> _pick() async {
    final file = await FileSourceSheet.show(
      context,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (file != null && mounted) setState(() => _file = file);
  }

  Future<void> _submit() async {
    final path = _file?.path;
    if (path == null || !_canSubmit) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await sl<SubscriptionsRemoteDataSource>().requestAddOn(
        addOnId: widget.addOn.id,
        proofFilePath: path,
        paymentMethod: _paymentMethod,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            localizedText(
              ar: 'تم إرسال طلب الإضافة، بانتظار مراجعة الإدارة',
              en: 'Add-on request submitted, awaiting admin review',
            ),
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        showCartAction: false,
        titleWidget: Text(
          localizedText(ar: 'طلب إضافة', en: 'Request add-on'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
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
                      Text(
                        widget.addOn.localizedName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (widget.addOn.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          widget.addOn.localizedDescription,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            localizedText(ar: 'السعر', en: 'Price'),
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            context.dualPriceString(
                              widget.addOn.priceValue,
                              widget.addOn.currency,
                            ),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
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
                  localizedText(
                    ar: 'سيتم مراجعة الطلب من قبل الإدارة وتفعيل الإضافة على اشتراكك الحالي عند القبول.',
                    en: 'An admin will review this request and activate the add-on on your current subscription once approved.',
                  ),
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
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: const TextStyle(fontSize: 12, color: AppColors.error),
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
                onPressed: (_submitting || !_canSubmit) ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: _submitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        localizedText(ar: 'إرسال الطلب', en: 'Submit request'),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
