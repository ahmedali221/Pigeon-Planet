import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/ownership_transfer_model.dart';
import '../../viewmodel/transfers_bloc.dart';
import '../widgets/transfer_widgets.dart';
import 'transfer_detail_page.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

class TransferHistoryPage extends StatelessWidget {
  final int? assetId;
  final String? assetTitle;

  const TransferHistoryPage({super.key, this.assetId, this.assetTitle});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<TransfersBloc>()..add(TransfersLoadRequested(assetId: assetId)),
      child: _TransferHistoryView(assetTitle: assetTitle),
    );
  }
}

class _TransferHistoryView extends StatelessWidget {
  final String? assetTitle;
  const _TransferHistoryView({this.assetTitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: assetTitle != null
            ? AppLocalizations.of(context).sjlMlkya(assetTitle!)
            : AppLocalizations.of(context).sjlNqlAlmlkya,
      ),
      body: BlocBuilder<TransfersBloc, TransfersState>(
        builder: (context, state) {
          if (state.status == TransfersStatus.loading ||
              state.status == TransfersStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == TransfersStatus.error) {
            return _ErrorState(
              message: state.errorMessage,
              onRetry: () => context.read<TransfersBloc>().add(
                TransfersLoadRequested(assetId: null),
              ),
            );
          }

          if (state.transfers.isEmpty) {
            return const _EmptyState();
          }

          return RefreshIndicator(
            onRefresh: () async => context.read<TransfersBloc>().add(
              TransfersLoadRequested(assetId: null),
            ),
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: state.transfers.length,
              itemBuilder: (context, i) =>
                  _TransferTile(transfer: state.transfers[i]),
            ),
          );
        },
      ),
    );
  }
}

class _TransferTile extends StatelessWidget {
  final OwnershipTransferModel transfer;
  const _TransferTile({required this.transfer});

  Color get _typeColor => transferTypeColor(transfer.transferType);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TransferDetailPage(transfer: transfer),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // bird headline + type badge
            Row(
              children: [
                // bird icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _typeColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.flutter_dash_rounded,
                    color: _typeColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                // bird name + date
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transfer.assetTitle.isNotEmpty
                            ? transfer.assetTitle
                            : AppLocalizations.of(context).birdNumber(
                                transfer.assetId ??
                                    transfer.auctionBirdId ??
                                    '-',
                              ),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _formatDate(transfer.createdAt),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TransferTypeBadge(label: transfer.typeLabel, color: _typeColor),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            // from → to row
            Row(
              children: [
                TransferProfileChip(
                  name: transfer.fromProfile?.displayName ?? AppLocalizations.of(context).malkAsly2,
                  icon: Icons.person_outline_rounded,
                  color: AppColors.textSecondary,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(
                    Icons.arrow_back_rounded,
                    size: 18,
                    color: AppColors.textHint,
                  ),
                ),
                TransferProfileChip(
                  name: transfer.toProfile.displayName,
                  icon: Icons.person_rounded,
                  color: AppColors.primary,
                ),
              ],
            ),
            if (transfer.note?.isNotEmpty == true) ...[
              const SizedBox(height: 8),
              Text(
                transfer.note!,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final d = dt.toLocal();
    return '${d.year}/${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.swap_horiz_rounded, size: 56, color: AppColors.textHint),
          SizedBox(height: 12),
          Text(
            l.migratedText234,
            style: TextStyle(
              fontSize: 15,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String? message;
  final VoidCallback onRetry;
  const _ErrorState({this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 48,
            color: AppColors.error,
          ),
          const SizedBox(height: 12),
          Text(
            message ?? l.errorOccurred7,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l.retry),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
