import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary
  static const Color primary = Color(0xFF3DB54A);
  static const Color primaryDark = Color(0xFF2B8A3E);
  static const Color primaryLight = Color(0xFFEBF9EE);

  // Orange (Service Provider accent)
  static const Color orange = Color(0xFFF57C20);
  static const Color orangeLight = Color(0xFFFEF4EC);

  // Text
  static const Color textPrimary = Color(0xFF1C1C1C);
  static const Color textSecondary = Color(0xFF7A7A7A);
  static const Color textHint = Color(0xFFB0B0B0);
  static const Color textLink = Color(0xFF3DB54A);

  // Backgrounds
  static const Color white = Color(0xFFFFFFFF);
  static const Color scaffoldBg = Color(0xFFFFFFFF);
  static const Color inputBg = Color(0xFFF5F5F5);

  // Border
  static const Color border = Color(0xFFE5E5E5);
  static const Color divider = Color(0xFFEEEEEE);

  // Status
  static const Color error = Color(0xFFE53935);
  static const Color success = Color(0xFF43A047);
  static const Color pending = Color(0xFFEF6C00);
  static const Color pendingLight = Color(0xFFFFF3E0);

  // Extra
  static const Color purple = Color(0xFF7C3AED);
  static const Color purpleLight = Color(0xFFF3EEFE);
  static const Color blue = Color(0xFF1565C0);
  static const Color blueLight = Color(0xFFE3F2FD);
  static const Color red = Color(0xFFD32F2F);
  static const Color redLight = Color(0xFFFFEBEE);
  static const Color pageBackground = Color(0xFFF5F5F7);

  // Advertise-with-us landing page accents — matches the client's Figma
  // reference design, not the app's general palette.
  static const Color advertiseGreen = Color(0xFF7AB77D);
  static const Color advertiseNavy = Color(0xFF222B33);

  // Pedigree template accents — used only by the printable certificate
  // templates (pedigree_certificate_*.dart), not general app UI.
  static const Color gold = Color(0xFFC9A227);
  static const Color goldLight = Color(0xFFFBF3DD);
  static const Color maroon = Color(0xFF7B1E23);
  static const Color maroonLight = Color(0xFFF1E7E8);
  static const Color lightBlue = Color(0xFFD9ECF7);
  static const Color lightYellow = Color(0xFFF9E9A8);

  // Pedigree tree — one color per generation, reused by the live tree,
  // the node cards, and the printable certificate/PDF so they always match.
  static Color pedigreeGenerationColor(int generation) => switch (generation) {
    0 => primary,
    1 => blue,
    2 => purple,
    3 => orange,
    _ => textSecondary,
  };

  // Preset choices offered when the user customizes a generation's title
  // color in the pedigree PDF preview — the standard Windows "Basic colors"
  // 48-color palette (ChooseColor dialog), matching the legacy desktop tool
  // this feature replaces.
  static const List<Color> pedigreeTitleColorPresets = [
    Color(0xFFFF8080),
    Color(0xFFFFFF80),
    Color(0xFF80FF80),
    Color(0xFF00FF80),
    Color(0xFF80FFFF),
    Color(0xFF0080FF),
    Color(0xFFFF80C0),
    Color(0xFFFF80FF),
    Color(0xFFFF0000),
    Color(0xFFFFFF00),
    Color(0xFF80FF00),
    Color(0xFF00FF40),
    Color(0xFF00FFFF),
    Color(0xFF0080C0),
    Color(0xFF8080C0),
    Color(0xFFFF00FF),
    Color(0xFF804040),
    Color(0xFFFF8040),
    Color(0xFF00FF00),
    Color(0xFF008080),
    Color(0xFF0040FF),
    Color(0xFF8080FF),
    Color(0xFF800040),
    Color(0xFFFF0080),
    Color(0xFF800000),
    Color(0xFFFF8000),
    Color(0xFF008000),
    Color(0xFF008040),
    Color(0xFF0000FF),
    Color(0xFF0000A0),
    Color(0xFF800080),
    Color(0xFF8000FF),
    Color(0xFF400000),
    Color(0xFF804000),
    Color(0xFF004000),
    Color(0xFF004040),
    Color(0xFF000080),
    Color(0xFF000040),
    Color(0xFF400040),
    Color(0xFF400080),
    Color(0xFF000000),
    Color(0xFF808040),
    Color(0xFF808000),
    Color(0xFF808080),
    Color(0xFF408080),
    Color(0xFFC0C0C0),
    Color(0xFF404080),
    Color(0xFFFFFFFF),
  ];
}
