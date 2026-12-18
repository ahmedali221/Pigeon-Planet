import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/error_message_resolver.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/auction_item_model.dart';
import '../../model/datasources/auctions_remote_datasource.dart';
import '../pages/auction_type_select_page.dart';

/// Shown to the auction owner when an instant-auction winner never paid:
/// pick what happens next — offer to the next bidder, relist, or archive.
class UnpaidWinDecisionCard extends StatefulWidget {
  final AuctionItemModel item;
  final VoidCallback onChanged;

  const UnpaidWinDecisionCard({
    super.key,
    required this.item,
    required this.onChanged,
  });

  @override
  State<UnpaidWinDecisionCard> createState() => _UnpaidWinDecisionCardState();
}

class _UnpaidWinDecisionCardState extends State<UnpaidWinDecisionCard> {
  bool _busy = false;

  Future<void> _choose(String action) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l = AppLocalizations.of(context);
    try {
      await sl<AuctionsRemoteDataSource>().resolveUnpaidWin(
        widget.item.id,
        action,
      );
      messenger.showSnackBar(SnackBar(content: Text(l.unpaidWinDone)));
      widget.onChanged();
      if (action == 'relist') {
        await navigator.push(
          MaterialPageRoute(builder: (_) => const AuctionTypeSelectPage()),
        );
      }
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(resolveErrorMessage(error)),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.orangeLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.orange.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.unpaidWinTitle,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l.unpaidWinMessage,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          _DecisionOption(
            icon: Icons.person_add_alt_1_rounded,
            title: l.unpaidWinSecondBidder,
            hint: l.unpaidWinSecondBidderHint,
            enabled: !_busy,
            onTap: () => _choose('second_bidder'),
          ),
          _DecisionOption(
            icon: Icons.replay_rounded,
            title: l.unpaidWinRelist,
            hint: l.unpaidWinRelistHint,
            enabled: !_busy,
            onTap: () => _choose('relist'),
          ),
          _DecisionOption(
            icon: Icons.inventory_2_outlined,
            title: l.unpaidWinArchive,
            hint: l.unpaidWinArchiveHint,
            enabled: !_busy,
            onTap: () => _choose('archived'),
          ),
        ],
      ),
    );
  }
}

class _DecisionOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String hint;
  final bool enabled;
  final VoidCallback onTap;

  const _DecisionOption({
    required this.icon,
    required this.title,
    required this.hint,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        hint,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
