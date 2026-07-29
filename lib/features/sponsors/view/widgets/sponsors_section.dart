import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/di/injection.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../model/sponsor_model.dart';
import '../../viewmodel/sponsors_bloc.dart';

class SponsorsSection extends StatelessWidget {
  final int? sellerId;

  const SponsorsSection({super.key, this.sellerId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<SponsorsBloc>()..add(SponsorsListLoaded(sellerId: sellerId)),
      child: const _SponsorsSectionContent(),
    );
  }
}

class _SponsorsSectionContent extends StatelessWidget {
  const _SponsorsSectionContent();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SponsorsBloc, SponsorsState>(
      buildWhen: (p, c) => p.status != c.status || p.sponsors != c.sponsors,
      builder: (context, state) {
        if (state.status == SponsorsStatus.loading ||
            state.status == SponsorsStatus.initial) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: context.sp(16)),
            child: Center(
              child: SizedBox(
                width: context.sp(24),
                height: context.sp(24),
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            ),
          );
        }

        if (state.status == SponsorsStatus.error || state.sponsors.isEmpty) {
          return const SizedBox.shrink();
        }

        final l = AppLocalizations.of(context);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.sp(16),
                context.sp(4),
                context.sp(16),
                context.sp(10),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.handshake_outlined,
                    size: context.sp(18),
                    color: AppColors.primary,
                  ),
                  SizedBox(width: context.sp(8)),
                  Text(
                    l.sponsored,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: context.sp(16)),
              child: _SponsorsTape(sponsors: state.sponsors),
            ),
          ],
        );
      },
    );
  }
}

/// Continuously auto-scrolling marquee bar, styled to match
/// [HomeWelcomeTape] (same rounded pill, border, tinted background and
/// seamless-loop animation) but carrying sponsor logos instead of text.
class _SponsorsTape extends StatefulWidget {
  final List<SponsorModel> sponsors;

  const _SponsorsTape({required this.sponsors});

  @override
  State<_SponsorsTape> createState() => _SponsorsTapeState();
}

class _SponsorsTapeState extends State<_SponsorsTape>
    with SingleTickerProviderStateMixin {
  // Constant scroll speed so the tape moves at the same visual pace on
  // every auction page regardless of how many sponsors it has to render.
  static const _pixelsPerSecond = 60.0;
  static const _numCopies = 4;

  late final AnimationController _controller;
  final _copyKey = GlobalKey();
  double _copyWidth = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    )..repeat();
    WidgetsBinding.instance.addPostFrameCallback(_measureCopy);
  }

  @override
  void didUpdateWidget(_SponsorsTape oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sponsors != widget.sponsors) {
      WidgetsBinding.instance.addPostFrameCallback(_measureCopy);
    }
  }

  void _measureCopy(_) {
    final box = _copyKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || box.size.width <= 0 || box.size.width == _copyWidth) {
      return;
    }
    final copyWidth = box.size.width;
    final duration = Duration(
      milliseconds: (copyWidth / _pixelsPerSecond * 1000).round(),
    );
    setState(() => _copyWidth = copyWidth);
    _controller
      ..duration = duration
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    // RTL: row moves right (+1), new content enters from left.
    // LTR: row moves left (-1), new content enters from right.
    final sign = isRtl ? 1.0 : -1.0;

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(context.sp(21)),
        child: Container(
          height: context.sp(117),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.28),
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight.withValues(alpha: 0.55),
                  ),
                ),
              ),
              Positioned.fill(
                child: ClipRect(
                  child: OverflowBox(
                    maxWidth: double.infinity,
                    alignment: Alignment.centerLeft,
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        double offset = 0;
                        if (_copyWidth > 0) {
                          // For seamless loop: animate exactly one copy's
                          // width per cycle. RTL starts shifted left by
                          // (N-1) copies so content fills the viewport as
                          // the row moves right.
                          final startX = isRtl
                              ? -(_numCopies - 1) * _copyWidth
                              : 0.0;
                          offset =
                              startX + sign * _controller.value * _copyWidth;
                        }
                        return Transform.translate(
                          offset: Offset(offset, 0),
                          child: child,
                        );
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _SponsorsTapeRow(
                            key: _copyKey,
                            sponsors: widget.sponsors,
                          ),
                          for (var i = 1; i < _numCopies; i++)
                            _SponsorsTapeRow(sponsors: widget.sponsors),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SponsorsTapeRow extends StatelessWidget {
  final List<SponsorModel> sponsors;

  const _SponsorsTapeRow({super.key, required this.sponsors});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final sponsor in sponsors) ...[
          SizedBox(width: context.sp(20)),
          _SponsorTapeItem(sponsor: sponsor),
          SizedBox(width: context.sp(20)),
          Icon(Icons.circle, size: context.sp(5), color: AppColors.orange),
        ],
      ],
    );
  }
}

class _SponsorTapeItem extends StatelessWidget {
  final SponsorModel sponsor;

  const _SponsorTapeItem({required this.sponsor});

  @override
  Widget build(BuildContext context) {
    final thumbPx = (context.sp(36) * MediaQuery.devicePixelRatioOf(context))
        .round();
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(context.sp(8)),
          child: SizedBox(
            width: context.sp(36),
            height: context.sp(36),
            child: sponsor.image.isNotEmpty
                ? Image.network(
                    sponsor.image,
                    fit: BoxFit.cover,
                    cacheWidth: thumbPx,
                    cacheHeight: thumbPx,
                    errorBuilder: (_, _, _) =>
                        _SponsorFallback(name: sponsor.name),
                  )
                : _SponsorFallback(name: sponsor.name),
          ),
        ),
        SizedBox(height: context.sp(4)),
        Text(
          sponsor.name,
          maxLines: 1,
          overflow: TextOverflow.visible,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _SponsorFallback extends StatelessWidget {
  final String name;

  const _SponsorFallback({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primaryLight,
      alignment: Alignment.center,
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
