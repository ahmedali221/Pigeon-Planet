import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../core/di/injection.dart';
import '../../model/wheel_prize_model.dart';
import '../../viewmodel/lucky_wheel_bloc.dart';
import '../widgets/spin_result_sheet.dart';
import '../widgets/wheel_painter.dart';
import 'lucky_wheel_history_page.dart';

import '../../../../l10n/app_localizations.dart';

class LuckyWheelPage extends StatelessWidget {
  final bool isSeller;

  const LuckyWheelPage({super.key, required this.isSeller});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LuckyWheelBloc>()
        ..add(LuckyWheelLoadRequested(isSeller: isSeller)),
      child: _LuckyWheelView(isSeller: isSeller),
    );
  }
}

// ── Animated view ─────────────────────────────────────────────────────────────

class _LuckyWheelView extends StatefulWidget {
  final bool isSeller;

  const _LuckyWheelView({required this.isSeller});

  @override
  State<_LuckyWheelView> createState() => _LuckyWheelViewState();
}

class _LuckyWheelViewState extends State<_LuckyWheelView>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  Animation<double> _rotation = AlwaysStoppedAnimation(0.0);
  double _currentAngle = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 4500),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startSpin(int winnerIdx, int n) {
    if (n == 0) return;
    final sliceAngle = 2 * pi / n;
    final targetNormalized = ((n - winnerIdx - 0.5) * sliceAngle) % (2 * pi);
    final currentNormalized = _currentAngle % (2 * pi);

    double diff = (targetNormalized - currentNormalized + 2 * pi) % (2 * pi);
    if (diff < 0.05) diff += 2 * pi;

    final finalAngle = _currentAngle + 5 * 2 * pi + diff;

    _rotation = Tween<double>(begin: _currentAngle, end: finalAngle).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _currentAngle = finalAngle;

    _controller.reset();
    _controller.forward().whenComplete(() {
      if (!mounted) return;
      final bloc = context.read<LuckyWheelBloc>();
      final spinResult = bloc.state.spinResult;
      if (spinResult != null) {
        showModalBottomSheet(
          context: context,
          useRootNavigator: true,
          isScrollControlled: true,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          isDismissible: false,
          enableDrag: false,
          builder: (_) => SpinResultSheet(
            result: spinResult,
            onCollect: () {
              if (!mounted) return;
              bloc.add(const LuckyWheelReadyForNextSpin());
            },
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LuckyWheelBloc, LuckyWheelState>(
      listenWhen: (prev, curr) =>
          prev.winnerIndex != curr.winnerIndex &&
          curr.status == LuckyWheelStatus.spinning,
      listener: (_, state) {
        if (state.winnerIndex != null) {
          _startSpin(state.winnerIndex!, state.prizes.length);
        }
      },
      child: BlocBuilder<LuckyWheelBloc, LuckyWheelState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppColors.pageBackground,
            appBar: PPWAppBar(
              titleWidget: Text(
                AppLocalizations.of(context).luckyWheelTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              actions: [
                IconButton(
                  tooltip: AppLocalizations.of(context).sjlAjlaAlhz,
                  icon: const Icon(Icons.history_rounded, color: Colors.white),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LuckyWheelHistoryPage(),
                    ),
                  ),
                ),
              ],
            ),
            body: _buildBody(context, state),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, LuckyWheelState state) {
    if (state.status == LuckyWheelStatus.initial ||
        state.status == LuckyWheelStatus.loading) {
      return Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }
    if (state.status == LuckyWheelStatus.error) {
      return _ErrorView(
        message: state.errorMessage ?? AppLocalizations.of(context).loading4,
        onRetry: () => context
            .read<LuckyWheelBloc>()
            .add(LuckyWheelLoadRequested(isSeller: widget.isSeller)),
      );
    }

    final size = MediaQuery.sizeOf(context);
    final s = (size.height / 812).clamp(0.75, 1.0);
    final sw = size.width;

    final isSpinning = state.status == LuckyWheelStatus.spinning;
    final remainingAttempts = state.current?.remainingAttempts ?? 0;
    final hasPrizes = state.prizes.isNotEmpty;
    final canSpin =
        !state.hasSpun && !isSpinning && remainingAttempts > 0 && hasPrizes;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          if (remainingAttempts > 0) ...[
            _WheelInfoHeader(
              isSeller: widget.isSeller,
              remainingAttempts: remainingAttempts,
              hasPrizes: hasPrizes,
            ),
            SizedBox(height: 12 * s),
          ],

          _AttemptsStatusCard(
            remainingAttempts: remainingAttempts,
            hasPrizes: hasPrizes,
          ),

          SizedBox(height: 24 * s),

          _WheelWithPointer(
            prizes: state.prizes,
            rotation: _rotation,
          ),

          SizedBox(height: 28 * s),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: sw * 0.1),
            child: _SpinButton(
              hasSpun: state.hasSpun,
              isSpinning: isSpinning,
              canSpin: canSpin,
              remainingAttempts: remainingAttempts,
              hasPrizes: hasPrizes,
              onSpin: () => context
                  .read<LuckyWheelBloc>()
                  .add(LuckyWheelSpinRequested()),
            ),
          ),

          SizedBox(height: 28 * s),

          _PrizeLegend(prizes: state.prizes),

          SizedBox(height: 48 * s),
        ],
      ),
    );
  }
}

