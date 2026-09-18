import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Branding strip prepended to a widget subtree right before it's captured
/// via [RepaintBoundary] for an image download/share (e.g. race results) —
/// callers toggle it on for the single capture frame, then hide it again, so
/// the logo appears in the exported PNG without living permanently on screen.
class ExportLogoHeader extends StatelessWidget {
  const ExportLogoHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: SizedBox(
          height: 28,
          child: SvgPicture.asset('assets/brand/logo.svg', fit: BoxFit.contain),
        ),
      ),
    );
  }
}
