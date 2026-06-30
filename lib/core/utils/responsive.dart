import 'package:flutter/material.dart';

/// Design baseline width (iPhone 14 Pro / common Android design reference).
const double _kDesignWidth = 390.0;

/// Responsive font/size utilities.
///
/// The global [MediaQuery] builder in [main.dart] already applies screen-width
/// scaling to every Text widget automatically.  Use [sp] / [context.sp] only
/// when you need to scale non-text dimensions (icon sizes, explicit
/// SizedBox heights, etc.) relative to the same baseline.
class Responsive {
  Responsive._();

  /// Returns a scale factor relative to the 390-dp design width, clamped to
  /// a safe range so fonts never get absurdly large on tablets or tiny on
  /// small phones.
  static double scaleFactor(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return (width / _kDesignWidth).clamp(0.85, 1.25);
  }

  /// Scale [size] relative to the 390-dp design baseline.
  static double sp(BuildContext context, double size) =>
      size * scaleFactor(context);
}

extension ResponsiveContext on BuildContext {
  /// Responsive size — scales relative to 390-dp design width.
  ///
  /// Mainly useful for non-text dimensions.  Text widgets are scaled
  /// automatically via the global [MediaQuery] builder.
  double sp(double size) => Responsive.sp(this, size);
}
