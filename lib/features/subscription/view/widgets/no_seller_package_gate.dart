import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../pages/packages_page.dart';

/// Shown instead of a create flow (auction / product) when the seller has no
/// active seller package, so they learn it up front and can subscribe, rather
/// than filling the whole form and being rejected on the last step.
class NoSellerPackageGate extends StatelessWidget {
  const NoSellerPackageGate({super.key, required this.onReturn});

  /// Called after the user comes back from the packages page so the caller
  /// can re-check the subscription and reopen the flow if they subscribed.
  final VoidCallback onReturn;

  Future<void> _openPackages(BuildContext context) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => PackagesPage()),
    );
    onReturn();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: AppColors.orange.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.workspace_premium_rounded,
                color: AppColors.orange,
                size: 42,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l.noSellerPackageGateTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l.noSellerPackageGateMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _openPackages(context),
                icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                label: Text(
                  l.subscribe,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
