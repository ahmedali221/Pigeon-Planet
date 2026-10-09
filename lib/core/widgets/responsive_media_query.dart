import 'package:flutter/material.dart';

/// Applies the app's text scale while forwarding live window metrics to routes.
class ResponsiveMediaQuery extends StatelessWidget {
  const ResponsiveMediaQuery({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final data = MediaQuery.of(context);
    final screenScale = (data.size.width / 390.0).clamp(0.82, 1.18);
    const baseReduction = 0.90;
    final combined = (data.textScaler.scale(1.0) * screenScale * baseReduction)
        .clamp(0.70, 1.25);

    return MediaQuery(
      data: data.copyWith(textScaler: TextScaler.linear(combined)),
      child: child,
    );
  }
}
