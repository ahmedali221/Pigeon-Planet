import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

class HomeWelcomeTape extends StatefulWidget {
  final String displayName;
  final bool isSeller;

  /// Manager-defined messages. When non-empty they replace the built-in ones
  /// (the personal greeting stays first).
  final List<String> customMessages;

  const HomeWelcomeTape({
    super.key,
    required this.displayName,
    required this.isSeller,
    this.customMessages = const [],
  });

  @override
  State<HomeWelcomeTape> createState() => _HomeWelcomeTapeState();
}

class _HomeWelcomeTapeState extends State<HomeWelcomeTape>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final _copyKey = GlobalKey();
  double _copyWidth = 0;
  static const _numCopies = 4;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
    WidgetsBinding.instance.addPostFrameCallback(_measureCopy);
  }

  @override
  void didUpdateWidget(HomeWelcomeTape oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.displayName != widget.displayName ||
        oldWidget.isSeller != widget.isSeller ||
        !listEquals(oldWidget.customMessages, widget.customMessages)) {
      WidgetsBinding.instance.addPostFrameCallback(_measureCopy);
    }
  }

  void _measureCopy(_) {
    final box = _copyKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.size.width > 0) {
      setState(() => _copyWidth = box.size.width);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final name = widget.displayName.trim();
    final greeting = name.isEmpty
        ? l.welcomeBackGeneric
        : l.welcomeWithName(name);
    final tapeItems = [
      greeting,
      if (widget.customMessages.isNotEmpty)
        ...widget.customMessages
      else ...[
        l.homeTickerWelcomeToApp,
        widget.isSeller ? l.homeTickerSellerTools : l.homeTickerCustomerMarket,
        l.homeTickerTrustedCommunity,
      ],
    ];
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    // RTL: row moves right (+1), new content enters from left.
    // LTR: row moves left (-1), new content enters from right.
    final sign = isRtl ? 1.0 : -1.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 44,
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
                          // For seamless loop: animate exactly one copy's width per cycle.
                          // RTL starts shifted left by (N-1) copies so content fills
                          // the viewport as the row moves right.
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
                          _TapeText(key: _copyKey, items: tapeItems),
                          for (var i = 1; i < _numCopies; i++)
                            _TapeText(items: tapeItems),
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

class _TapeText extends StatelessWidget {
  final List<String> items;

  const _TapeText({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final item in items) ...[
          const SizedBox(width: 28),
          Text(
            item,
            maxLines: 1,
            overflow: TextOverflow.visible,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 28),
          const Icon(Icons.circle, size: 5, color: AppColors.orange),
        ],
      ],
    );
  }
}
