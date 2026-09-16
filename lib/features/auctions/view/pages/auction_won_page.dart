import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/auction_labels.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/file_source_sheet.dart';
import '../../../../core/widgets/payment_process_steps_card.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../core/widgets/price_text.dart';
import '../../../auth/viewmodel/auth_bloc.dart';
import '../../../chat/view/pages/chat_room_page.dart';
import '../../../chat/viewmodel/chat_bloc.dart';
import '../../../payments/model/payments_repository.dart';
import '../../../payments/view/pages/payments_page.dart';
import '../../../promotions/view/widgets/promotion_grant_picker.dart';
import '../../model/auction_item_model.dart';
import '../../model/deposit_proof_model.dart';
import '../../viewmodel/auction_wins_bloc.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// صفحة "فزت بالمزاد" — تعرض حالة ما بعد الفوز وتقود الفائز خلال الدفع:
///
/// - مزاد فوري: دفع المبلغ كاملاً قبل الموعد النهائي الذي حدده البائع.
/// - مزاد مشروط بعربون: اختيار مدة السداد → دفع العربون خلال 60 دقيقة →
///   حجز الطير → سداد المبلغ المتبقي خلال المدة المختارة.
class AuctionWonPage extends StatelessWidget {
  final int itemId;

  const AuctionWonPage({super.key, required this.itemId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuctionWinsBloc>(
      create: (_) =>
          sl<AuctionWinsBloc>()..add(AuctionWinLoadRequested(itemId)),
      child: _AuctionWonView(itemId: itemId),
    );
  }
}

class _AuctionWonView extends StatelessWidget {
  final int itemId;
  const _AuctionWonView({required this.itemId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(title: AppLocalizations.of(context).auction32),
      body: BlocConsumer<AuctionWinsBloc, AuctionWinsState>(
        listenWhen: (p, c) => (p.isSubmittingDeposit && !c.isSubmittingDeposit),
        listener: (context, state) {
          if (state.depositError != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.depositError!),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else if (state.depositSubmitted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context).migratedText032),
                backgroundColor: AppColors.success,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.isLoading && state.item == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (state.loadError != null && state.item == null) {
            return _ErrorRetry(
              message: state.loadError!,
              onRetry: () => context.read<AuctionWinsBloc>().add(
                AuctionWinLoadRequested(itemId),
              ),
            );
          }
          final item = state.item;
          if (item == null) return const SizedBox.shrink();

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async => context.read<AuctionWinsBloc>().add(
              AuctionWinLoadRequested(itemId),
            ),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _WonHeaderCard(item: item),
                const SizedBox(height: 12),
                if (item.auctionSellerId != null) ...[
                  _ContactSellerButton(item: item),
                  const SizedBox(height: 12),
                ],
                ..._buildStateSection(context, item, state),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildStateSection(
    BuildContext context,
    AuctionItemModel item,
    AuctionWinsState state,
  ) {
    final myProfileId = _profileIdOf(context);
    final iAmWinner = item.winnerId != null && item.winnerId == myProfileId;

    // الفوز أُلغي أو انتهى (لا فائز، أو فائز آخر بعد الترسية على غيره)
    if (!iAmWinner) {
      return [
        _InfoBanner(
          icon: Icons.info_outline_rounded,
          color: AppColors.textSecondary,
          title: AppLocalizations.of(context).active4,
          body: item.isDepositForfeited
              ? AppLocalizations.of(context).anthtMhlaSdadAlmblghAlmtbqy
              : AppLocalizations.of(context).cancel3,
        ),
      ];
    }

    if (item.isAwaitingDeposit) {
      final proof = item.depositProof;
      if (proof != null && proof.isPending) {
        return [
          _DepositCountdownCard(deadline: item.depositDueAt),
          const SizedBox(height: 12),
          _InfoBanner(
            icon: Icons.hourglass_top_rounded,
            color: AppColors.orange,
            title: AppLocalizations.of(context).alarbwnQydAlmrajaa,
            body: AppLocalizations.of(context).depositProofPendingApproval(
              context.dualPriceString(proof.amount ?? 0, item.currency),
              proof.tierDays ?? '-',
            ),
          ),
        ];
      }
      return [
        _DepositCountdownCard(deadline: item.depositDueAt),
        const SizedBox(height: 12),
        if (proof != null && proof.isRejected) ...[
          _InfoBanner(
            icon: Icons.error_outline_rounded,
            color: AppColors.error,
            title: AppLocalizations.of(context).tmRfdIthbatAlarbwn,
            body: proof.rejectionReason.isNotEmpty
                ? AppLocalizations.of(context).submit2(proof.rejectionReason)
                : AppLocalizations.of(context).submit3,
          ),
          const SizedBox(height: 12),
        ],
        _DepositSubmitSection(
          item: item,
          isSubmitting: state.isSubmittingDeposit,
        ),
      ];
    }

    if (item.isReserved) {
      return [
        _InfoBanner(
          icon: Icons.verified_rounded,
          color: AppColors.success,
          title: AppLocalizations.of(context).altyrMhjwzBasmk,
          body: AppLocalizations.of(context).migratedText033,
        ),
        const SizedBox(height: 12),
        _BalanceCard(item: item),
        const SizedBox(height: 12),
        if (item.auctionPaymentMethods.isNotEmpty) ...[
          _PaymentMethodsCard(methods: item.auctionPaymentMethods),
          const SizedBox(height: 12),
        ],
        _PayButton(
          item: item,
          label: item.winnerPaymentRequestId != null
              ? AppLocalizations.of(context).view2
              : AppLocalizations.of(context).sdadAlmblghAlmtbqy,
          amount: item.remainingAmount ?? item.currentPrice!,
        ),
      ];
    }

    if (item.isSold) {
      // Payment approved but ownership hasn't moved yet — it waits for the
      // buyer to confirm they physically received the bird (spec §3.9).
      if (item.isPaymentApproved && !item.isReceiptConfirmed) {
        return [
          _InfoBanner(
            icon: Icons.local_shipping_outlined,
            color: AppColors.primary,
            title: localizedText(
              ar: 'بانتظار تأكيد الاستلام',
              en: 'Awaiting your receipt confirmation',
            ),
            body: localizedText(
              ar: 'تمت الموافقة على الدفع. تواصل مع البائع عبر الدردشة '
                  'لتنسيق الاستلام، ثم اضغط "تأكيد الاستلام" بمجرد استلام '
                  'الطائر فعلياً لنقل الملكية إليك.',
              en: 'Payment was approved. Contact the seller in chat to '
                  'arrange collection, then tap "Confirm Receipt" once you '
                  'actually have the bird to transfer ownership to you.',
            ),
          ),
          const SizedBox(height: 12),
          _ConfirmReceiptButton(item: item),
          const SizedBox(height: 12),
          _ViewPaymentsButton(itemId: item.id),
        ];
      }
      // اكتمل البيع فعلياً: الدفع معتمد وتم تأكيد الاستلام ونُقلت الملكية
      if (item.isPaymentApproved && item.isReceiptConfirmed) {
        return [
          _InfoBanner(
            icon: Icons.emoji_events_rounded,
            color: AppColors.success,
            title: AppLocalizations.of(context).tmItmamAlshra,
            body: AppLocalizations.of(context).tmAatmadAldfaWnqlMlkya,
          ),
          const SizedBox(height: 12),
          _ViewPaymentsButton(itemId: item.id),
        ];
      }
      // بانتظار الدفع الكامل أو مراجعة البائع
      return [
        if (item.finalPaymentDueAt != null) ...[
          _FinalDeadlineCard(deadline: item.finalPaymentDueAt!),
          const SizedBox(height: 12),
        ],
        _InstantAmountCard(item: item),
        const SizedBox(height: 12),
        if (item.auctionPaymentMethods.isNotEmpty) ...[
          _PaymentMethodsCard(methods: item.auctionPaymentMethods),
          const SizedBox(height: 12),
        ],
        _PayButton(
          item: item,
          label: item.winnerPaymentRequestId != null
              ? AppLocalizations.of(context).view3
              : AppLocalizations.of(context).submit4,
          amount: item.currentPrice!,
        ),
      ];
    }

    return [
      _InfoBanner(
        icon: Icons.info_outline_rounded,
        color: AppColors.textSecondary,
        title: AppLocalizations.of(context).notAvailable3,
        body: AppLocalizations.of(context).no68,
      ),
    ];
  }

  int? _profileIdOf(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthSuccess) return authState.user.profileId;
    if (authState is AuthSwitchingProfile) return authState.user.profileId;
    if (authState is AuthProfileSwitchFailure) return authState.user.profileId;
    return null;
  }
}

class _ContactSellerButton extends StatelessWidget {
  final AuctionItemModel item;

  const _ContactSellerButton({required this.item});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (_) =>
                  sl<ChatBloc>()
                    ..add(const ChatStarted(profileType: 'Customer')),
              child: ChatRoomPage(
                receiverProfileId: item.auctionSellerId!,
                partnerNickname: item.auctionSellerNickname,
              ),
            ),
          ),
        ),
        icon: const Icon(Icons.chat_bubble_outline_rounded),
        label: Text(
          localizedText(
            ar: 'قم بالتواصل عبر الرسائل',
            en: 'Contact via messages',
          ),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

// ── Header: bird + winning bid ────────────────────────────────────────────────

class _WonHeaderCard extends StatelessWidget {
  final AuctionItemModel item;
  const _WonHeaderCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final imageUrl = item.bird.mediaUrls.isNotEmpty
        ? item.bird.mediaUrls.first
        : null;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
          begin: AlignmentDirectional.centerEnd,
          end: AlignmentDirectional.centerStart,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: imageUrl != null
                ? Image.network(
                    imageUrl,
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const _BirdPlaceholder(),
                  )
                : const _BirdPlaceholder(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      color: Colors.amber,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        item.bird.name.isNotEmpty
                            ? item.bird.name
                            : item.auctionTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.auctionTitle,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                DualPriceText(
                  item.currentPrice!,
                  item.currency,
                  prefix: AppLocalizations.of(context).mzaydtkAlfayza,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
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

class _BirdPlaceholder extends StatelessWidget {
  const _BirdPlaceholder();

  @override
  Widget build(BuildContext context) => Container(
    width: 72,
    height: 72,
    color: Colors.white24,
    child: const Icon(
      Icons.flutter_dash_rounded,
      color: Colors.white,
      size: 32,
    ),
  );
}

// ── Countdown widgets ─────────────────────────────────────────────────────────

class _CountdownText extends StatefulWidget {
  final DateTime deadline;
  final TextStyle style;

  const _CountdownText({required this.deadline, required this.style});

  @override
  State<_CountdownText> createState() => _CountdownTextState();
}

class _CountdownTextState extends State<_CountdownText> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final diff = widget.deadline.difference(DateTime.now());
    if (diff.isNegative) {
      return Text(
        AppLocalizations.of(context).deadlineExpired,
        style: widget.style,
      );
    }
    final String text;
    if (diff.inDays > 0) {
      text = AppLocalizations.of(
        context,
      ).durationDaysHours(diff.inDays, diff.inHours % 24);
    } else {
      final h = diff.inHours;
      final m = (diff.inMinutes % 60).toString().padLeft(2, '0');
      final s = (diff.inSeconds % 60).toString().padLeft(2, '0');
      text = h > 0 ? '$h:$m:$s' : '$m:$s';
    }
    return Text(text, style: widget.style, textDirection: TextDirection.ltr);
  }
}

class _DepositCountdownCard extends StatelessWidget {
  final DateTime? deadline;
  const _DepositCountdownCard({required this.deadline});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.timer_outlined, color: AppColors.error, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.migratedText034,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                if (deadline != null)
                  _CountdownText(
                    deadline: deadline!,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.error,
                    ),
                  ),
                const SizedBox(height: 2),
                Text(
                  l.migratedText035,
                  style: TextStyle(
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

class _FinalDeadlineCard extends StatelessWidget {
  final DateTime deadline;
  const _FinalDeadlineCard({required this.deadline});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.orange.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.orange.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.event_rounded, color: AppColors.orange, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.migratedText036,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                _CountdownText(
                  deadline: deadline,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.orange,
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

// ── Deposit submission (conditional auctions) ────────────────────────────────

class _DepositSubmitSection extends StatefulWidget {
  final AuctionItemModel item;
  final bool isSubmitting;

  const _DepositSubmitSection({required this.item, required this.isSubmitting});

  @override
  State<_DepositSubmitSection> createState() => _DepositSubmitSectionState();
}

class _DepositSubmitSectionState extends State<_DepositSubmitSection> {
  DepositTier? _selectedTier;
  String? _selectedMethod;
  PlatformFile? _proofFile;

  @override
  void initState() {
    super.initState();
    if (widget.item.auctionDepositTiers.length == 1) {
      _selectedTier = widget.item.auctionDepositTiers.first;
    }
    if (widget.item.auctionPaymentMethods.length == 1) {
      _selectedMethod = widget.item.auctionPaymentMethods.keys.first;
    }
  }

  double? get _depositAmount => _selectedTier != null
      ? widget.item.currentPrice! * _selectedTier!.percent / 100
      : null;

  bool get _canSubmit =>
      _selectedTier != null &&
      _selectedMethod != null &&
      _proofFile != null &&
      !widget.isSubmitting;

  Future<void> _pickProof() async {
    final file = await FileSourceSheet.show(
      context,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (file != null) setState(() => _proofFile = file);
  }

  void _submit() {
    context.read<AuctionWinsBloc>().add(
      DepositSubmitRequested(
        itemId: widget.item.id,
        tierDays: _selectedTier!.days,
        paymentMethod: _selectedMethod!,
        proofFile: _proofFile!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).migratedText037,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.auctionDepositTiers.length <= 1
                ? AppLocalizations.of(context).auction33
                : AppLocalizations.of(context).nsbaAlarbwnTatmdAlaAlmda,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          if (item.auctionDepositTiers.length <= 1) ...[
            if (_selectedTier != null)
              _TierChip(
                tier: _selectedTier!,
                amount: item.currentPrice! * _selectedTier!.percent / 100,
                selected: true,
                onTap: null,
              ),
          ] else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: item.auctionDepositTiers
                  .map(
                    (tier) => _TierChip(
                      tier: tier,
                      amount: item.currentPrice! * tier.percent / 100,
                      selected: _selectedTier?.days == tier.days,
                      onTap: () => setState(() => _selectedTier = tier),
                    ),
                  )
                  .toList(),
            ),
          if (_depositAmount != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                localizedText(
                  ar: 'العربون المطلوب: ${context.dualPriceString(_depositAmount!, item.currency)}  •  المتبقي بعد العربون: ${context.dualPriceString(item.currentPrice! - _depositAmount!, item.currency)}',
                  en: 'Required deposit: ${context.dualPriceString(_depositAmount!, item.currency)} • Remaining after the deposit: ${context.dualPriceString(item.currentPrice! - _depositAmount!, item.currency)}',
                ),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context).migratedText038,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ...item.auctionPaymentMethods.entries.map(
            (entry) => _MethodTile(
              method: entry.key,
              account: entry.value,
              selected: _selectedMethod == entry.key,
              onTap: () => setState(() => _selectedMethod = entry.key),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context).migratedText039,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: widget.isSubmitting ? null : _pickProof,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                color: AppColors.pageBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _proofFile != null
                      ? AppColors.success
                      : AppColors.border,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _proofFile != null
                        ? Icons.check_circle_rounded
                        : Icons.upload_file_rounded,
                    color: _proofFile != null
                        ? AppColors.success
                        : AppColors.textSecondary,
                    size: 30,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _proofFile != null
                        ? _proofFile!.name
                        : AppLocalizations.of(context).no69,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _canSubmit ? _submit : null,
              icon: widget.isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
              label: Text(
                AppLocalizations.of(context).migratedText040,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: AppColors.primary.withValues(
                  alpha: 0.4,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TierChip extends StatelessWidget {
  final DepositTier tier;
  final double amount;
  final bool selected;
  final VoidCallback? onTap;

  const _TierChip({
    required this.tier,
    required this.amount,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.primaryLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Column(
          children: [
            Text(
              localizedText(ar: '${tier.days} يوم', en: '${tier.days} day'),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: selected ? Colors.white : AppColors.primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              localizedText(
                ar: 'عربون ${tier.percent}%',
                en: 'A deposit ${tier.percent}%',
              ),
              style: TextStyle(
                fontSize: 11,
                color: selected ? Colors.white70 : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  final String method;
  final String account;
  final bool selected;
  final VoidCallback onTap;

  const _MethodTile({
    required this.method,
    required this.account,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : AppColors.pageBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: selected ? AppColors.primary : AppColors.textSecondary,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    paymentMethodLabel(method, AppLocalizations.of(context)),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    account,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.end,
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.copy_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: account));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(AppLocalizations.of(context).migratedText041),
                    behavior: SnackBarBehavior.floating,
                    duration: Duration(seconds: 1),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Payment methods (read-only display) ──────────────────────────────────────

class _PaymentMethodsCard extends StatelessWidget {
  final Map<String, String> methods;
  const _PaymentMethodsCard({required this.methods});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).migratedText042,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ...methods.entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    paymentMethodLabel(entry.key, AppLocalizations.of(context)),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      entry.value,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                      textDirection: TextDirection.ltr,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(
                      Icons.copy_rounded,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: entry.value));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppLocalizations.of(context).migratedText041,
                          ),
                          behavior: SnackBarBehavior.floating,
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Reserved / balance ────────────────────────────────────────────────────────

class _BalanceCard extends StatelessWidget {
  final AuctionItemModel item;
  const _BalanceCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final remaining =
            item.remainingAmount ?? (item.currentPrice! - (item.depositAmount ?? 0));
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _AmountRow(
            label: AppLocalizations.of(context).mzaydtkAlfayza2,
            value: context.dualPriceString(item.currentPrice!, item.currency),
          ),
          const SizedBox(height: 8),
          _AmountRow(
            label: AppLocalizations.of(
              context,
            ).alarbwnAlmdfwaYwm(item.depositTierDays ?? '-'),
            value: '- ${context.dualPriceString(item.depositAmount ?? 0, item.currency)}',
            valueColor: AppColors.success,
          ),
          const Divider(height: 20, color: AppColors.divider),
          _AmountRow(
            label: AppLocalizations.of(context).almblghAlmtbqy,
            value: context.dualPriceString(remaining, item.currency),
            bold: true,
            valueColor: AppColors.primary,
          ),
          if (item.finalPaymentDueAt != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.timer_outlined,
                  size: 16,
                  color: AppColors.orange,
                ),
                const SizedBox(width: 6),
                Text(
                  AppLocalizations.of(context).migratedText043,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                _CountdownText(
                  deadline: item.finalPaymentDueAt!,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              AppLocalizations.of(context).migratedText044,
              style: TextStyle(fontSize: 11, color: AppColors.error),
            ),
          ],
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  const _AmountRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: bold ? 14 : 13,
            color: AppColors.textSecondary,
            fontWeight: bold ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 16 : 13,
            fontWeight: FontWeight.bold,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _InstantAmountCard extends StatelessWidget {
  final AuctionItemModel item;
  const _InstantAmountCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            l.migratedText045,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          DualPriceText(
            item.currentPrice!,
            item.currency,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Actions ───────────────────────────────────────────────────────────────────

class _PayButton extends StatelessWidget {
  final AuctionItemModel item;
  final String label;
  final double amount;

  const _PayButton({
    required this.item,
    required this.label,
    required this.amount,
  });

  Future<void> _startPayment(BuildContext context) async {
    if (item.winnerPaymentRequestId != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentsPage(pendingAuctionItemId: item.id),
        ),
      );
      return;
    }

    String note = '';
    PlatformFile? proofFile;
    int? selectedGrantId;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(AppLocalizations.of(context).migratedText046),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DualPriceText(
                  amount,
                  item.currency,
                  prefix: AppLocalizations.of(context).almblghAlmtlwb,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final file = await FileSourceSheet.show(
                      ctx,
                      allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
                    );
                    if (file != null) setState(() => proofFile = file);
                  },
                  icon: Icon(
                    proofFile != null
                        ? Icons.check_circle_rounded
                        : Icons.upload_file_rounded,
                    size: 18,
                    color: proofFile != null
                        ? AppColors.success
                        : AppColors.primary,
                  ),
                  label: Text(
                    proofFile != null
                        ? proofFile!.name
                        : AppLocalizations.of(context).irfaqIthbatAldfa,
                    style: const TextStyle(fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context).no70,
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => note = v,
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                PromotionGrantPicker(
                  selectedGrantId: selectedGrantId,
                  onSelected: (id) => setState(() => selectedGrantId = id),
                  currency: item.currency,
                  isEligible: (grant) => grant.isEligibleFor(
                    currency: item.currency,
                    amount: amount,
                  ),
                  // If this auction's post-raffle draw won the buyer a
                  // discount, suggest it by default here — they can still
                  // swap it for another grant or pay without one.
                  preferredGrantMatcher: (grant) =>
                      grant.sourceType == 'auction_raffle_prize' &&
                      grant.sourceId == item.auctionId.toString(),
                ),
                const PaymentProcessStepsCard(),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(AppLocalizations.of(context).cancel),
            ),
            ElevatedButton(
              onPressed: proofFile != null
                  ? () => Navigator.pop(ctx, true)
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: Text(
                AppLocalizations.of(context).send,
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && proofFile != null && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentsPage(
            pendingAuctionItemId: item.id,
            pendingBuyerNote: note.trim().isEmpty ? null : note.trim(),
            pendingProofFile: proofFile,
            pendingPromotionGrantId: selectedGrantId,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: () => _startPayment(context),
        icon: Icon(
          item.winnerPaymentRequestId != null
              ? Icons.receipt_long_rounded
              : Icons.payment_rounded,
          color: Colors.white,
          size: 18,
        ),
        label: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: item.winnerPaymentRequestId != null
              ? AppColors.primary
              : AppColors.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}

class _ConfirmReceiptButton extends StatefulWidget {
  final AuctionItemModel item;
  const _ConfirmReceiptButton({required this.item});

  @override
  State<_ConfirmReceiptButton> createState() => _ConfirmReceiptButtonState();
}

class _ConfirmReceiptButtonState extends State<_ConfirmReceiptButton> {
  bool _submitting = false;

  Future<void> _confirm() async {
    final requestId = widget.item.winnerPaymentRequestId;
    if (requestId == null) return;
    setState(() => _submitting = true);
    final result = await sl<PaymentsRepository>().confirmReceipt(requestId);
    if (!mounted) return;
    setState(() => _submitting = false);
    result.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(f.message), backgroundColor: AppColors.error),
      ),
      (_) => context.read<AuctionWinsBloc>().add(
        AuctionWinLoadRequested(widget.item.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: _submitting ? null : _confirm,
        icon: _submitting
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(
                Icons.check_circle_outline_rounded,
                color: Colors.white,
                size: 18,
              ),
        label: Text(
          localizedText(ar: 'تأكيد الاستلام', en: 'Confirm Receipt'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}

class _ViewPaymentsButton extends StatelessWidget {
  final int itemId;
  const _ViewPaymentsButton({required this.itemId});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PaymentsPage(pendingAuctionItemId: itemId),
          ),
        ),
        icon: const Icon(
          Icons.receipt_long_rounded,
          color: AppColors.primary,
          size: 18,
        ),
        label: Text(
          l.viewPaymentDetails,
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

// ── Shared bits ───────────────────────────────────────────────────────────────

class _InfoBanner extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String body;

  const _InfoBanner({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.5,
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

class _ErrorRetry extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorRetry({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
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
}
