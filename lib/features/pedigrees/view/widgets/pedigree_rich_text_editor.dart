import 'package:flutter/material.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

import '../../../../core/constants/app_colors.dart';
import '../../model/pedigree_rich_text.dart';
import 'pedigree_style_color_picker.dart';

/// Colours offered for words — strong, print-friendly ones.
const List<Color> kPedigreeRichTextColors = [
  Color(0xFFD32F2F),
  Color(0xFF1565C0),
  Color(0xFF2E7D32),
  Color(0xFF7B1FA2),
  Color(0xFFC67C2B),
  Color(0xFF111827),
];

/// Lets the user colour (and embolden) single words or whole lines of a card's
/// description: tap words — or a line's number — to select them, then tap a
/// colour. Every change is reported at once through [onChanged] as the
/// provider's rich-text JSON, or `''` when no word is styled any more.
class PedigreeRichTextEditor extends StatefulWidget {
  /// The card's description, exactly as it prints.
  final String plainText;

  /// Previously saved rich-text JSON; ignored when it no longer spells
  /// [plainText].
  final String? initialJson;
  final ValueChanged<String> onChanged;

  const PedigreeRichTextEditor({
    super.key,
    required this.plainText,
    required this.onChanged,
    this.initialJson,
  });

  @override
  State<PedigreeRichTextEditor> createState() => _PedigreeRichTextEditorState();
}

class _PedigreeRichTextEditorState extends State<PedigreeRichTextEditor> {
  late PedigreeRichText _doc;
  final Set<PedigreeRichWordRef> _selected = {};

  @override
  void initState() {
    super.initState();
    _doc =
        PedigreeRichText.tryParse(widget.initialJson, widget.plainText) ??
        PedigreeRichText.fromPlain(widget.plainText);
  }

  void _commit(PedigreeRichText next) {
    setState(() {
      _doc = next;
      _selected.clear();
    });
    widget.onChanged(next.hasStyle ? next.toJson() : '');
  }

  void _toggleWord(PedigreeRichWordRef ref) => setState(() {
    if (!_selected.remove(ref)) _selected.add(ref);
  });

  void _toggleLine(int line) => setState(() {
    final refs = {for (var w = 0; w < _doc.lines[line].length; w++) (line, w)};
    if (_selected.containsAll(refs)) {
      _selected.removeAll(refs);
    } else {
      _selected.addAll(refs);
    }
  });

  void _applyColor(String hex) {
    if (_selected.isEmpty) return;
    _commit(_doc.withStyle(_selected, color: hex));
  }

  void _clearColorOfSelection() {
    if (_selected.isEmpty) return;
    _commit(_doc.withStyle(_selected, clearColor: true, bold: false));
  }

  void _toggleBold() {
    if (_selected.isEmpty) return;
    final allBold = _selected.every((r) => _doc.lines[r.$1][r.$2].bold);
    _commit(_doc.withStyle(_selected, bold: !allBold));
  }

  @override
  Widget build(BuildContext context) {
    if (_doc.isEmpty) {
      return Center(
        child: Text(
          localizedText(
            ar: 'أضف وصفًا للطائر أولًا لتتمكن من تلوين كلماته.',
            en: 'Add a description to the bird first to colour its words.',
          ),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    final hasSelection = _selected.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          hasSelection
              ? localizedText(
                  ar: 'اختر لونًا للكلمات المحددة (${_selected.length})',
                  en: 'Pick a colour for the ${_selected.length} selected word(s)',
                )
              : localizedText(
                  ar: 'اضغط الكلمات (أو رقم السطر) لتحديدها ثم اختر اللون',
                  en: 'Tap words (or a line number) to select, then pick a colour',
                ),
          style: const TextStyle(
            fontSize: 11.5,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var l = 0; l < _doc.lines.length; l++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _LineButton(
                            key: Key('rich_line_$l'),
                            number: l + 1,
                            onTap: () => _toggleLine(l),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              children: [
                                for (var w = 0; w < _doc.lines[l].length; w++)
                                  _WordChip(
                                    key: Key('rich_word_${l}_$w'),
                                    word: _doc.lines[l][w],
                                    selected: _selected.contains((l, w)),
                                    onTap: () => _toggleWord((l, w)),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final color in kPedigreeRichTextColors)
                _RichSwatch(
                  key: Key('rich_swatch_${colorToHex(color).substring(1)}'),
                  color: color,
                  enabled: hasSelection,
                  onTap: () => _applyColor(colorToHex(color)),
                ),
              _RichSwatch(
                key: const Key('rich_swatch_custom'),
                color: null,
                enabled: hasSelection,
                onTap: () async {
                  final result = await pickPedigreeStyleColor(
                    context,
                    current: null,
                  );
                  if (result != null && result.isNotEmpty) _applyColor(result);
                },
              ),
              const SizedBox(width: 4),
              _ActionChip(
                key: const Key('rich_bold'),
                label: 'B',
                bold: true,
                enabled: hasSelection,
                onTap: _toggleBold,
              ),
              _ActionChip(
                key: const Key('rich_default'),
                label: localizedText(ar: 'افتراضي', en: 'Default'),
                enabled: hasSelection,
                onTap: _clearColorOfSelection,
              ),
              _ActionChip(
                key: const Key('rich_reset'),
                label: localizedText(ar: 'مسح الكل', en: 'Clear all'),
                enabled: _doc.hasStyle,
                onTap: () => _commit(_doc.cleared()),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LineButton extends StatelessWidget {
  final int number;
  final VoidCallback onTap;

  const _LineButton({super.key, required this.number, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.pageBackground,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          '$number',
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _WordChip extends StatelessWidget {
  final PedigreeRichWord word;
  final bool selected;
  final VoidCallback onTap;

  const _WordChip({
    super.key,
    required this.word,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 1.4,
          ),
        ),
        child: Text(
          word.text,
          style: TextStyle(
            fontSize: 14,
            fontWeight: word.bold ? FontWeight.w800 : FontWeight.w400,
            color: colorFromHex(word.color) ?? AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _RichSwatch extends StatelessWidget {
  final Color? color;
  final bool enabled;
  final VoidCallback onTap;

  const _RichSwatch({
    super.key,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Opacity(
        opacity: enabled ? 1 : 0.35,
        child: InkResponse(
          onTap: enabled ? onTap : null,
          radius: 22,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color ?? Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border, width: 1.2),
            ),
            child: color == null
                ? const Icon(
                    Icons.colorize_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final String label;
  final bool bold;
  final bool enabled;
  final VoidCallback onTap;

  const _ActionChip({
    super.key,
    required this.label,
    required this.enabled,
    required this.onTap,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 6),
      child: Center(
        child: OutlinedButton(
          onPressed: enabled ? onTap : null,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(36, 32),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            foregroundColor: AppColors.textPrimary,
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
