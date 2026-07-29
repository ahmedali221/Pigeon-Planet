import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/datasources/points_remote_datasource.dart';

import '../../../../l10n/app_localizations.dart';

class PointsHistoryPage extends StatefulWidget {
  const PointsHistoryPage({super.key});

  @override
  State<PointsHistoryPage> createState() => _PointsHistoryPageState();
}

class _PointsHistoryPageState extends State<PointsHistoryPage> {
  static const int _pageSize = 20;

  int _page = 1;
  int _count = 0;
  List<PointTransactionModel> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({int page = 1}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await sl<PointsRemoteDataSource>().fetchTransactionPage(
        page,
      );
      setState(() {
        _page = page;
        _count = result.count;
        _items = result.results;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _loading = false;
        _error = AppLocalizations.of(context).pointsLoadError;
      });
    }
  }

  int get _totalPages => (_count / _pageSize).ceil().clamp(1, 9999);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: AppLocalizations.of(context).pointsHistoryTitle,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: Colors.white),
            onPressed: _loading ? null : () => _load(page: _page),
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : _error != null
          ? _ErrorState(
              message: _error!,
              onRetry: () => _load(page: _page),
            )
          : _items.isEmpty
          ? const _EmptyState()
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                    itemCount: _items.length,
                    itemBuilder: (_, i) => _TransactionTile(tx: _items[i]),
                  ),
                ),
                _PaginationBar(
                  page: _page,
                  totalPages: _totalPages,
                  count: _count,
                  pageSize: _pageSize,
                  onPrev: _page > 1 ? () => _load(page: _page - 1) : null,
                  onNext: _page < _totalPages
                      ? () => _load(page: _page + 1)
                      : null,
                ),
              ],
            ),
    );
  }
}

// ── Pagination bar ─────────────────────────────────────────────────────────────

class _PaginationBar extends StatelessWidget {
  final int page;
  final int totalPages;
  final int count;
  final int pageSize;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  const _PaginationBar({
    required this.page,
    required this.totalPages,
    required this.count,
    required this.pageSize,
    this.onPrev,
    this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final from = (page - 1) * pageSize + 1;
    final to = (page * pageSize).clamp(0, count);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Text(
            AppLocalizations.of(context).pointsPaginationLabel(from, to, count),
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          Spacer(),
          IconButton(
            icon: Icon(Icons.chevron_right_rounded),
            color: onPrev != null ? AppColors.primary : AppColors.textHint,
            onPressed: onPrev,
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(minWidth: 36, minHeight: 36),
          ),
          Text(
            '$page / $totalPages',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          IconButton(
            icon: Icon(Icons.chevron_left_rounded),
            color: onNext != null ? AppColors.primary : AppColors.textHint,
            onPressed: onNext,
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(minWidth: 36, minHeight: 36),
          ),
        ],
      ),
    );
  }
}

// ── Transaction tile ───────────────────────────────────────────────────────────

class _TransactionTile extends StatelessWidget {
  final PointTransactionModel tx;

  const _TransactionTile({required this.tx});

  bool get _isEarn => tx.transactionType == 'earn';
  bool get _isSpend => tx.transactionType == 'spend';

  Color get _color {
    if (_isEarn) return AppColors.primary;
    if (_isSpend) return AppColors.orange;
    return AppColors.textSecondary;
  }

  IconData get _icon {
    switch (tx.sourceType) {
      case 'lucky_wheel':
        return Icons.casino_outlined;
      case 'cashback_points_purchase':
        return Icons.currency_exchange_rounded;
      case 'badge_purchased':
        return Icons.military_tech_outlined;
      case 'auction_completed':
      case 'auction_posted':
      case 'first_bid_completed':
        return Icons.gavel_rounded;
      case 'order_completed_amount':
      case 'order_completed_bonus':
        return Icons.shopping_bag_outlined;
      case 'rating_received':
        return Icons.star_border_rounded;
      case 'referral_accepted':
        return Icons.person_add_alt_rounded;
      case 'season_winner':
        return Icons.emoji_events_outlined;
      case 'manager_adjustment':
        return Icons.admin_panel_settings_outlined;
      case 'onboarding':
        return Icons.waving_hand_outlined;
      default:
        return _isEarn
            ? Icons.add_circle_outline_rounded
            : Icons.remove_circle_outline_rounded;
    }
  }

