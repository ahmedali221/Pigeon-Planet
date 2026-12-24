import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_error_handler.dart';
import '../../model/pedigree_card_style_fields.dart';
import '../../model/pedigree_style_parameter.dart';
import '../../model/pedigree_text_style.dart';
import '../../viewmodel/pedigree_certificate_cubit.dart';
import 'pedigree_rich_text_editor.dart';
import 'pedigree_style_color_picker.dart';
import 'pedigree_text_style_panel.dart';
import 'pedigree_tree_canvas.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

const _kRoles = [
  PedigreeStyleRole.textColor,
  PedigreeStyleRole.backColor,
  PedigreeStyleRole.boxBackColor,
  PedigreeStyleRole.borderColor,
];

/// Opens a compact color sheet for exactly one tree card's stylable parts
/// (ring/name/description), reached from that card's palette icon during
/// certificate review. The sheet only covers the lower part of the screen:
/// the tree pans (no zoom change) so [cardContext]'s card (when given) stays visible
/// above it, and every color tap is applied to the real card immediately
/// through [cubit]. "Save" keeps the colors and stores them on the bird
/// (backend `report_style`); "Cancel" — or dismissing the sheet — puts this
/// card's colors back to what they were when it opened.
Future<void> showPedigreeCardStyleSheet(
  BuildContext context, {
  BuildContext? cardContext,
  required PedigreeCertificateCubit cubit,
  required String position,
  required String cardTitle,
  String ring = '',
  String name = '',
  String description = '',
  PedigreeStyleTab initialTab = PedigreeStyleTab.colors,
}) async {
  final screenHeight = MediaQuery.sizeOf(context).height;
  final sheetHeight = (screenHeight * 0.52).clamp(360.0, 500.0);
  // The sheet docks to the bottom of the navigator that hosts it, which can
  // sit above a shell's bottom nav bar — measure that, not the screen.
  final navigatorBox = Navigator.of(context).context.findRenderObject();
  final hostBottom = navigatorBox is RenderBox && navigatorBox.hasSize
      ? navigatorBox.localToGlobal(Offset(0, navigatorBox.size.height)).dy
      : screenHeight;
  final previousTransform = cardContext == null
      ? null
      : PedigreeTreeCanvas.revealCard(
          cardContext,
          visibleBottom: hostBottom - sheetHeight,
        );
  final snapshot = Map<String, String>.of(cubit.state.styleValues);

  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    // Light barrier — the tree (and the card being styled) must stay
    // clearly readable behind the sheet; that's the whole point of it.
    barrierColor: Colors.black.withValues(alpha: 0.08),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => BlocProvider.value(
      value: cubit,
      child: _PedigreeCardStyleSheet(
        position: position,
        cardTitle: cardTitle,
        ring: ring,
        name: name,
        description: description,
        initialTab: initialTab,
        height: sheetHeight,
      ),
    ),
  );

  if (saved != true) {
    // Only this card's keys — other cards' colors are never touched.
    for (final key in _cardStyleKeys(cubit.state, position)) {
      cubit.updateStyleValue(key, snapshot[key] ?? '');
    }
    final ringBase = styleBaseKeysForPosition(position).ringBase;
    if (ringBase != null) {
      for (final key in PedigreeTextStyleKeys.cardKeys(ringBase)) {
        cubit.updateStyleValue(key, snapshot[key] ?? '');
      }
    }
    for (final part in PedigreeTextPart.values) {
      final richKey = richTextKeyForPart(position, part);
      if (richKey != null) {
        cubit.updateStyleValue(richKey, snapshot[richKey] ?? '');
      }
    }
  } else {
    // Saved on the bird, so every later review/preview of it opens with
    // these colors. A failed save keeps them for this session only.
    final error = await cubit.saveStyleValues(position);
    if (error != null && context.mounted) {
      AppErrorHandler.showMessage(error, context: context);
    }
  }
  if (previousTransform != null && cardContext != null && cardContext.mounted) {
    PedigreeTreeCanvas.restoreTransform(cardContext, previousTransform);
  }
}

/// One text part of the card whose words can be coloured one by one.
class _RichPart {
  final PedigreeTextPart part;
  final String key;
  final String plain;
  final String label;

  const _RichPart(this.part, this.key, this.plain, this.label);
}

