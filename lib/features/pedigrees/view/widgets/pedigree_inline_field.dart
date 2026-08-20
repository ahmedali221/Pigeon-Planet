import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// A single-line inline editor for a tree card field (ring number, name):
/// bulk, auto-growing, no line cap, so a long value wraps instead of
/// scrolling off sideways or getting cut, and the card (via the canvas' own
/// per-column height calc) grows to match. `next` stays the keyboard action
/// (not `newline`) so Enter still submits/advances rather than inserting a
/// manual line break — wrapping is automatic. Shared by the AI-scan review
/// editor and the certificate-review tree cards.
class PedigreeInlineTextField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final double fontSize;
  final FontWeight? fontWeight;
  final Color color;
  final String? fontFamily;
  final String hintText;
  final VoidCallback onDone;

  const PedigreeInlineTextField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.fontSize,
    required this.color,
    required this.hintText,
    required this.onDone,
    this.fontWeight,
    this.fontFamily,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: true,
      maxLines: null,
      minLines: 1,
      textAlign: TextAlign.start,
      textInputAction: TextInputAction.next,
      onSubmitted: (_) => onDone(),
      onTapOutside: (_) => onDone(),
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        fontFamily: fontFamily,
        height: 1.1,
      ),
      decoration: InputDecoration(
        isDense: true,
        isCollapsed: true,
        contentPadding: EdgeInsets.zero,
        border: InputBorder.none,
        hintText: hintText,
        hintStyle: TextStyle(fontSize: fontSize, color: AppColors.textHint),
      ),
    );
  }
}

/// A multiline inline editor for a tree card's description: one
/// auto-growing bulk field (not line-by-line), so the card grows with it
/// live as the user types (the canvas re-measures this node's content on
/// every keystroke). Enter inserts a newline instead of submitting; tapping
/// outside the field (still inside the card/tree, never over another modal)
/// is what commits and closes it.
class PedigreeInlineDescriptionField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final TextStyle style;
  final String hintText;
  final VoidCallback onDone;

  const PedigreeInlineDescriptionField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.style,
    required this.hintText,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: true,
      maxLines: null,
      minLines: 1,
      textAlign: TextAlign.start,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      onTapOutside: (_) => onDone(),
      style: style,
      decoration: InputDecoration(
        isDense: true,
        isCollapsed: true,
        contentPadding: EdgeInsets.zero,
        border: InputBorder.none,
        hintText: hintText,
        hintStyle: TextStyle(
          fontSize: style.fontSize,
          color: AppColors.textHint,
        ),
      ),
    );
  }
}