  String _transactionTypeLabel(BuildContext context) {
    final isAr = Directionality.of(context) == TextDirection.rtl;
    switch (tx.transactionType) {
      case 'earn':
        return isAr ? AppLocalizations.of(context).pointsLabel2 : 'Earned points';
      case 'spend':
        return isAr ? AppLocalizations.of(context).pointsLabel3 : 'Spent points';
      case 'expire':
        return isAr ? AppLocalizations.of(context).no82 : 'Expired points';
      default:
        return tx.transactionTypeDisplay.isNotEmpty
            ? tx.transactionTypeDisplay
            : tx.transactionType;
    }
  }

  String _sourceLabel(BuildContext context) {
    final isAr = Directionality.of(context) == TextDirection.rtl;
    final raw = tx.sourceType ?? '';
    final en = <String, String>{
      'onboarding': 'Account registration',
      'lucky_wheel': 'Lucky wheel',
      'auction_completed': 'Auction completed',
      'order_completed_amount': 'Order value reward',
      'order_completed_bonus': 'Order completion bonus',
      'auction_posted': 'Auction published',
      'rating_received': 'Rating received',
      'referral_accepted': 'Referral accepted',
      'first_bid_completed': 'First completed bid',
      'season_winner': 'Season winner',
      'cashback_points_purchase': 'Cashback conversion',
      'badge_purchased': 'Badge purchase',
      'manager_adjustment': 'Admin adjustment',
    };
    final ar = <String, String>{
      'onboarding': AppLocalizations.of(context).tsjylHsab,
      'lucky_wheel': AppLocalizations.of(context).luckyWheelTitle,
      'auction_completed': AppLocalizations.of(context).auction37,
      'order_completed_amount': AppLocalizations.of(context).mkafaaQymaAltlb,
      'order_completed_bonus': AppLocalizations.of(context).mkafaaItmamAltlb,
      'auction_posted': AppLocalizations.of(context).auction38,
      'rating_received': AppLocalizations.of(context).rating2,
      'referral_accepted': AppLocalizations.of(context).qbwlIhala,
      'first_bid_completed': AppLocalizations.of(context).awlMzaydaMktmla,
      'season_winner': AppLocalizations.of(context).fayzBalmwsm,
      'cashback_points_purchase': AppLocalizations.of(context).thwylKashbak,
      'badge_purchased': AppLocalizations.of(context).shraShara,
      'manager_adjustment': AppLocalizations.of(context).edit5,
    };
    if (raw.isEmpty) return isAr ? AppLocalizations.of(context).notSpecified2 : 'No source';
    if (isAr && (tx.sourceTypeDisplay ?? '').isNotEmpty) {
      return tx.sourceTypeDisplay!;
    }
    return (isAr ? ar[raw] : en[raw]) ?? tx.sourceTypeDisplay ?? raw;
  }

  String _formattedCreated() {
    final parsed = DateTime.tryParse(tx.created);
    if (parsed == null) return tx.created;
    final local = parsed.toLocal();
    final date =
        '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
    final time =
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    return '$date  $time';
  }

  String _title(BuildContext context) {
    final reason = tx.reason.trim();
    if (reason.isNotEmpty) return reason;
    return AppLocalizations.of(context).pointsTransactionFallback;
  }

  String _signedPoints(BuildContext context) {
    final isAr = Directionality.of(context) == TextDirection.rtl;
    final sign = _isEarn ? '+' : '-';
    final unit = isAr ? AppLocalizations.of(context).nqta : 'pts';
    return '$sign${tx.points} $unit';
  }

