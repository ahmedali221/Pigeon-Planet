import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../core/widgets/price_text.dart';
import '../../model/auction_item_model.dart';
import '../../viewmodel/auction_wins_bloc.dart';
import 'auction_won_page.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

/// «مزاداتي الفائزة» — كل العناصر التي فاز بها العميل مع حالة الدفع لكل منها.
class MyWinsPage extends StatelessWidget {
  const MyWinsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuctionWinsBloc>(
      create: (_) => sl<AuctionWinsBloc>()..add(const MyWinsLoadRequested()),
      child: const _MyWinsView(),
    );
  }
}

class _MyWinsView extends StatelessWidget {
  const _MyWinsView();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(title: AppLocalizations.of(context).auction35),
      body: BlocBuilder<AuctionWinsBloc, AuctionWinsState>(
        builder: (context, state) {
          if (state.myWinsLoading && state.myWins.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (state.myWinsError != null && state.myWins.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: AppColors.error),
                    const SizedBox(height: 12),
                    Text(
                      state.myWinsError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context
                          .read<AuctionWinsBloc>()
                          .add(const MyWinsLoadRequested()),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(l.retry),
                    ),
                  ],
                ),
              ),
            );
          }
          if (state.myWins.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.emoji_events_outlined,
                      size: 64, color: AppColors.textHint),
                  SizedBox(height: 12),
                  Text(
                    l.migratedText052,
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 15),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async => context
                .read<AuctionWinsBloc>()
                .add(const MyWinsLoadRequested()),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.myWins.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) => _WinCard(item: state.myWins[i]),
            ),
          );
        },
      ),
    );
  }
}

class _WinCard extends StatelessWidget {
  final AuctionItemModel item;
  const _WinCard({required this.item});

  (String, Color) _statusInfo(AppLocalizations l) => switch (item.status) {
        'awaiting_deposit' => (l.bantzarAlarbwnDqyqa, AppColors.error),
        'reserved' => (l.mhjwzBantzarSdadAlmtbqy, AppColors.orange),
        'sold' => item.isConditional && item.depositPaidAt != null
            ? (l.mktmlTmNqlAlmlkya, AppColors.success)
            : item.winnerPaymentRequestId != null
                ? (l.bantzarMrajaaAldfa, AppColors.orange)
                : (l.bantzarAldfaAlkaml, AppColors.blue),
        _ => (l.expired2, AppColors.textSecondary),
      };

  @override
  Widget build(BuildContext context) {
    final (label, color) = _statusInfo(AppLocalizations.of(context));
    final imageUrl =
        item.bird.mediaUrls.isNotEmpty ? item.bird.mediaUrls.first : null;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AuctionWonPage(itemId: item.id)),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: imageUrl != null
                  ? Image.network(
                      imageUrl,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 60,
                        height: 60,
                        color: AppColors.primaryLight,
                        child: const Icon(Icons.flutter_dash_rounded,
                            color: AppColors.primary),
                      ),
                    )
                  : Container(
                      width: 60,
                      height: 60,
                      color: AppColors.primaryLight,
                      child: const Icon(Icons.flutter_dash_rounded,
                          color: AppColors.primary),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.bird.name.isNotEmpty
                        ? item.bird.name
                        : item.auctionTitle,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  DualPriceText(
                    item.currentPrice!,
                    item.currency,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border:
                          Border.all(color: color.withValues(alpha: 0.35)),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_back_ios_new_rounded,
                size: 16, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}
