import 'package:flutter/material.dart';
import '../../../core/locale/locale_service.dart';

/// Static reference lists mirroring the backend `PedigreeBird` choice enums
/// (`PPW/apps/pedigrees/models.py`). Kept client-side because the backend does
/// not expose a choices endpoint. `ar` labels drive the RTL UI.
class PedigreeOption {
  final String value;
  final String en;
  final String ar;
  const PedigreeOption(this.value, this.en, this.ar);

  String get label => LocaleService.isArabic ? ar : en;
}

/// A pigeon colour option with a representative swatch colour. When a real
/// swatch photo exists at `assets/colors/<value>.jpg` the picker uses it;
/// otherwise it draws this [colour] chip (a few values have no photo yet).
class PigeonColourOption {
  final String value;
  final String en;
  final String ar;
  final Color colour;
  const PigeonColourOption(this.value, this.en, this.ar, this.colour);

  String get asset => 'assets/colors/$value.jpg';
  String get label => LocaleService.isArabic ? ar : en;
}

class PedigreeRef {
  const PedigreeRef._();

  static const List<PedigreeOption> sexes = [
    PedigreeOption('male', 'Male', 'ذكر'),
    PedigreeOption('female', 'Female', 'أنثى'),
    PedigreeOption('unknown', 'Unknown', 'غير محدد'),
  ];

  // Bird status — the only 8 values the product spec allows. 'ancestor' is
  // first on purpose: it's the default status for a manually-added bird,
  // and the one AI-scanned/manually-linked parent birds are promoted into
  // automatically once they're set as someone's father/mother.
  static const List<PedigreeOption> statuses = [
    PedigreeOption('stock', 'In Stock', 'استوك'),
    PedigreeOption('flying', 'Flying', 'طيران'),
    PedigreeOption('sold', 'Sold', 'مباع'),
    PedigreeOption('lost', 'Lost', 'مفقود'),
    PedigreeOption('dead', 'Dead', 'مات'),
    PedigreeOption('ancestor', 'Bird Ancestor', 'اهالي الطيور'),
    PedigreeOption('active_olr', 'Active OLR', 'نشط في OLR'),
    PedigreeOption('lost_olr', 'Lost OLR', 'مفقود في OLR'),
  ];

  // Physical band colour.
  static const List<PedigreeOption> ringColours = [
    PedigreeOption('red', 'Red', 'أحمر'),
    PedigreeOption('orange', 'Orange', 'برتقالي'),
    PedigreeOption('yellow', 'Yellow', 'أصفر'),
    PedigreeOption('green', 'Green', 'أخضر'),
    PedigreeOption('blue', 'Blue', 'أزرق'),
    PedigreeOption('purple', 'Purple', 'بنفسجي'),
    PedigreeOption('pink', 'Pink', 'وردي'),
    PedigreeOption('black', 'Black', 'أسود'),
    PedigreeOption('white', 'White', 'أبيض'),
    PedigreeOption('brown', 'Brown', 'بني'),
    PedigreeOption('gray', 'Gray', 'رمادي'),
    PedigreeOption('azure', 'Azure', 'سماوي'),
    PedigreeOption('sky_blue', 'Sky blue', 'أزرق سماوي'),
    PedigreeOption('navy_blue', 'Navy blue', 'كحلي'),
  ];

  static const Map<String, int> _ringColourHex = {
    'red': 0xFFE53935,
    'orange': 0xFFFB8C00,
    'yellow': 0xFFFDD835,
    'green': 0xFF43A047,
    'blue': 0xFF1E88E5,
    'purple': 0xFF8E24AA,
    'pink': 0xFFEC407A,
    'black': 0xFF212121,
    'white': 0xFFF5F5F5,
    'brown': 0xFF6D4C41,
    'gray': 0xFF9E9E9E,
    'azure': 0xFF00ACC1,
    'sky_blue': 0xFF4FC3F7,
    'navy_blue': 0xFF283593,
  };

  static Color ringColourValue(String value) =>
      Color(_ringColourHex[value] ?? 0xFF9E9E9E);