// ── Info header ───────────────────────────────────────────────────────────────

class _WheelInfoHeader extends StatelessWidget {
  final bool isSeller;
  final int remainingAttempts;
  final bool hasPrizes;

  const _WheelInfoHeader({
    required this.isSeller,
    required this.remainingAttempts,
    required this.hasPrizes,
  });

  @override
  Widget build(BuildContext context) {
    final s = (MediaQuery.sizeOf(context).height / 812).clamp(0.75, 1.0);

    return Container(
      margin: EdgeInsets.fromLTRB(16, 16 * s, 16, 0),
      padding: EdgeInsets.all(16 * s),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)
                      .wheelSpinsAvailableCount(remainingAttempts),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17 * s,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 6 * s),
                Text(
                  isSeller
                      ? AppLocalizations.of(context).auction8
                      : AppLocalizations.of(context).auction9,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12 * s,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12 * s),
          Container(
            width: 48 * s,
            height: 48 * s,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text('🎡', style: TextStyle(fontSize: 24 * s)),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Attempts status card ──────────────────────────────────────────────────────

class _AttemptsStatusCard extends StatelessWidget {
  final int remainingAttempts;
  final bool hasPrizes;

  const _AttemptsStatusCard({
    required this.remainingAttempts,
    required this.hasPrizes,
  });

  @override
  Widget build(BuildContext context) {
    final s = (MediaQuery.sizeOf(context).height / 812).clamp(0.75, 1.0);
    final l = AppLocalizations.of(context);
    final hint = !hasPrizes
        ? l.noPrizesConfiguredHint
        : remainingAttempts > 0
            ? l.canSpinNowHint
            : l.earnAttemptsHint;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(14 * s),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 46 * s,
            height: 46 * s,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                '$remainingAttempts',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 20 * s,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          SizedBox(width: 12 * s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.availableAttemptsTitle,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14 * s,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4 * s),
                Text(
                  hint,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12 * s,
                    height: 1.35,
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

// ── Wheel + pointer composite ─────────────────────────────────────────────────

class _WheelWithPointer extends StatelessWidget {
  final List<WheelPrizeModel> prizes;
  final Animation<double> rotation;

  const _WheelWithPointer({
    required this.prizes,
    required this.rotation,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final s = (size.height / 812).clamp(0.75, 1.0);
    // Wheel diameter: 72% of screen width, clamped to [220, 296]
    final wheelDia = (size.width * 0.72).clamp(220.0, 296.0);
    final glowDia = wheelDia + 20;

    if (prizes.isEmpty) {
      return Container(
        width: wheelDia,
        height: wheelDia,
        margin: EdgeInsets.only(top: 20 * s),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.casino_outlined,
              color: AppColors.textSecondary,
              size: 42 * s,
            ),
            SizedBox(height: 10 * s),
            Text(
              AppLocalizations.of(context).noPrizesWheelEmpty,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16 * s,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 4 * s),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: wheelDia * 0.14),
              child: Text(
                AppLocalizations.of(context).addPrizesToShowWheel,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12 * s,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        // Outer glow ring
        Container(
          width: glowDia,
          height: glowDia,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.22),
                blurRadius: 24,
                spreadRadius: 4,
              ),
            ],
          ),
        ),

        // Wheel (rotates)
        Padding(
          padding: EdgeInsets.only(top: 20 * s),
          child: AnimatedBuilder(
            animation: rotation,
            builder: (_, child) => Transform.rotate(
              angle: rotation.value,
              child: child,
            ),
            child: SizedBox(
              width: wheelDia,
              height: wheelDia,
              child: CustomPaint(painter: WheelPainter(prizes: prizes)),
            ),
          ),
        ),

        // Fixed pointer arrow at top
        _WheelPointer(),
      ],
    );
  }
}

// ── Pointer triangle ──────────────────────────────────────────────────────────

class _WheelPointer extends StatelessWidget {
  const _WheelPointer();

  @override
  Widget build(BuildContext context) {
    final s = (MediaQuery.sizeOf(context).height / 812).clamp(0.75, 1.0);

    return Container(
      width: 24 * s,
      height: 36 * s,
      decoration: BoxDecoration(
        color: AppColors.red,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(6 * s),
          bottom: Radius.circular(3 * s),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.red.withValues(alpha: 0.4),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(
        Icons.arrow_drop_down_rounded,
        color: Colors.white,
        size: 22 * s,
      ),
    );
  }
}

// ── Spin button ───────────────────────────────────────────────────────────────

class _SpinButton extends StatelessWidget {
  final bool hasSpun;
  final bool isSpinning;
  final bool canSpin;
  final int remainingAttempts;
  final bool hasPrizes;
  final VoidCallback onSpin;

