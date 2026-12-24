import 'package:flutter/material.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

import '../../../../core/constants/app_colors.dart';
import '../../model/pedigree_style_parameter.dart';
import '../../model/pedigree_text_style.dart';

/// Text styling for one tree card: pick a part (ring number / name /
/// description), then font, size, bold, alignment and offsets for it. Every
/// change is applied at once through [onChanged]; an empty value clears the
/// key, which means "use the template's own default".
class PedigreeTextStylePanel extends StatefulWidget {
  final String ringBase;
  final PedigreeStyleCatalog catalog;
  final Map<String, String> values;
  final void Function(String key, String value) onChanged;

  const PedigreeTextStylePanel({
    super.key,
    required this.ringBase,
    required this.catalog,
    required this.values,
    required this.onChanged,
  });

  @override
  State<PedigreeTextStylePanel> createState() => _PedigreeTextStylePanelState();
}

class _PedigreeTextStylePanelState extends State<PedigreeTextStylePanel> {
  PedigreeTextPart _part = PedigreeTextPart.name;

  String _label(PedigreeTextPart part) {
    switch (part) {
      case PedigreeTextPart.ring:
        return localizedText(ar: 'رقم الحلقة', en: 'Ring number');
      case PedigreeTextPart.name:
        return localizedText(ar: 'الاسم', en: 'Name');
      case PedigreeTextPart.info:
        return localizedText(ar: 'الوصف', en: 'Description');
    }
  }

  String _key(PedigreeTextProperty property) =>
      PedigreeTextStyleKeys.key(widget.ringBase, _part, property);

  bool _has(PedigreeTextProperty property) =>
      widget.catalog.names.isEmpty ||
      widget.catalog.hasParameter(_key(property));

  String? _value(PedigreeTextProperty property) =>
      widget.values[_key(property)];

  void _set(PedigreeTextProperty property, String value) =>
      widget.onChanged(_key(property), value);

  void _resetPart() {
    for (final key in PedigreeTextStyleKeys.partKeys(widget.ringBase, _part)) {
      if (widget.values.containsKey(key)) widget.onChanged(key, '');
    }
  }