  String _sourceMeaning(BuildContext context) {
    final isAr = Directionality.of(context) == TextDirection.rtl;
    switch (tx.sourceType) {
      case 'onboarding':
        return isAr
            ? AppLocalizations.of(context).mkafaaTrhybyaBadTsjylAlhsab
            : 'A welcome reward after account registration.';
      case 'lucky_wheel':
        return isAr
            ? AppLocalizations.of(context).pointsLabel4
            : 'Points won from the lucky wheel.';
      case 'auction_completed':
        return isAr
            ? AppLocalizations.of(context).auction39
            : 'A reward connected to a completed auction.';
      case 'order_completed_amount':
        return isAr
            ? AppLocalizations.of(context).mkafaaMhswbaBnaAlaQyma
            : 'A reward calculated from the order value.';
      case 'order_completed_bonus':
        return isAr
            ? AppLocalizations.of(context).mkafaaIdafyaBsbbItmamAltlb
            : 'An extra bonus for completing the order.';
      case 'auction_posted':
        return isAr
            ? AppLocalizations.of(context).pointsLabel5
            : 'Points added for publishing an auction.';
      case 'rating_received':
        return isAr
            ? AppLocalizations.of(context).pointsLabel6
            : 'Points connected to a rating on your profile.';
      case 'referral_accepted':
        return isAr
            ? AppLocalizations.of(context).mkafaaBsbbQbwlIhalaAw
            : 'A reward for an accepted referral or invite.';
      case 'first_bid_completed':
        return isAr
            ? AppLocalizations.of(context).mkafaaAwlMzaydaMktmla
            : 'A reward for your first completed bid.';
      case 'season_winner':
        return isAr
            ? AppLocalizations.of(context).mkafaaMrtbtaBntyjaAwFwz
            : 'A reward connected to a season result or win.';
      case 'cashback_points_purchase':
        return isAr
            ? AppLocalizations.of(context).pointsLabel7
            : 'Cashback balance converted into points.';
      case 'badge_purchased':
        return isAr ? AppLocalizations.of(context).pointsLabel8 : 'Points spent to buy a badge.';
      case 'manager_adjustment':
        return isAr
            ? AppLocalizations.of(context).edit6
            : 'An adjustment made by the admin team.';
      default:
        return isAr
            ? AppLocalizations.of(context).save8
            : 'This movement was recorded in your points wallet.';
    }
  }

  String _plainExplanation(BuildContext context) {
    final isAr = Directionality.of(context) == TextDirection.rtl;
    final source = _sourceMeaning(context);
    if (_isEarn) {
      return isAr
          ? 'تمت إضافة ${tx.points} نقطة إلى رصيدك. السبب: ${_title(context)}. بعد هذه العملية أصبح رصيدك ${tx.balanceAfter} نقطة. $source'
          : '${tx.points} points were added to your balance. Reason: ${_title(context)}. After this transaction your balance became ${tx.balanceAfter} points. $source';
    }
    if (_isSpend) {
      return isAr
          ? 'تم خصم ${tx.points} نقطة من رصيدك. السبب: ${_title(context)}. بعد هذه العملية أصبح رصيدك ${tx.balanceAfter} نقطة. $source'
          : '${tx.points} points were deducted from your balance. Reason: ${_title(context)}. After this transaction your balance became ${tx.balanceAfter} points. $source';
    }
    return isAr
        ? 'تغير رصيدك بقيمة ${tx.points} نقطة. السبب: ${_title(context)}. الرصيد بعد العملية ${tx.balanceAfter} نقطة. $source'
        : 'Your balance changed by ${tx.points} points. Reason: ${_title(context)}. Balance after the transaction is ${tx.balanceAfter} points. $source';
  }