/// The ring / name / description of this card that have words to colour and a
/// `<field>_RichText` parameter on the loaded template.
List<_RichPart> _richParts(
  PedigreeCertificateState state,
  String position, {
  required String ring,
  required String name,
  required String description,
}) {
  final texts = {
    PedigreeTextPart.ring: (
      ring,
      localizedText(ar: 'رقم الحلقة', en: 'Ring number'),
    ),
    PedigreeTextPart.name: (name, localizedText(ar: 'الاسم', en: 'Name')),
    PedigreeTextPart.info: (
      description,
      localizedText(ar: 'الوصف', en: 'Description'),
    ),
  };
  return [
    for (final part in PedigreeTextPart.values)
      if (richTextKeyForPart(position, part) case final key?)
        if (state.styleCatalog.hasParameter(key) &&
            texts[part]!.$1.trim().isNotEmpty)
          _RichPart(part, key, texts[part]!.$1, texts[part]!.$2),
  ];
}

/// Whether the Words tab has anything to colour for the card at [position]:
/// its ring, name or description has text and the loaded template has the
/// matching `<field>_RichText` parameter.
bool pedigreeCardHasWords(
  PedigreeCertificateState state,
  String position, {
  required String ring,
  required String name,
  required String description,
}) => _richParts(
  state,
  position,
  ring: ring,
  name: name,
  description: description,
).isNotEmpty;

/// The three pages of the card style sheet.
enum PedigreeStyleTab { colors, font, words }

List<PedigreeCardStylePart> _cardParts(
  PedigreeCertificateState state,
  String position,
) => resolveCardStyleParts(
  position: position,
  catalog: state.styleCatalog,
  ringLabel: localizedText(ar: 'رقم الحلقة', en: 'Ring number'),
  nameLabel: localizedText(ar: 'الاسم', en: 'Name'),
  descriptionLabel: localizedText(ar: 'الوصف', en: 'Description'),
);

Iterable<String> _cardStyleKeys(
  PedigreeCertificateState state,
  String position,
) sync* {
  for (final part in _cardParts(state, position)) {
    for (final role in _kRoles) {
      final key = part.field.keyFor(role);
      if (key != null) yield key;
    }
  }
}

String _roleLabel(PedigreeStyleRole role) {
  switch (role) {
    case PedigreeStyleRole.textColor:
      return localizedText(ar: 'لون النص', en: 'Text');
    case PedigreeStyleRole.backColor:
      return localizedText(ar: 'الخلفية', en: 'Background');
    case PedigreeStyleRole.boxBackColor:
      return localizedText(ar: 'خلفية الصندوق', en: 'Box background');
    case PedigreeStyleRole.borderColor:
      return localizedText(ar: 'الحدود', en: 'Border');
    case PedigreeStyleRole.boxShape:
      return localizedText(ar: 'شكل الصندوق', en: 'Box shape');
  }
}

class _PedigreeCardStyleSheet extends StatefulWidget {
  final String position;
  final String cardTitle;
  final String ring;
  final String name;
  final String description;
  final PedigreeStyleTab initialTab;
  final double height;

  const _PedigreeCardStyleSheet({
    required this.position,
    required this.cardTitle,
    required this.ring,
    required this.name,
    required this.description,
    required this.initialTab,
    required this.height,
  });

  @override
  State<_PedigreeCardStyleSheet> createState() =>
      _PedigreeCardStyleSheetState();
}

class _PedigreeCardStyleSheetState extends State<_PedigreeCardStyleSheet> {
  // The style parameter key currently being edited by the swatch row.
  String? _activeKey;

  late PedigreeStyleTab _tab = widget.initialTab;

  // Which text part the Words tab is colouring.
  PedigreeTextPart _wordsPart = PedigreeTextPart.info;

