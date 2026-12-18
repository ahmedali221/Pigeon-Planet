import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

import '../../../../core/constants/app_colors.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

Color? colorFromHex(String? hex) {
  if (hex == null) return null;
  var h = hex.trim();
  if (h.isEmpty) return null;
  if (h.startsWith('#')) h = h.substring(1);
  if (h.length == 6) h = 'FF$h';
  if (h.length != 8) return null;
  final value = int.tryParse(h, radix: 16);
  return value == null ? null : Color(value);
}

/// `#AARRGGBB` (alpha first — the provider's format) when [color] is not
/// fully opaque, else the plain `#RRGGBB`.
String colorToHexArgb(Color color) {
  final argb = color.toARGB32();
  if ((argb >> 24) == 0xFF) return colorToHex(color);
  return '#${argb.toRadixString(16).padLeft(8, '0').toUpperCase()}';
}

String colorToHex(Color color) {
  final argb = color.toARGB32();
  return '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

const _kPresetColors = AppColors.pedigreeTitleColorPresets;

/// Opens a preset-grid + hex-input dialog and resolves to:
/// - a hex string (e.g. `#1D4ED8`) if the user picked/typed a color,
/// - `''` if the user tapped "Use default" (explicitly clears any override —
///   see the "no override -> no custom value" rule for style parameters),
/// - `null` if the user dismissed without changing anything.
Future<String?> pickPedigreeStyleColor(
  BuildContext context, {
  String? current,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _PedigreeStyleColorDialog(current: current),
  );
}

class _PedigreeStyleColorDialog extends StatefulWidget {
  final String? current;

  const _PedigreeStyleColorDialog({this.current});

  @override
  State<_PedigreeStyleColorDialog> createState() =>
      _PedigreeStyleColorDialogState();
}

enum _ColorPickMode { presets, palette }

class _PedigreeStyleColorDialogState extends State<_PedigreeStyleColorDialog> {
  late final TextEditingController _hexController;
  Color? _preview;
  _ColorPickMode _mode = _ColorPickMode.presets;

  @override
  void initState() {
    super.initState();
    final initial = colorFromHex(widget.current);
    _hexController = TextEditingController(
      text: initial != null ? colorToHex(initial).substring(1) : '',
    );
    _preview = initial;
    if (initial != null &&
        !_kPresetColors.any((c) => c.toARGB32() == initial.toARGB32())) {
      _mode = _ColorPickMode.palette;
    }
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  void _onHexChanged(String value) {
    setState(() => _preview = colorFromHex(value));
  }

  void _selectPreset(Color color) {
    setState(() {
      _preview = color;
      _hexController.text = colorToHex(color).substring(1);
    });
  }

  void _onPaletteChanged(Color color) {
    setState(() {
      _preview = color;
      _hexController.text = colorToHex(color).substring(1);
    });
  }

  Widget _buildModeToggle() {
    Widget segment(_ColorPickMode value, String label) {
      final isSelected = _mode == value;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _mode = value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.border.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          segment(
            _ColorPickMode.presets,
            localizedText(ar: 'ألوان جاهزة', en: 'Presets'),
          ),
          const SizedBox(width: 3),
          segment(
            _ColorPickMode.palette,
            localizedText(ar: 'لوحة الألوان', en: 'Palette'),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetsGrid(int crossAxisCount) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemCount: _kPresetColors.length,
      itemBuilder: (context, i) {
        final color = _kPresetColors[i];
        final isSelected =
            _preview != null && _preview!.toARGB32() == color.toARGB32();
        return GestureDetector(
          onTap: () => _selectPreset(color),
          child: Container(
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppColors.textPrimary : AppColors.border,
                width: isSelected ? 3 : 1,
              ),
            ),
            child: isSelected
                ? Icon(
                    Icons.check,
                    size: 16,
                    color:
                        ThemeData.estimateBrightnessForColor(color) ==
                            Brightness.dark
                        ? Colors.white
                        : Colors.black,
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildPalette(double width) {
    return SizedBox(
      width: width,
      child: ColorPicker(
        pickerColor: _preview ?? AppColors.primary,
        onColorChanged: _onPaletteChanged,
        enableAlpha: false,
        displayThumbColor: true,
        labelTypes: const [],
        pickerAreaHeightPercent: 0.75,
        pickerAreaBorderRadius: const BorderRadius.all(Radius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final screenSize = MediaQuery.sizeOf(context);
    final dialogWidth = screenSize.width * 0.92 > 380
        ? 380.0
        : screenSize.width * 0.92;
    final crossAxisCount = (dialogWidth / 42).floor().clamp(4, 8);
    return AlertDialog(
      title: Text(localizedText(ar: 'اختر لوناً', en: 'Choose a color')),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      content: SizedBox(
        width: dialogWidth,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: screenSize.height * 0.62),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildModeToggle(),
                const SizedBox(height: 14),
                if (_mode == _ColorPickMode.presets)
                  _buildPresetsGrid(crossAxisCount)
                else
                  _buildPalette(dialogWidth),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: _preview ?? Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _hexController,
                        onChanged: _onHexChanged,
                        maxLength: 6,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp('[0-9a-fA-F]'),
                          ),
                        ],
                        decoration: const InputDecoration(
                          prefixText: '#',
                          counterText: '',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, ''),
          child: Text(localizedText(ar: 'اللون الافتراضي', en: 'Use default')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: _preview == null
              ? null
              : () => Navigator.pop(context, colorToHex(_preview!)),
          child: Text(l.save),
        ),
      ],
    );
  }
}

/// One labeled swatch button — tap opens [pickPedigreeStyleColor] and reports
/// the result through [onChanged] (a hex string, `''` to clear, or no call at
/// all if the dialog was dismissed).
class PedigreeStyleColorSwatchButton extends StatelessWidget {
  final String label;
  final String? value;
  final ValueChanged<String> onChanged;

  const PedigreeStyleColorSwatchButton({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final color = colorFromHex(value);
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () async {
        final result = await pickPedigreeStyleColor(context, current: value);
        if (result != null) onChanged(result);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: color ?? Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.border,
                  width: color == null ? 1 : 1.5,
                ),
              ),
              child: color == null
                  ? const Icon(
                      Icons.remove,
                      size: 14,
                      color: AppColors.textHint,
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textHint,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
