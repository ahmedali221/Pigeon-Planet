import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Defers both a homepage section's data fetch AND its (possibly
/// image/video-heavy) widget construction until it first scrolls at least
/// partially into view — instead of every section fetching and rendering
/// media the instant Home mounts, regardless of whether the user ever
/// scrolls down to it.
///
/// Renders [placeholder] (a lightweight skeleton with no network
/// dependency) until then, fires [onVisible] once, then permanently swaps
/// to whatever [builder] returns — scrolling back out of view afterwards
/// does not tear it back down.
class HomeLazySection extends StatefulWidget {
  final Object visibilityKey;
  final Widget placeholder;
  final WidgetBuilder builder;
  final VoidCallback? onVisible;

  const HomeLazySection({
    super.key,
    required this.visibilityKey,
    required this.placeholder,
    required this.builder,
    this.onVisible,
  });

  @override
  State<HomeLazySection> createState() => _HomeLazySectionState();
}

class _HomeLazySectionState extends State<HomeLazySection> {
  bool _visible = false;

  void _onVisibilityChanged(VisibilityInfo info) {
    if (_visible || info.visibleFraction <= 0) return;
    setState(() => _visible = true);
    widget.onVisible?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (_visible) return widget.builder(context);
    return VisibilityDetector(
      key: ValueKey(widget.visibilityKey),
      onVisibilityChanged: _onVisibilityChanged,
      child: widget.placeholder,
    );
  }
}