  // Pigeon plumage colour (maps to `PedigreeBird.colour`) — the 30 real
  // COLOPIG colours, each with a mapped photo in assets/colors/. The backend
  // choice enum also has 'unknown'/'other' (no photo, dropped from this
  // picker); a bird's colour just stays unset unless one of these is picked.
  static const List<PigeonColourOption> pigeonColours = [
    PigeonColourOption('white', 'White', 'أبيض', Color(0xFFF5F5F5)),
    PigeonColourOption('grizzle', 'Grizzle', 'جريزل', Color(0xFFB0B0B0)),
    PigeonColourOption(
      'griz_grizzle',
      'GRIZ Grizzle',
      'جريزل GRIZ',
      Color(0xFFC8CCD0),
    ),
    PigeonColourOption(
      'white_grizzle',
      'White Grizzle',
      'جريزل أبيض',
      Color(0xFFDADADA),
    ),
    PigeonColourOption(
      'blue_bar_splash',
      'Blue Bar Splash',
      'أزرق خط مرقط',
      Color(0xFF7E8CA8),
    ),
    PigeonColourOption(
      'blue_bar_pied',
      'Blue Bar Pied',
      'أزرق خط أبلق',
      Color(0xFF6B7DA3),
    ),
    PigeonColourOption('blue_bar', 'Blue Bar', 'أزرق خط', Color(0xFF5B6B8C)),
    PigeonColourOption(
      'blue_bar_white_flight',
      'Blue Bar White Flight',
      'أزرق خط بجناح أبيض',
      Color(0xFF6B7DA3),
    ),
    PigeonColourOption(
      'pencil_blue_bar_pied',
      'Pencil Blue Bar Pied',
      'أزرق خط رفيع أبلق',
      Color(0xFF7A88A0),
    ),
    PigeonColourOption(
      'blue_check_pied',
      'Blue Check Pied',
      'أزرق مفرش أبلق',
      Color(0xFF556080),
    ),
    PigeonColourOption(
      'faded_blue_check_white_flight',
      'Faded Blue Check White Flight',
      'أزرق مفرش باهت بجناح أبيض',
      Color(0xFF8A93A8),
    ),
    PigeonColourOption(
      'blue_check_white_flight',
      'Blue Check White Flight',
      'أزرق مفرش بجناح أبيض',
      Color(0xFF4E5A78),
    ),
    PigeonColourOption(
      'blue_check',
      'Blue Check',
      'أزرق مفرش',
      Color(0xFF454F6B),
    ),
    PigeonColourOption(
      'dark_check',
      'Dark Check',
      'مفرش غامق',
      Color(0xFF37404F),
    ),
    PigeonColourOption(
      'slate_blue_bar',
      'Slate Blue Bar',
      'أزرق رصاصي خط',
      Color(0xFF5C6470),
    ),
    PigeonColourOption(
      'black_check',
      'Black Check',
      'أسود مفرش',
      Color(0xFF2A2E38),
    ),
    PigeonColourOption('black', 'Black', 'أسود', Color(0xFF1C1C1C)),
    PigeonColourOption(
      'black_check_pied',
      'Black Check Pied',
      'أسود مفرش أبلق',
      Color(0xFF2A2E38),
    ),
    PigeonColourOption(
      'dark_check_pied',
      'Dark Check Pied',
      'مفرش غامق أبلق',
      Color(0xFF37404F),
    ),
    PigeonColourOption(
      'tiger_grizzle',
      'Tiger Grizzle',
      'جريزل نمري',
      Color(0xFF8B6D4E),
    ),
    PigeonColourOption(
      'red_grizzle',
      'Red Grizzle',
      'جريزل أحمر',
      Color(0xFFB07A5E),
    ),
    PigeonColourOption(
      'recessive_red',
      'Recessive Red',
      'أحمر متنحي',
      Color(0xFFB5533B),
    ),
    PigeonColourOption(
      'dark_red_check',
      'Dark Red Check',
      'أحمر مفرش غامق',
      Color(0xFF8A4A34),
    ),
    PigeonColourOption(
      'faded_ash_red_check',
      'Faded Ash Red Check',
      'أحمر رمادي مفرش باهت',
      Color(0xFFC79A82),
    ),
    PigeonColourOption(
      'red_check_pied',
      'Red Check Pied',
      'أحمر مفرش أبلق',
      Color(0xFFB5644A),
    ),
    PigeonColourOption(
      'red_check',
      'Red Check',
      'أحمر مفرش',
      Color(0xFFA9583F),
    ),
    PigeonColourOption(
      'ash_red_bar_slate',
      'Ash Red Bar Slate',
      'أحمر خط رصاصي',
      Color(0xFFB98E78),
    ),
    PigeonColourOption('red_bar', 'Red Bar', 'أحمر خط', Color(0xFFC06A4A)),
    PigeonColourOption(
      'red_bar_pied',
      'Red Bar Pied',
      'أحمر خط أبلق',
      Color(0xFFC77A5A),
    ),
    PigeonColourOption(
      'ash_red_bar_silver',
      'Ash Red Bar-Silver',
      'أحمر خط فضي',
      Color(0xFFC9B3A3),
    ),
  ];

  static String label(
    List<PedigreeOption> list,
    String value, {
    String fallback = '—',
  }) {
    for (final o in list) {
      if (o.value == value) return o.label;
    }
    return fallback;
  }

  static PigeonColourOption? pigeonColour(String value) {
    for (final o in pigeonColours) {
      if (o.value == value) return o;
    }
    return null;
  }
}
