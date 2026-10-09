import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../../core/locale/locale_service.dart';

/// One country / pigeon-federation ring code, loaded from
/// `assets/data/pedigree_ring_countries.json`. `ringFields` drives the dynamic
/// ring input (default `[year, serial]`; Germany `[verband, year, serial]`).
class PigeonRingCountry {
  final String code;
  final String nameAr;
  final String nameEn;
  final String flagEmoji;
  final String flag; // SVG url
  final String flagPng; // 80px PNG url
  final List<String> ringFields;

  const PigeonRingCountry({
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.flagEmoji,
    required this.flag,
    required this.flagPng,
    required this.ringFields,
  });

  /// Locale-aware display name — Arabic name in Arabic mode, English
  /// otherwise (falls back to the Arabic name if no English name is set).
  String get displayName =>
      LocaleService.isArabic ? nameAr : (nameEn.isNotEmpty ? nameEn : nameAr);

  factory PigeonRingCountry.fromJson(Map<String, dynamic> json) {
    return PigeonRingCountry(
      code: json['code'] as String,
      nameAr: json['name_ar'] as String? ?? '',
      nameEn: json['name_en'] as String? ?? '',
      flagEmoji: json['flag_emoji'] as String? ?? '',
      flag: json['flag'] as String? ?? '',
      flagPng: json['flag_png'] as String? ?? '',
      ringFields: (json['ring_fields'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
    );
  }
}

/// Loads and caches the country list once from the bundled asset.
class PigeonRingCountries {
  const PigeonRingCountries._();

  static const List<String> _defaultFields = ['year', 'serial'];
  static const String _assetPath = 'assets/data/pedigree_ring_countries.json';

  static List<PigeonRingCountry> _cache = const [];

  static Future<List<PigeonRingCountry>> load() async {
    if (_cache.isNotEmpty) return _cache;
    final raw = await rootBundle.loadString(_assetPath);
    final list = jsonDecode(raw) as List<dynamic>;
    _cache = list
        .map((e) => PigeonRingCountry.fromJson(e as Map<String, dynamic>))
        .toList();
    return _cache;
  }

  static List<PigeonRingCountry> get all => _cache;

  static PigeonRingCountry? byCode(String code) {
    final upper = code.trim().toUpperCase();
    for (final c in _cache) {
      if (c.code == upper) return c;
    }
    return null;
  }

  /// Ring input segments for a code (falls back to `[year, serial]`).
  static List<String> ringFieldsFor(String code) =>
      byCode(code)?.ringFields ?? _defaultFields;
}