  List<_RichPart> _parts(PedigreeCertificateState state) => _richParts(
    state,
    widget.position,
    ring: widget.ring,
    name: widget.name,
    description: widget.description,
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: widget.height,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              _SheetHeader(cardTitle: widget.cardTitle),
              const SizedBox(height: 8),
              BlocBuilder<PedigreeCertificateCubit, PedigreeCertificateState>(
                buildWhen: (prev, next) =>
                    prev.styleCatalog != next.styleCatalog,
                builder: (context, state) {
                  final showWords = _parts(state).isNotEmpty;
                  return _TabToggle(
                    tab: showWords || _tab != PedigreeStyleTab.words
                        ? _tab
                        : PedigreeStyleTab.colors,
                    showWords: showWords,
                    onChanged: (v) => setState(() => _tab = v),
                  );
                },
              ),
              const SizedBox(height: 8),
              Expanded(
                child: BlocBuilder<PedigreeCertificateCubit, PedigreeCertificateState>(
                  buildWhen: (prev, next) =>
                      prev.styleValues != next.styleValues ||
                      prev.styleCatalog != next.styleCatalog ||
                      prev.styleCatalogLoading != next.styleCatalogLoading,
                  builder: (context, state) {
                    if (state.styleCatalogLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (_tab == PedigreeStyleTab.words) {
                      final parts = _parts(state);
                      if (parts.isNotEmpty) {
                        final current = parts.firstWhere(
                          (p) => p.part == _wordsPart,
                          orElse: () => parts.first,
                        );
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (parts.length > 1)
                              _WordsPartPicker(
                                parts: parts,
                                selected: current.part,
                                onChanged: (part) =>
                                    setState(() => _wordsPart = part),
                              ),
                            Expanded(
                              child: PedigreeRichTextEditor(
                                key: ValueKey(current.key),
                                plainText: current.plain,
                                initialJson: state.styleValues[current.key],
                                onChanged: (json) => context
                                    .read<PedigreeCertificateCubit>()
                                    .updateStyleValue(current.key, json),
                              ),
                            ),
                          ],
                        );
                      }
                    }
                    if (_tab == PedigreeStyleTab.font) {
                      final ringBase = styleBaseKeysForPosition(
                        widget.position,
                      ).ringBase;
                      if (ringBase == null) {
                        return const SizedBox.shrink();
                      }
                      return PedigreeTextStylePanel(
                        ringBase: ringBase,
                        catalog: state.styleCatalog,
                        values: state.styleValues,
                        onChanged: (key, value) => context
                            .read<PedigreeCertificateCubit>()
                            .updateStyleValue(key, value),
                      );
                    }
                    final parts = _cardParts(state, widget.position);
                    if (parts.isEmpty) {
                      return Center(
                        child: Text(
                          localizedText(
                            ar: 'لا توجد خيارات ألوان متاحة لهذا الطائر في هذا القالب.',
                            en: 'No customizable colors for this bird in this template.',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      );
                    }
                    final keys = [
                      for (final part in parts)
                        for (final role in _kRoles)
                          if (part.field.keyFor(role) != null)
                            part.field.keyFor(role)!,
                    ];
                    final activeKey = keys.contains(_activeKey)
                        ? _activeKey!
                        : keys.first;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final part in parts)
                                  _PartPropertyRow(
                                    part: part,
                                    values: state.styleValues,
                                    activeKey: activeKey,
                                    onSelect: (key) =>
                                        setState(() => _activeKey = key),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 16),
                        _SwatchRow(
                          value: state.styleValues[activeKey],
                          onChanged: (hex) => context
                              .read<PedigreeCertificateCubit>()
                              .updateStyleValue(activeKey, hex),
                        ),
                        _OpacityRow(
                          value: state.styleValues[activeKey],
                          onChanged: (hex) => context
                              .read<PedigreeCertificateCubit>()
                              .updateStyleValue(activeKey, hex),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(localizedText(ar: 'إلغاء', en: 'Cancel')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        localizedText(ar: 'حفظ التغييرات', en: 'Save changes'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  final String cardTitle;

  const _SheetHeader({required this.cardTitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.palette_rounded,
            size: 18,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                localizedText(
                  ar: 'تخصيص الألوان والخط',
                  en: 'Customize colors & font',
                ),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                localizedText(
                  ar: 'التغييرات تظهر مباشرة على الصندوق',
                  en: 'Changes show on the box instantly',
                ),
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        // Ring numbers are Latin pedigree data — keep them LTR.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.pageBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: Text(
            cardTitle,
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

/// One stylable part (ring/name/description) as a label plus a chip per
/// color property it supports; each chip shows that property's current
/// color, and the selected chip is the one the swatch row edits.
class _PartPropertyRow extends StatelessWidget {
  final PedigreeCardStylePart part;
  final Map<String, String> values;
  final String activeKey;
  final ValueChanged<String> onSelect;

  const _PartPropertyRow({
    required this.part,
    required this.values,
    required this.activeKey,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 78,
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                part.label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final role in _kRoles)
                  if (part.field.keyFor(role) != null)
                    _PropertyChip(
                      label: _roleLabel(role),
                      color: colorFromHex(values[part.field.keyFor(role)]),
                      selected: activeKey == part.field.keyFor(role),
                      onTap: () => onSelect(part.field.keyFor(role)!),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PropertyChip extends StatelessWidget {
  final String label;
  final Color? color;
  final bool selected;
  final VoidCallback onTap;

  const _PropertyChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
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
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ColorDot(color: color, size: 16),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Inline color choices for the selected property — "default" (clears the
/// override), every preset, and a custom-color button that opens the
/// existing full picker. A tap applies instantly; no confirm step.
class _SwatchRow extends StatelessWidget {
  final String? value;
  final ValueChanged<String> onChanged;

  const _SwatchRow({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final current = colorFromHex(value);
    final isCustom =
        current != null &&
        !AppColors.pedigreeTitleColorPresets.any(
          (c) => c.toARGB32() == current.toARGB32(),
        );
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _SwatchButton(
            tooltip: localizedText(ar: 'اللون الافتراضي', en: 'Default'),
            selected: current == null,
            onTap: () => onChanged(''),
            child: const _ColorDot(color: null, size: 34),
          ),
          for (final color in AppColors.pedigreeTitleColorPresets)
            _SwatchButton(
              tooltip: colorToHex(color),
              selected: current?.toARGB32() == color.toARGB32(),
              onTap: () => onChanged(colorToHex(color)),
              child: _ColorDot(color: color, size: 34),
            ),
          _SwatchButton(
            tooltip: localizedText(ar: 'لون مخصص', en: 'Custom color'),
            selected: isCustom,
            onTap: () async {
              final result = await pickPedigreeStyleColor(
                context,
                current: value,
              );
              if (result != null) onChanged(result);
            },
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: isCustom ? current : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(
                Icons.colorize_rounded,
                size: 17,
                color: isCustom
                    ? _contrastOn(current)
                    : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Color _contrastOn(Color color) =>
    ThemeData.estimateBrightnessForColor(color) == Brightness.dark
    ? Colors.white
    : Colors.black;

class _SwatchButton extends StatelessWidget {
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  const _SwatchButton({
    required this.tooltip,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 6),
      child: Tooltip(
        message: tooltip,
        child: Semantics(
          button: true,
          selected: selected,
          label: tooltip,
          child: InkResponse(
            onTap: onTap,
            radius: 24,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.primary : Colors.transparent,
                  width: 2.4,
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// A filled color circle, or a "no color / default" circle when [color]
/// is null.
class _ColorDot extends StatelessWidget {
  final Color? color;
  final double size;

  const _ColorDot({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    final c = color;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c ?? Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border, width: c == null ? 1 : 1.2),
      ),
      child: c == null
          ? Icon(
              Icons.format_color_reset_rounded,
              size: size * 0.55,
              color: AppColors.textHint,
            )
          : null,
    );
  }
}

/// Picks which text part (ring / name / description) the Words tab colours.
class _WordsPartPicker extends StatelessWidget {
  final List<_RichPart> parts;
  final PedigreeTextPart selected;
  final ValueChanged<PedigreeTextPart> onChanged;

  const _WordsPartPicker({
    required this.parts,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final part in parts)
            ChoiceChip(
              key: Key('rich_part_${part.part.name}'),
              label: Text(part.label),
              selected: part.part == selected,
              onSelected: (_) => onChanged(part.part),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }
}

/// Switches the sheet between the color options and the text options.
class _TabToggle extends StatelessWidget {
  final PedigreeStyleTab tab;
  final bool showWords;
  final ValueChanged<PedigreeStyleTab> onChanged;

  const _TabToggle({
    required this.tab,
    required this.showWords,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    Widget segment(PedigreeStyleTab value, IconData icon, String label) {
      final selected = tab == value;
      return Expanded(
        child: GestureDetector(
          key: Key('style_tab_${value.name}'),
          onTap: () => onChanged(value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: selected ? Colors.white : AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.pageBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          segment(
            PedigreeStyleTab.colors,
            Icons.palette_rounded,
            localizedText(ar: 'الألوان', en: 'Colors'),
          ),
          segment(
            PedigreeStyleTab.font,
            Icons.text_fields_rounded,
            localizedText(ar: 'الخط', en: 'Font'),
          ),
          if (showWords)
            segment(
              PedigreeStyleTab.words,
              Icons.format_color_text_rounded,
              localizedText(ar: 'الكلمات', en: 'Words'),
            ),
        ],
      ),
    );
  }
}

/// Transparency of the selected color: 100% = solid, lower = see-through.
/// Stored as `#AARRGGBB`, which the report provider understands.
class _OpacityRow extends StatelessWidget {
  final String? value;
  final ValueChanged<String> onChanged;

  const _OpacityRow({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final color = colorFromHex(value);
    final percent = color == null ? 100.0 : (color.a * 100).roundToDouble();
    return Row(
      children: [
        Text(
          localizedText(ar: 'الشفافية', en: 'Opacity'),
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Expanded(
          child: Slider(
            value: percent,
            min: 0,
            max: 100,
            divisions: 20,
            label: '${percent.round()}%',
            onChanged: color == null
                ? null
                : (v) => onChanged(
                    colorToHexArgb(color.withValues(alpha: v / 100)),
                  ),
          ),
        ),
        SizedBox(
          width: 38,
          child: Text(
            color == null ? '—' : '${percent.round()}%',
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
