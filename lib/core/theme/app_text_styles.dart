import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../utils/responsive.dart';

/// Centralised, responsive text styles.
///
/// Every style method takes [BuildContext] and scales font sizes relative to
/// the 390-dp design baseline.  Prefer these over inline [TextStyle] literals
/// with hard-coded font sizes.
class AppTextStyles {
  AppTextStyles._();

  // ── Headlines ─────────────────────────────────────────────────────────────

  static TextStyle h1(BuildContext context, {Color? color}) =>
      GoogleFonts.cairo(
        fontSize: context.sp(22),
        fontWeight: FontWeight.bold,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle h2(BuildContext context, {Color? color}) =>
      GoogleFonts.cairo(
        fontSize: context.sp(18),
        fontWeight: FontWeight.bold,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle h3(BuildContext context, {Color? color}) =>
      GoogleFonts.cairo(
        fontSize: context.sp(16),
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textPrimary,
      );

  // ── Body ──────────────────────────────────────────────────────────────────

  static TextStyle bodyLarge(BuildContext context, {Color? color}) =>
      GoogleFonts.cairo(
        fontSize: context.sp(15),
        fontWeight: FontWeight.normal,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle bodyMedium(BuildContext context, {Color? color}) =>
      GoogleFonts.cairo(
        fontSize: context.sp(13),
        fontWeight: FontWeight.normal,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle bodySmall(BuildContext context, {Color? color}) =>
      GoogleFonts.cairo(
        fontSize: context.sp(11),
        fontWeight: FontWeight.normal,
        color: color ?? AppColors.textPrimary,
      );

  // ── Labels / Captions ─────────────────────────────────────────────────────

  static TextStyle label(BuildContext context, {Color? color}) =>
      GoogleFonts.cairo(
        fontSize: context.sp(12),
        fontWeight: FontWeight.w500,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle caption(BuildContext context, {Color? color}) =>
      GoogleFonts.cairo(
        fontSize: context.sp(10),
        fontWeight: FontWeight.normal,
        color: color ?? AppColors.textSecondary,
      );

  // ── Buttons ───────────────────────────────────────────────────────────────

  static TextStyle button(BuildContext context, {Color? color}) =>
      GoogleFonts.cairo(
        fontSize: context.sp(14),
        fontWeight: FontWeight.bold,
        color: color ?? AppColors.white,
      );

  // ── Price / Accent ────────────────────────────────────────────────────────

  static TextStyle price(BuildContext context, {Color? color}) =>
      GoogleFonts.cairo(
        fontSize: context.sp(15),
        fontWeight: FontWeight.bold,
        color: color ?? AppColors.primary,
      );

  static TextStyle priceSmall(BuildContext context, {Color? color}) =>
      GoogleFonts.cairo(
        fontSize: context.sp(12),
        fontWeight: FontWeight.bold,
        color: color ?? AppColors.primary,
      );
}
