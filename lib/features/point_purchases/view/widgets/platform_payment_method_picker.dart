import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/locale/localized_text.dart';
import '../../../../shared/widgets/payment_method_selector.dart';
import '../../model/datasources/point_purchases_remote_datasource.dart';

/// Self-loading "choose a payment method" section for any platform-sold
/// purchase (subscriptions, add-ons, seller packages, auction boosts) — shows
/// the admin-configured platform payment methods (same settings row as the
/// point-purchase flow) with their account details, before the buyer uploads
/// proof.
///
/// [onAvailabilityResolved] fires once with whether any methods are
/// configured, so the caller can require a selection only when there is
/// something to select (matches the point-purchase sheet's convention).
class PlatformPaymentMethodPicker extends StatefulWidget {
  const PlatformPaymentMethodPicker({
    super.key,
    required this.selected,
    required this.onSelected,
    this.onAvailabilityResolved,
  });

  final String? selected;
  final ValueChanged<String> onSelected;
  final ValueChanged<bool>? onAvailabilityResolved;

  @override
  State<PlatformPaymentMethodPicker> createState() =>
      _PlatformPaymentMethodPickerState();
}

class _PlatformPaymentMethodPickerState
    extends State<PlatformPaymentMethodPicker> {
  late final Future<Map<String, String>> _future;

  @override
  void initState() {
    super.initState();
    _future = sl<PointPurchasesRemoteDataSource>()
        .fetchPaymentMethods()
        .catchError((_) => const <String, String>{})
        .then((methods) {
          widget.onAvailabilityResolved?.call(methods.isNotEmpty);
          return methods;
        });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, String>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        final methods = snap.data ?? const {};
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              localizedText(
                ar: 'اختر طريقة الدفع',
                en: 'Choose a payment method',
              ),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            if (methods.isEmpty)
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
                methods: methods,
                selected: widget.selected,
                onSelected: widget.onSelected,
              ),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }
}
