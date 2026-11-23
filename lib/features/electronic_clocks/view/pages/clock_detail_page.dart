import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import 'package:pigeon_planet/core/widgets/price_text.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../promotions/model/user_promotion_grant_model.dart';
import '../../../promotions/view/widgets/promotion_grant_picker.dart';
import '../../model/electronic_clock_model.dart';
import '../../viewmodel/clocks_bloc.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
import 'my_clock_orders_page.dart';
import '../widgets/clock_payment_proof_sheet.dart';

class ClockDetailPage extends StatelessWidget {
  final int clockId;

  const ClockDetailPage({super.key, required this.clockId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ClocksBloc>()..add(ClockDetailRequested(clockId)),
      child: const _DetailBody(),
    );
  }
}

// ── Body ──────────────────────────────────────────────────────────────────────

class _DetailBody extends StatelessWidget {
  const _DetailBody();

  void _showOrderSheet(BuildContext context, ElectronicClockModel clock) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<ClocksBloc>(),
        child: _OrderSheet(
          clock: clock,
          onContinue: (draft) => _showPaymentSheet(context, clock, draft),
        ),
      ),
    );
  }

  void _showPaymentSheet(
    BuildContext context,
    ElectronicClockModel clock,
    ClockOrderDraft draft,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<ClocksBloc>(),
        child: ClockPaymentProofSheet(
          draft: draft,
          paymentMethods: clock.paymentMethods,
          onDone: () {
            context.read<ClocksBloc>().add(ClocksOrderReset());
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context).migratedText090),
                behavior: SnackBarBehavior.floating,
                action: SnackBarAction(
                  label: AppLocalizations.of(context).myClockOrdersEntryButton,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const MyClockOrdersPage(),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocBuilder<ClocksBloc, ClocksState>(
      buildWhen: (p, c) =>
          p.detailStatus != c.detailStatus ||
          p.selectedClock != c.selectedClock,
      builder: (context, state) {
        if (state.detailStatus == ClockDetailStatus.loading ||
            state.detailStatus == ClockDetailStatus.initial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (state.detailStatus == ClockDetailStatus.error) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline,
                      size: 48, color: AppColors.error),
                  const SizedBox(height: 12),
                  Text(state.errorMessage ?? l.errorOccurred7,
                      textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l.migratedText091),
                  ),
                ],
              ),
            ),
          );
        }

        final clock = state.selectedClock!;
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ClockImageSection(clock: clock),
                      const SizedBox(height: 12),
                      _InfoCard(clock: clock),
                      if (clock.videoUrl != null) ...[
                        const SizedBox(height: 12),
                        _ClockVideoSection(videoUrl: clock.videoUrl!),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              _BottomBar(
                clock: clock,
                onOrder: () => _showOrderSheet(context, clock),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Image section ─────────────────────────────────────────────────────────────

class _ClockImageSection extends StatelessWidget {
  final ElectronicClockModel clock;
  const _ClockImageSection({required this.clock});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final topPad = MediaQuery.of(context).padding.top;
    final imageUrl = clock.firstImageUrl;
    return SizedBox(
      height: 260,
      child: Stack(
        fit: StackFit.expand,
        children: [
          imageUrl != null
              ? Image.network(imageUrl, fit: BoxFit.cover)
              : Container(
                  color: AppColors.primaryLight,
                  child: const Center(
                    child: Icon(
                      Icons.timer_rounded,
                      color: AppColors.primary,
                      size: 80,
                    ),
                  ),
                ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.35],
                colors: [Colors.black38, Colors.transparent],
              ),
            ),
          ),
          Positioned(
            top: topPad + 8,
            right: 8,
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              color: Colors.white,
              style: IconButton.styleFrom(
                backgroundColor: Colors.black26,
                shape: const CircleBorder(),
              ),
            ),
          ),
          Positioned(
            bottom: 14,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                clock.brand,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 14,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: clock.inStock ? AppColors.success : AppColors.textHint,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    clock.inStock
                        ? Icons.check_circle_outline
                        : Icons.cancel_outlined,
                    color: Colors.white,
                    size: 13,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    clock.inStock ? l.mtah : AppLocalizations.of(context).nfthAlmkhzwn,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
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

// ── Info card ─────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final ElectronicClockModel clock;
  const _InfoCard({required this.clock});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (clock.reviewCount > 0)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Text(
                          clock.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 3),
                        const Icon(Icons.star_rounded,
                            color: Colors.amber, size: 16),
                      ],
                    ),
                    Text(
                      localizedText(ar: '${clock.reviewCount} تقييم', en: '${clock.reviewCount} Evaluation'),
                      style: const TextStyle(
                          fontSize: 10, color: AppColors.textHint),
                    ),
                  ],
                ),
              if (clock.reviewCount > 0) const SizedBox(width: 12),
              Expanded(
                child: Text(
                  clock.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          if (clock.description.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: 14),
            Text(
              l.description,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              clock.description,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
                height: 1.6,
              ),
            ),
          ],
          if (clock.features.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: 14),
            Text(
              l.featuresChip,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            ...clock.features.map((f) => _FeatureRow(label: f)),
          ],
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final String label;
  const _FeatureRow({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.primary, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Video section ─────────────────────────────────────────────────────────────

class _ClockVideoSection extends StatefulWidget {
  final String videoUrl;
  const _ClockVideoSection({required this.videoUrl});

  @override
  State<_ClockVideoSection> createState() => _ClockVideoSectionState();
}

class _ClockVideoSectionState extends State<_ClockVideoSection> {
  VideoPlayerController? _controller;
  bool _loading = false;

  @override
  void dispose() {
    _controller?.pause();
    _controller?.dispose();
    _controller = null;
    super.dispose();
  }

  Future<void> _startVideo() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final ctrl = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      await ctrl.initialize();
      ctrl.play();
      if (mounted) {
        setState(() {
          _controller = ctrl;
          _loading = false;
        });
      } else {
        ctrl.dispose();
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _togglePlayPause() {
    if (_controller == null) return;
    setState(() {
      _controller!.value.isPlaying
          ? _controller!.pause()
          : _controller!.play();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(14),
      ),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: _buildVideoView(),
      ),
    );
  }

  Widget _buildVideoView() {
    if (_controller != null && _controller!.value.isInitialized) {
      return GestureDetector(
        onTap: _togglePlayPause,
        child: Stack(
          fit: StackFit.expand,
          children: [
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller!.value.size.width,
                height: _controller!.value.size.height,
                child: VideoPlayer(_controller!),
              ),
            ),
            ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: _controller!,
              builder: (_, value, _) => value.isPlaying
                  ? const SizedBox.shrink()
                  : Container(
                      color: Colors.black38,
                      child: const Center(
                        child: Icon(Icons.play_circle_fill_rounded,
                            color: Colors.white, size: 64),
                      ),
                    ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              left: 0,
              child: VideoProgressIndicator(
                _controller!,
                allowScrubbing: true,
                colors: const VideoProgressColors(
                  playedColor: AppColors.primary,
                  backgroundColor: Colors.white24,
                  bufferedColor: Colors.white38,
                ),
                padding:
                    const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              ),
            ),
          ],
        ),
      );
    }

    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
      );
    }

    return GestureDetector(
      onTap: _startVideo,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.play_circle_outline_rounded,
                color: Colors.white70, size: 64),
            SizedBox(height: 10),
            Text(AppLocalizations.of(context).migratedText092,
                style: TextStyle(color: Colors.white60, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

// ── Bottom bar ────────────────────────────────────────────────────────────────

class _BottomBar extends StatelessWidget {
  final ElectronicClockModel clock;
  final VoidCallback onOrder;
  const _BottomBar({required this.clock, required this.onOrder});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: clock.inStock ? onOrder : null,
              icon: const Icon(Icons.shopping_cart_rounded, size: 18),
              label: Text(
                clock.inStock ? AppLocalizations.of(context).now6 : AppLocalizations.of(context).nfthAlmkhzwn2,
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.bold),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: AppColors.textHint,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.price,
                  style: TextStyle(fontSize: 11, color: AppColors.textHint)),
              PriceText(
                clock.price,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Order bottom sheet ────────────────────────────────────────────────────────

class _OrderSheet extends StatefulWidget {
  final ElectronicClockModel clock;

  /// The order is NOT created here: it is created in the payment sheet
  /// together with the chosen payment method + proof.
  final void Function(ClockOrderDraft draft) onContinue;

  const _OrderSheet({required this.clock, required this.onContinue});

  @override
  State<_OrderSheet> createState() => _OrderSheetState();
}

class _OrderSheetState extends State<_OrderSheet> {
  int _quantity = 1;
  int? _selectedGrantId;
  UserPromotionGrantModel? _selectedGrant;
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  double get _total => widget.clock.price * _quantity;

  // Backend caps a single order at 100 units regardless of stock on hand.
  int get _maxQuantity =>
      widget.clock.stockQuantity > 0
          ? (widget.clock.stockQuantity < 100 ? widget.clock.stockQuantity : 100)
          : 1;

  double? get _discountedTotal => _selectedGrant?.finalAmountAfter(_total);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Builder(
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.clock.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              PriceText(
                widget.clock.price,
                suffix: AppLocalizations.of(context).qtaa2,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),

              // quantity row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.total,
                            style: TextStyle(
                                fontSize: 11, color: AppColors.textHint)),
                        PriceText(
                          _total,
                          style: TextStyle(
                            fontSize: _discountedTotal != null ? 13 : 18,
                            fontWeight: FontWeight.bold,
                            color: _discountedTotal != null
                                ? AppColors.textSecondary
                                : AppColors.primary,
                            decoration: _discountedTotal != null
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        if (_discountedTotal != null) ...[
                          const SizedBox(height: 2),
                          PriceText(
                            _discountedTotal!,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Text(l.quantity,
                      style: TextStyle(
                          fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(width: 12),
                  _QuantityPicker(
                    value: _quantity,
                    onDecrement: _quantity > 1
                        ? () => setState(() => _quantity--)
                        : null,
                    onIncrement: _quantity < _maxQuantity
                        ? () => setState(() => _quantity++)
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // note field
              TextField(
                controller: _noteController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context).no77,
                  hintStyle: const TextStyle(
                      color: AppColors.textHint, fontSize: 13),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              PromotionGrantPicker(
                selectedGrantId: _selectedGrantId,
                onSelected: (id) => setState(() => _selectedGrantId = id),
                onGrantResolved: (grant) => setState(() => _selectedGrant = grant),
                // ElectronicClock carries no currency of its own — only
                // currency-unscoped grants (offer.currency == null) apply.
                isEligible: (grant) =>
                    grant.discountCurrency == null &&
                    (grant.discountMinimumOrderPrice == null ||
                        _total >= grant.discountMinimumOrderPrice!),
              ),
              const SizedBox(height: 8),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    final draft = ClockOrderDraft(
                      clockId: widget.clock.id,
                      quantity: _quantity,
                      note: _noteController.text.trim(),
                      promotionGrantId: _selectedGrantId,
                    );
                    Navigator.of(context).pop();
                    widget.onContinue(draft);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(l.orderConfirmationTitle,
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QuantityPicker extends StatelessWidget {
  final int value;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  const _QuantityPicker({
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _QtyButton(icon: Icons.remove, onPressed: onDecrement),
        const SizedBox(width: 4),
        SizedBox(
          width: 36,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 4),
        _QtyButton(icon: Icons.add, onPressed: onIncrement),
      ],
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const _QtyButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 34,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Icon(icon, size: 18, color: AppColors.textPrimary),
      ),
    );
  }
}