  @override
  Widget build(BuildContext context) {
    final parts = [
      for (final part in PedigreeTextPart.values)
        if (widget.catalog.names.isEmpty ||
            widget.catalog.hasParameter(
              PedigreeTextStyleKeys.key(
                widget.ringBase,
                part,
                PedigreeTextProperty.fontSize,
              ),
            ))
          part,
    ];
    if (parts.isEmpty) {
      return Center(
        child: Text(
          localizedText(
            ar: 'لا توجد خيارات نص لهذا الصندوق في هذا القالب.',
            en: 'No text options for this box in this template.',
          ),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    final part = parts.contains(_part) ? _part : parts.first;
    if (part != _part) _part = part;
    final changed = PedigreeTextStyleKeys.partKeys(
      widget.ringBase,
      _part,
    ).any(widget.values.containsKey);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final p in parts)
                ChoiceChip(
                  label: Text(_label(p)),
                  selected: p == _part,
                  onSelected: (_) => setState(() => _part = p),
                  selectedColor: AppColors.primary.withValues(alpha: 0.14),
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: p == _part ? FontWeight.w700 : FontWeight.w500,
                    color: p == _part
                        ? AppColors.primary
                        : AppColors.textPrimary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (_has(PedigreeTextProperty.fontFamily)) _fontFamilyRow(),
          if (_has(PedigreeTextProperty.fontSize))
            _sliderRow(
              label: localizedText(ar: 'حجم الخط', en: 'Font size'),
              property: PedigreeTextProperty.fontSize,
              fallback: 12,
            ),
          if (_has(PedigreeTextProperty.bold)) _boldRow(),
          if (_has(PedigreeTextProperty.hAlign))
            _alignRow(
              label: localizedText(ar: 'المحاذاة', en: 'Align'),
              property: PedigreeTextProperty.hAlign,
              options: kPedigreeHAligns,
              icons: const [
                Icons.format_align_left_rounded,
                Icons.format_align_center_rounded,
                Icons.format_align_right_rounded,
              ],
            ),
          if (_has(PedigreeTextProperty.vAlign))
            _alignRow(
              label: localizedText(ar: 'الموضع الرأسي', en: 'Vertical'),
              property: PedigreeTextProperty.vAlign,
              options: kPedigreeVAligns,
              icons: const [
                Icons.vertical_align_top_rounded,
                Icons.vertical_align_center_rounded,
                Icons.vertical_align_bottom_rounded,
              ],
            ),
          if (_has(PedigreeTextProperty.offsetX))
            _sliderRow(
              label: localizedText(ar: 'إزاحة أفقية', en: 'Move sideways'),
              property: PedigreeTextProperty.offsetX,
              fallback: 0,
            ),
          if (_has(PedigreeTextProperty.offsetY))
            _sliderRow(
              label: localizedText(ar: 'إزاحة رأسية', en: 'Move up/down'),
              property: PedigreeTextProperty.offsetY,
              fallback: 0,
            ),
          if (_has(PedigreeTextProperty.lineGap))
            _sliderRow(
              label: localizedText(ar: 'تباعد الأسطر', en: 'Line spacing'),
              property: PedigreeTextProperty.lineGap,
              fallback: 0,
            ),
          if (_has(PedigreeTextProperty.wordGap))
            _sliderRow(
              label: localizedText(ar: 'تباعد الكلمات', en: 'Word spacing'),
              property: PedigreeTextProperty.wordGap,
              fallback: 0,
            ),
          if (_has(PedigreeTextProperty.paragraphGap))
            _sliderRow(
              label: localizedText(
                ar: 'تباعد الفقرات',
                en: 'Paragraph spacing',
              ),
              property: PedigreeTextProperty.paragraphGap,
              fallback: 0,
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: changed ? _resetPart : null,
              icon: const Icon(Icons.restart_alt_rounded, size: 18),
              label: Text(
                localizedText(ar: 'استعادة الافتراضي', en: 'Reset to default'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rowLabel(String text) => SizedBox(
    width: 96,
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    ),
  );

  Widget _fontFamilyRow() {
    final current = _value(PedigreeTextProperty.fontFamily);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: _rowLabel(localizedText(ar: 'نوع الخط', en: 'Font')),
          ),
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _choice(
                  label: localizedText(ar: 'افتراضي', en: 'Default'),
                  selected: current == null,
                  onTap: () => _set(PedigreeTextProperty.fontFamily, ''),
                ),
                for (final family in kPedigreeFontFamilies)
                  _choice(
                    label: family,
                    selected: current == family,
                    onTap: () => _set(PedigreeTextProperty.fontFamily, family),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _choice({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.12)
              : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Text(
          label,
          textDirection: TextDirection.ltr,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  // Three states, not a switch: the template already renders some parts bold
  // (ring number, name) and others regular, and the provider never reports
  // which. A plain on/off switch would show "off" for a part that is in fact
  // bold, so "default" (no override) is its own choice.
  Widget _boldRow() {
    final current = _value(PedigreeTextProperty.bold);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: _rowLabel(localizedText(ar: 'خط عريض', en: 'Bold')),
          ),
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _choice(
                  label: localizedText(ar: 'افتراضي', en: 'Default'),
                  selected: current == null,
                  onTap: () => _set(PedigreeTextProperty.bold, ''),
                ),
                _choice(
                  label: localizedText(ar: 'عريض', en: 'Bold'),
                  selected: current == 'true',
                  onTap: () => _set(PedigreeTextProperty.bold, 'true'),
                ),
                _choice(
                  label: localizedText(ar: 'عادي', en: 'Regular'),
                  selected: current == 'false',
                  onTap: () => _set(PedigreeTextProperty.bold, 'false'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _alignRow({
    required String label,
    required PedigreeTextProperty property,
    required List<String> options,
    required List<IconData> icons,
  }) {
    final current = _value(property);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          _rowLabel(label),
          // Left/Center/Right (and Top/Center/Bottom) are screen sides, so
          // the icons keep this order even in a right-to-left layout.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                for (var i = 0; i < options.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      onTap: () => _set(
                        property,
                        current == options[i] ? '' : options[i],
                      ),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: current == options[i]
                              ? AppColors.primary.withValues(alpha: 0.12)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: current == options[i]
                                ? AppColors.primary
                                : AppColors.border,
                            width: current == options[i] ? 1.6 : 1,
                          ),
                        ),
                        child: Icon(
                          icons[i],
                          size: 20,
                          color: current == options[i]
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Left-to-right mark keeps the minus sign in front of the digits when the
  // slider bubble is drawn inside a right-to-left layout.
  static String _ltrNumber(double value) => '‎${value.round()}';

  Widget _sliderRow({
    required String label,
    required PedigreeTextProperty property,
    required double fallback,
  }) {
    final (min, max) = kPedigreeTextRanges[property]!;
    final raw = _value(property);
    final parsed = raw == null ? null : double.tryParse(raw);
    final shown = (parsed ?? fallback).clamp(min, max).toDouble();
    // Moving sideways must follow the screen: right = positive, even in RTL.
    final screenDirection = property == PedigreeTextProperty.offsetX;
    final slider = Slider(
      value: shown,
      min: min,
      max: max,
      divisions: (max - min).round(),
      activeColor: parsed == null ? AppColors.textHint : AppColors.primary,
      label: _ltrNumber(shown),
      onChanged: (v) => _set(property, v.round().toString()),
    );
    return Row(
      children: [
        _rowLabel(label),
        Expanded(
          child: screenDirection
              ? Directionality(textDirection: TextDirection.ltr, child: slider)
              : slider,
        ),
        SizedBox(
          width: 34,
          child: Text(
            parsed == null ? '—' : _ltrNumber(shown),
            // A trailing minus ("50-") is what a right-to-left layout does to
            // "-50" without this.
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