  const _SpinButton({
    required this.hasSpun,
    required this.isSpinning,
    required this.canSpin,
    required this.remainingAttempts,
    required this.hasPrizes,
    required this.onSpin,
  });

  @override
  Widget build(BuildContext context) {
    final s = (MediaQuery.sizeOf(context).height / 812).clamp(0.75, 1.0);
    final l = AppLocalizations.of(context);
    final enabled = canSpin;
    final label = isSpinning
        ? l.spinningLabel
        : !hasPrizes
            ? l.noPrizesLabel
            : remainingAttempts <= 0
                ? l.noAttemptsLabel
                : l.spinNowLabel;

    return GestureDetector(
      onTap: enabled ? onSpin : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 56 * s,
        decoration: BoxDecoration(
          gradient: enabled
              ? const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                )
              : null,
          color: enabled ? null : AppColors.border,
          borderRadius: BorderRadius.circular(16),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: enabled ? Colors.white : AppColors.textSecondary,
              fontSize: 16 * s,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Prize legend ──────────────────────────────────────────────────────────────

class _PrizeLegend extends StatelessWidget {
  final List<WheelPrizeModel> prizes;

  const _PrizeLegend({required this.prizes});

  @override
  Widget build(BuildContext context) {
    final s = (MediaQuery.sizeOf(context).height / 812).clamp(0.75, 1.0);

    if (prizes.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(18 * s),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Icon(
                Icons.casino_outlined,
                color: AppColors.textSecondary,
                size: 34 * s,
              ),
              SizedBox(height: 10 * s),
              Text(
                AppLocalizations.of(context).noPrizesYet,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15 * s,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6 * s),
              Text(
                AppLocalizations.of(context).prizesListEmptyRefresh,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12 * s,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final totalWeight =
        prizes.where((p) => p.isEnabled).fold(0, (sum, p) => sum + p.weight);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: 12 * s),
            child: Text(
              AppLocalizations.of(context).availablePrizes,
              style: TextStyle(
                fontSize: 15 * s,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          ...prizes.map((prize) {
            final pct = totalWeight > 0 && prize.isEnabled
                ? (prize.weight / totalWeight * 100).toStringAsFixed(1)
                : '0.0';
            return Padding(
              padding: EdgeInsets.only(bottom: 10 * s),
              child: _PrizeRow(prize: prize, pct: pct),
            );
          }),
        ],
      ),
    );
  }
}

class _PrizeRow extends StatelessWidget {
  final WheelPrizeModel prize;
  final String pct;

  const _PrizeRow({required this.prize, required this.pct});

  @override
  Widget build(BuildContext context) {
    final s = (MediaQuery.sizeOf(context).height / 812).clamp(0.75, 1.0);
    final sw = MediaQuery.sizeOf(context).width;
    final active = prize.isEnabled;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14 * s, vertical: 10 * s),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: active ? prize.color.withValues(alpha: 0.2) : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          // Color dot
          Container(
            width: 10 * s,
            height: 10 * s,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? prize.color : Colors.grey.shade300,
            ),
          ),
          SizedBox(width: 10 * s),
          // Emoji
          Text(
            prize.emoji,
            style: TextStyle(
              fontSize: 18 * s,
              color: active ? null : Colors.grey,
            ),
          ),
          SizedBox(width: 10 * s),
          // Label + description
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prize.label,
                  style: TextStyle(
                    fontSize: 13 * s,
                    fontWeight: FontWeight.w600,
                    color: active ? AppColors.textPrimary : AppColors.textHint,
                  ),
                ),
                if (prize.description.isNotEmpty) ...[
                  SizedBox(height: 2 * s),
                  Text(
                    prize.description,
                    style: TextStyle(
                      fontSize: 11 * s,
                      color: active
                          ? AppColors.textSecondary
                          : AppColors.textHint,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          // Probability bar + percentage
          SizedBox(
            width: sw * 0.2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$pct%',
                  style: TextStyle(
                    fontSize: 11 * s,
                    fontWeight: FontWeight.bold,
                    color: active ? prize.color : AppColors.textHint,
                    fontFamily: 'monospace',
                  ),
                ),
                SizedBox(height: 3 * s),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: active && pct != '0.0'
                        ? double.parse(pct) / 100
                        : 0,
                    backgroundColor: Colors.grey.shade100,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      active ? prize.color : Colors.grey.shade300,
                    ),
                    minHeight: 4 * s,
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

// ── Error view ────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final s = (MediaQuery.sizeOf(context).height / 812).clamp(0.75, 1.0);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(32 * s),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded,
                size: 48 * s, color: AppColors.error),
            SizedBox(height: 16 * s),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14 * s,
              ),
            ),
            SizedBox(height: 16 * s),
            ElevatedButton(
              onPressed: onRetry,
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: Text(
                AppLocalizations.of(context).retry,
                style: TextStyle(color: Colors.white, fontSize: 14 * s),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
