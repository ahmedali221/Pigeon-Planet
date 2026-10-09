import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../core/widgets/price_text.dart';
import '../../model/point_package_model.dart';
import '../../viewmodel/point_purchases_bloc.dart';
import '../../viewmodel/point_purchases_event.dart';
import '../../viewmodel/point_purchases_state.dart';
import '../widgets/point_package_card.dart';
import '../widgets/point_purchase_proof_sheet.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class PointPackagesPage extends StatelessWidget {
  const PointPackagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PointPurchasesBloc(datasource: sl())
        ..add(PointPackagesLoadRequested()),
      child: const _PointPackagesView(),
    );
  }
}

class _PointPackagesView extends StatefulWidget {
  const _PointPackagesView();

  @override
  State<_PointPackagesView> createState() => _PointPackagesViewState();
}

class _PointPackagesViewState extends State<_PointPackagesView> {
  int _selectedIndex = 0;

  Future<void> _handleBuy(
    BuildContext context,
    PointPurchasesBloc bloc,
    int packageId,
    double priceEgp,
    Map<String, String> paymentMethods,
  ) async {
    PlatformFile? pickedFile;
    String? pickedMethod;
    int? pickedGrantId;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => PointPurchaseProofSheet(
        priceEgp: priceEgp,
        paymentMethods: paymentMethods,
        onConfirm: (file, method, promotionGrantId) {
          pickedFile = file;
          pickedMethod = method;
          pickedGrantId = promotionGrantId;
          Navigator.of(context).pop();
        },
      ),
    );
    if (!context.mounted || pickedFile == null) return;
    bloc.add(PointPurchaseSubmitted(
      packageId,
      proofFile: pickedFile!,
      paymentMethod: pickedMethod,
      promotionGrantId: pickedGrantId,
    ));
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocConsumer<PointPurchasesBloc, PointPurchasesState>(
      listenWhen: (prev, curr) =>
          (curr.requestSuccess && !prev.requestSuccess) ||
          (curr.requestError != null && curr.requestError != prev.requestError),
      listener: (context, state) {
        if (state.requestSuccess) {
          _showSnackBar(
            context,
            AppLocalizations.of(context).submit5,
            AppColors.success,
          );
        } else if (state.requestError != null) {
          _showSnackBar(context, state.requestError!, AppColors.error);
        }
      },
      builder: (context, state) {
        final bloc = context.read<PointPurchasesBloc>();
        final isRequesting = state.status == PointPurchasesStatus.requesting;

        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            backgroundColor: Colors.white,
            foregroundColor: AppColors.textPrimary,
            elevation: 0.5,
            titleWidget: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l.migratedText177,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  l.migratedText178,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded, color: AppColors.textPrimary, size: 22),
                onPressed: state.status == PointPurchasesStatus.loading
                    ? null
                    : () => bloc.add(PointPackagesLoadRequested()),
              ),
            ],
          ),
          body: switch (state.status) {
            PointPurchasesStatus.loading || PointPurchasesStatus.initial =>
              const Center(child: CircularProgressIndicator()),
            PointPurchasesStatus.error => _ErrorView(
                message: state.errorMessage ?? l.errorOccurred8,
                onRetry: () => bloc.add(PointPackagesLoadRequested()),
              ),
            _ => _buildLoaded(context, state, bloc, isRequesting),
          },
        );
      },
    );
  }

  Widget _buildLoaded(
    BuildContext context,
    PointPurchasesState state,
    PointPurchasesBloc bloc,
    bool isRequesting,
  ) {
    if (state.packages.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context).migratedText179,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        if (state.pendingRequests.isNotEmpty) ...[
          for (final pending in state.pendingRequests) ...[
            _PendingRequestBanner(pending: pending),
            const SizedBox(height: 12),
          ],
        ],
        ...state.packages.asMap().entries.map((entry) {
          final i = entry.key;
          final pkg = entry.value;
          return Padding(
            padding: EdgeInsets.only(
              bottom: i < state.packages.length - 1 ? 14 : 0,
            ),
            child: PointPackageCard(
              index: i,
              selectedIndex: _selectedIndex,
              onTap: () => setState(() => _selectedIndex = i),
              name: pkg.name,
              points: pkg.points,
              priceEgp: pkg.price,
              isLoading: isRequesting,
              onBuy: _selectedIndex == i
                  ? () => _handleBuy(context, bloc, pkg.id,
                      double.tryParse(pkg.price) ?? 0, state.paymentMethods)
                  : null,
            ),
          );
        }),
      ],
    );
  }
}

// ── Pending request banner ────────────────────────────────────────────────

class _PendingRequestBanner extends StatelessWidget {
  final PointPurchaseRequestModel pending;

  const _PendingRequestBanner({required this.pending});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.orange.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.orange.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.orangeLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.hourglass_top_rounded,
              color: AppColors.orange,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.migratedText180,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  localizedText(
                    ar: '${pending.points} نقطة مقابل ${context.priceString(double.tryParse(pending.price) ?? 0)} — بانتظار مراجعة الإدارة',
                    en: '${pending.points} point for ${context.priceString(double.tryParse(pending.price) ?? 0)} — Pending management review',
                  ),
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
    );
  }
}

// ── Error view ──────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 56, color: AppColors.textHint),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(l.retry),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
