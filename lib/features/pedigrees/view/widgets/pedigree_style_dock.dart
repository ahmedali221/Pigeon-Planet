import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_error_handler.dart';
import '../../model/pedigree_card_style_fields.dart';
import '../../model/pedigree_style_parameter.dart';
import '../../model/pedigree_tree_model.dart';
import '../../viewmodel/pedigree_certificate_cubit.dart';
import 'pedigree_card_style_sheet.dart';
import 'pedigree_rich_text_editor.dart';
import 'pedigree_style_color_picker.dart';

/// Always-visible styling strip of the certificate review screen.
///
/// It targets one tree card (the last one tapped, the bird itself at first):
/// a row of one-tap, print-friendly text colours and three big labelled buttons — Colors,
/// Font, Words — that open the card style sheet straight on that tab. The
/// small palette icon on each card stays as a shortcut, but nobody has to find
/// it to style a card.
class PedigreeStyleDock extends StatelessWidget {
  final PedigreeCertificateCubit cubit;

  /// Tree position of the targeted card (`''` = the bird itself).
  final String position;
  final String ring;
  final String name;
  final String description;
  final ValueChanged<PedigreeStyleTab> onOpen;

  const PedigreeStyleDock({
    super.key,
    required this.cubit,
    required this.position,
    required this.ring,
    required this.name,
    required this.description,
    required this.onOpen,
  });

  bool get _hasRing => ring.trim().isNotEmpty;

  List<PedigreeCardStylePart> _parts(PedigreeCertificateState state) =>
      resolveCardStyleParts(
        position: position,
        catalog: state.styleCatalog,
        ringLabel: 'ring',
        nameLabel: 'name',
        descriptionLabel: 'description',
      );

  /// The text colour state of the card: `(anySet, shared)` — [shared] is the
  /// colour every part has when they all agree, null when they differ.
  (bool, Color?) _textColors(PedigreeCertificateState state) {
    var anySet = false;
    var mixed = false;
    Color? shared;
    for (final part in _parts(state)) {
      final key = part.field.keyFor(PedigreeStyleRole.textColor);
      if (key == null) continue;
      final color = colorFromHex(state.styleValues[key]);
      if (color == null) {
        mixed = mixed || anySet;
        continue;
      }
      if (anySet && shared?.toARGB32() != color.toARGB32()) mixed = true;
      if (!anySet) shared = color;
      anySet = true;
    }
    // A part still on the default beside a coloured one counts as mixed.
    final hasDefaultPart = _parts(state).any((part) {
      final key = part.field.keyFor(PedigreeStyleRole.textColor);
      return key != null && colorFromHex(state.styleValues[key]) == null;
    });
    return (anySet, mixed || (anySet && hasDefaultPart) ? null : shared);
  }

  Future<void> _applyTextColor(BuildContext context, String hex) async {
    final state = cubit.state;
    for (final part in _parts(state)) {
      final key = part.field.keyFor(PedigreeStyleRole.textColor);
      if (key != null) cubit.updateStyleValue(key, hex);
    }
    final error = await cubit.saveStyleValues(position);
    if (error != null && context.mounted) {
      AppErrorHandler.showMessage(error, context: context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PedigreeCertificateCubit, PedigreeCertificateState>(
      bloc: cubit,
      buildWhen: (prev, next) =>
          prev.styleValues != next.styleValues ||
          prev.styleCatalog != next.styleCatalog ||
          prev.styleCatalogLoading != next.styleCatalogLoading,
      builder: (context, state) {
        final loading = state.styleCatalogLoading;
        final canStyle = _hasRing && !loading;
        final textKeys = [
          for (final part in _parts(state))
            part.field.keyFor(PedigreeStyleRole.textColor),
        ].whereType<String>();
        final canQuickColor = canStyle && textKeys.isNotEmpty;
        final hasWords = pedigreeCardHasWords(
          state,
          position,
          ring: ring,
          name: name,
          description: description,
        );
        final (anySet, shared) = _textColors(state);
        final title = _hasRing
            ? ring.trim()
            : PedigreeNode.positionLabel(position);

        return Container(
          key: const Key('style_dock'),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.palette_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    localizedText(ar: 'تنسيق البطاقة', en: 'Style card'),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        title,
                        key: const Key('style_dock_target'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                _hasRing
                    ? localizedText(
                        ar: 'اضغط على أي بطاقة في الشجرة لتنسيقها',
                        en: 'Tap any card in the tree to style it',
                      )
                    : localizedText(
                        ar: 'هذه البطاقة بلا رقم حلقة — أضف الحلقة أولاً',
                        en: 'This card has no ring number — add it first',
                      ),
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _Dot(
                      key: const Key('style_dock_swatch_default'),
                      tooltip: localizedText(
                        ar: 'اللون الافتراضي',
                        en: 'Default colour',
                      ),
                      color: null,
                      selected: canQuickColor && !anySet,
                      onTap: canQuickColor
                          ? () => _applyTextColor(context, '')
                          : null,
                    ),
                    for (final color in kPedigreeRichTextColors)
                      _Dot(
                        key: Key(
                          'style_dock_swatch_${colorToHex(color).substring(1)}',
                        ),
                        tooltip: colorToHex(color),
                        color: color,
                        selected:
                            shared?.toARGB32() == color.toARGB32() &&
                            canQuickColor,
                        onTap: canQuickColor
                            ? () => _applyTextColor(context, colorToHex(color))
                            : null,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _DockButton(
                    key: const Key('style_dock_colors'),
                    icon: Icons.palette_rounded,
                    label: localizedText(ar: 'الألوان', en: 'Colors'),
                    onTap: canStyle
                        ? () => onOpen(PedigreeStyleTab.colors)
                        : null,
                  ),
                  const SizedBox(width: 8),
                  _DockButton(
                    key: const Key('style_dock_font'),
                    icon: Icons.text_fields_rounded,
                    label: localizedText(ar: 'الخط', en: 'Font'),
                    onTap: canStyle
                        ? () => onOpen(PedigreeStyleTab.font)
                        : null,
                  ),
                  const SizedBox(width: 8),
                  _DockButton(
                    key: const Key('style_dock_words'),
                    icon: Icons.format_color_text_rounded,
                    label: localizedText(ar: 'الكلمات', en: 'Words'),
                    onTap: canStyle && hasWords
                        ? () => onOpen(PedigreeStyleTab.words)
                        : null,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DockButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _DockButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: FilledButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

/// One quick-colour circle; [color] null = "default" (clears the override).
class _Dot extends StatelessWidget {
  final String tooltip;
  final Color? color;
  final bool selected;
  final VoidCallback? onTap;

  const _Dot({
    super.key,
    required this.tooltip,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Tooltip(
        message: tooltip,
        child: Semantics(
          button: true,
          selected: selected,
          label: tooltip,
          child: InkResponse(
            onTap: onTap,
            radius: 22,
            child: Opacity(
              opacity: disabled ? 0.4 : 1,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? AppColors.primary : Colors.transparent,
                    width: 2.4,
                  ),
                ),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: color ?? Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: color == null
                      ? const Icon(
                          Icons.format_color_reset_rounded,
                          size: 16,
                          color: AppColors.textHint,
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