  void _showDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TransactionDetailsSheet(
        tx: tx,
        color: _color,
        icon: _icon,
        title: _title(context),
        typeLabel: _transactionTypeLabel(context),
        sourceLabel: _sourceLabel(context),
        sourceMeaning: _sourceMeaning(context),
        explanation: _plainExplanation(context),
        signedPoints: _signedPoints(context),
        created: _formattedCreated(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final color = _color;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _showDetails(context),
        child: Container(
          margin: EdgeInsets.only(bottom: 10),
          padding: EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(_icon, color: color, size: 21),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _title(context),
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _InfoChip(
                              label: _transactionTypeLabel(context),
                              color: color,
                            ),
                            _InfoChip(
                              label: _sourceLabel(context),
                              color: AppColors.blue,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _signedPoints(context),
                        style: TextStyle(
                          color: color,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        l.pointsBalanceAfter(tx.balanceAfter),
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 12),
              Divider(height: 1, color: AppColors.divider),
              SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 8,
                children: [
                  _MetaText(
                    icon: Icons.schedule_rounded,
                    text: _formattedCreated(),
                  ),
                  _MetaText(
                    icon: Icons.receipt_long_outlined,
                    text: '#${tx.id}',
                  ),
                  if ((tx.sourceId ?? '').isNotEmpty)
                    _MetaText(
                      icon: Icons.link_rounded,
                      text: '${_sourceLabel(context)} #${tx.sourceId}',
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TransactionDetailsSheet extends StatelessWidget {
  final PointTransactionModel tx;
  final Color color;
  final IconData icon;
  final String title;
  final String typeLabel;
  final String sourceLabel;
  final String sourceMeaning;
  final String explanation;
  final String signedPoints;
  final String created;

  const _TransactionDetailsSheet({
    required this.tx,
    required this.color,
    required this.icon,
    required this.title,
    required this.typeLabel,
    required this.sourceLabel,
    required this.sourceMeaning,
    required this.explanation,
    required this.signedPoints,
    required this.created,
  });

  @override
  Widget build(BuildContext context) {
    final isAr = Directionality.of(context) == TextDirection.rtl;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Container(
        margin: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 20 + bottomInset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isAr
                              ? AppLocalizations.of(context).pointsLabel9
                              : 'Points movement details',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          title,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded),
                    color: AppColors.textSecondary,
                    onPressed: () => Navigator.of(context).pop(),
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(minWidth: 36, minHeight: 36),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: color.withValues(alpha: 0.18)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? AppLocalizations.of(context).mathaYanyHtha : 'What does this mean?',
                      style: TextStyle(
                        color: color,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      explanation,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              Text(
                isAr ? AppLocalizations.of(context).tfasylAlamlya : 'Transaction details',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              _DetailRow(label: isAr ? AppLocalizations.of(context).alsbb : 'Reason', value: title),
              _DetailRow(
                label: isAr ? AppLocalizations.of(context).nwaAlhrka : 'Movement type',
                value: typeLabel,
              ),
              _DetailRow(
                label: isAr ? AppLocalizations.of(context).pointsLabel10 : 'Points',
                value: signedPoints,
                valueColor: color,
              ),
              _DetailRow(
                label: isAr ? AppLocalizations.of(context).alrsydBadAlamlya : 'Balance after',
                value: '${tx.balanceAfter}',
              ),
              _DetailRow(label: isAr ? AppLocalizations.of(context).almsdr : 'Source', value: sourceLabel),
              _DetailRow(
                label: isAr ? AppLocalizations.of(context).shrhAlmsdr : 'Source meaning',
                value: sourceMeaning,
              ),
              if ((tx.sourceType ?? '').isNotEmpty)
                _DetailRow(
                  label: isAr ? AppLocalizations.of(context).kwdAlmsdr : 'Source code',
                  value: tx.sourceType!,
                ),
              if ((tx.sourceId ?? '').isNotEmpty)
                _DetailRow(
                  label: isAr ? AppLocalizations.of(context).rqmAlmsdr : 'Source ID',
                  value: tx.sourceId!,
                ),
              _DetailRow(
                label: isAr ? AppLocalizations.of(context).rqmAlamlya : 'Transaction ID',
                value: '#${tx.id}',
              ),
              if (tx.profileId != null)
                _DetailRow(
                  label: isAr ? AppLocalizations.of(context).rqmAlmlf : 'Profile ID',
                  value: '${tx.profileId}',
                ),
              _DetailRow(
                label: isAr ? AppLocalizations.of(context).altarykhWalwqt : 'Date and time',
                value: created,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor ?? AppColors.textPrimary,
                fontSize: 13,
                fontWeight: valueColor == null
                    ? FontWeight.w600
                    : FontWeight.bold,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final Color color;

  const _InfoChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MetaText extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaText({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.textHint),
        SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
      ],
    );
  }
}

// ── Empty / Error states ───────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long_rounded, size: 56, color: AppColors.textHint),
          SizedBox(height: 12),
          Text(
            l.noPointsTransactions,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 56, color: AppColors.textHint),
            SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: Icon(Icons.refresh_rounded, size: 18),
              label: Text(AppLocalizations.of(context).retry),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
