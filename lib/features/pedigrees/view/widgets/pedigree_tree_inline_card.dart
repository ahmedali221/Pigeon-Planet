import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../model/pedigree_birds_repository.dart';
import '../../model/pedigree_rich_text.dart';
import '../../model/pedigree_text_style.dart';
import '../../model/pedigree_tree_model.dart';
import '../../viewmodel/pedigree_tree_cubit.dart';
import 'pedigree_inline_field.dart';
import 'pedigree_node_actions.dart';
import 'pedigree_style_color_picker.dart';
import 'pedigree_tree_canvas.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

/// Tap the ring/name/description text directly to edit it in place and
/// persist it to the backend on blur — used as the [PedigreeTreeCanvas]
/// `cardBuilder` for every editable tree, on every page that renders one
/// (my birds' tree, a bird's detail page, the post-OCR-review tree, the
/// pre-print certificate review step). An empty slot still opens the full
/// add-bird form (sex, required fields) via [openPedigreeTreeNode]; a
/// filled slot's photo/sex/status/sale/etc. stay one tap away via the small
/// expand icon, which opens the same full form in edit mode.
class PedigreeInlineEditableTreeCard extends StatefulWidget {
  final String treeKey;
  final String position;
  final PedigreeNode? node;
  final bool selected;
  final double width;
  final double height;
  final PedigreeTreeCubit cubit;

  // Certificate-review-only style overrides (all null outside that flow —
  // every other place this card renders is unaffected). When set, they
  // replace this card's default paint colors so a chosen style is visible
  // on the actual card, not just listed abstractly elsewhere. Header (the
  // ring/icons strip) and body (name + description) are styled fully
  // independently, matching how the style sheet already lets the ring field
  // and the name/description fields carry separate colors. [onEditStyle],
  // when provided, adds a pulsing palette button that opens that styling UI
  // (it receives this card's context so the UI can keep the card in view).
  final Color? styleHeaderBackgroundColor;
  final Color? styleHeaderBorderColor;
  final Color? styleBodyBackgroundColor;
  final Color? styleBodyBorderColor;
  final Color? styleRingTextColor;
  final Color? styleNameTextColor;
  final Color? styleDescriptionTextColor;

  /// Per-word colouring of the ring, name and description (see the card
  /// style sheet's Words tab); null = the plain text.
  final PedigreeRichText? styleRingRich;
  final PedigreeRichText? styleNameRich;
  final PedigreeRichText? styleDescriptionRich;

  /// Size / bold / font / alignment picked on the style sheet's Font tab,
  /// painted on the card as they are chosen; null = the card's own look.
  final PedigreeTextPreview? styleRingText;
  final PedigreeTextPreview? styleNameText;
  final PedigreeTextPreview? styleDescriptionText;
  final bool hasCustomStyle;
  final Future<void> Function(BuildContext cardContext)? onEditStyle;

  const PedigreeInlineEditableTreeCard({
    super.key,
    required this.treeKey,
    required this.position,
    required this.node,
    required this.selected,
    required this.width,
    required this.height,
    required this.cubit,
    this.styleHeaderBackgroundColor,
    this.styleHeaderBorderColor,
    this.styleBodyBackgroundColor,
    this.styleBodyBorderColor,
    this.styleRingTextColor,
    this.styleNameTextColor,
    this.styleDescriptionTextColor,
    this.styleRingRich,
    this.styleNameRich,
    this.styleDescriptionRich,
    this.styleRingText,
    this.styleNameText,
    this.styleDescriptionText,
    this.hasCustomStyle = false,
    this.onEditStyle,
  });

  @override
  State<PedigreeInlineEditableTreeCard> createState() =>
      _PedigreeInlineEditableTreeCardState();
}

enum _InlineField { none, ring, name, description }

class _PedigreeInlineEditableTreeCardState
    extends State<PedigreeInlineEditableTreeCard> {
  late TextEditingController _ringCtrl;
  late TextEditingController _nameCtrl;
  late TextEditingController _descCtrl;
  final _ringFocus = FocusNode();
  final _nameFocus = FocusNode();
  final _descFocus = FocusNode();

  _InlineField _editing = _InlineField.none;
  bool _saving = false;
  bool _deleting = false;
  // True while this card's color sheet is open — highlights the card so it
  // reads as "the one being styled" next to the sheet.
  bool _styling = false;

  Future<void> _openStyleEditor() async {
    final onEditStyle = widget.onEditStyle;
    if (onEditStyle == null || _styling) return;
    setState(() => _styling = true);
    try {
      await onEditStyle(context);
    } finally {
      if (mounted) setState(() => _styling = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _ringCtrl = TextEditingController(text: widget.node?.ringNumber ?? '');
    _nameCtrl = TextEditingController(text: widget.node?.name ?? '');
    _descCtrl = TextEditingController(text: widget.node?.breed ?? '');
    _ringFocus.addListener(() => _handleFocusChange(_InlineField.ring));
    _nameFocus.addListener(() => _handleFocusChange(_InlineField.name));
    _descFocus.addListener(() => _handleFocusChange(_InlineField.description));
  }

  @override
  void didUpdateWidget(covariant PedigreeInlineEditableTreeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Refresh controllers from fresh tree data (e.g. after a save reload,
    // or an edit made elsewhere) — but never while the user has that exact
    // field open, so live typing is never clobbered mid-edit.
    if (_editing != _InlineField.ring) {
      _syncController(_ringCtrl, widget.node?.ringNumber ?? '');
    }
    if (_editing != _InlineField.name) {
      _syncController(_nameCtrl, widget.node?.name ?? '');
    }
    if (_editing != _InlineField.description) {
      _syncController(_descCtrl, widget.node?.breed ?? '');
    }
  }

  void _syncController(TextEditingController controller, String value) {
    if (controller.text != value) controller.text = value;
  }

  @override
  void dispose() {
    _ringCtrl.dispose();
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _ringFocus.dispose();
    _nameFocus.dispose();
    _descFocus.dispose();
    super.dispose();
  }

  FocusNode _focusFor(_InlineField field) => switch (field) {
    _InlineField.ring => _ringFocus,
    _InlineField.name => _nameFocus,
    _InlineField.description => _descFocus,
    _InlineField.none => _ringFocus,
  };

  // Safety net for focus lost outside the advance/close paths below (e.g.
  // the on-screen keyboard dismissed via the back button).
  void _handleFocusChange(_InlineField field) {
    if (_focusFor(field).hasFocus || _editing != field) return;
    Future.microtask(() {
      if (mounted && _editing == field) _commit(field);
    });
  }

  // Gated on `_saving` — a user tap shouldn't jump into a field while a
  // previous edit on this same card is still being persisted. Also gated on
  // `birdId` — ancestors extracted from an AI/OCR scan aren't standalone
  // birds (see `PedigreeTreeCubit._walkAncestorTree`), so there's nothing to
  // PATCH; those cards render read-only.
  void _startEditing(_InlineField field) {
    if (_saving || widget.node?.birdId == null) return;
    _beginEditing(field);
  }

  // Unconditional — used to auto-advance ring → name right after kicking
  // off the ring save, which is deliberately not awaited before advancing
  // (so `_saving` may still be true at that point).
  void _beginEditing(_InlineField field) {
    setState(() => _editing = field);
    final focus = _focusFor(field);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FocusScope.of(context).requestFocus(focus);
    });
  }

  // Shared by the field's IME "next"/"done" action and tapping away from
  // it — ring auto-advances to name; name and description just commit and
  // close.
  void _advance(_InlineField from) {
    switch (from) {
      case _InlineField.ring:
        _commit(from, thenStart: _InlineField.name);
      case _InlineField.name:
      case _InlineField.description:
      case _InlineField.none:
        _commit(from);
        FocusScope.of(context).unfocus();
    }
  }

  Future<void> _commit(_InlineField field, {_InlineField? thenStart}) async {
    setState(() => _editing = _InlineField.none);
    final birdId = widget.node?.birdId;
    if (birdId == null) {
      if (thenStart != null) _beginEditing(thenStart);
      return;
    }

    final (controller, original, backendKey) = switch (field) {
      _InlineField.ring => (
        _ringCtrl,
        widget.node?.ringNumber ?? '',
        'ring_number',
      ),
      _InlineField.name => (_nameCtrl, widget.node?.name ?? '', 'name'),
      _InlineField.description => (
        _descCtrl,
        widget.node?.breed ?? '',
        'description',
      ),
      _InlineField.none => (null, '', ''),
    };
    if (controller == null) return;

    final value = controller.text.trim();
    if (value == original.trim()) {
      if (thenStart != null) _beginEditing(thenStart);
      return;
    }

    setState(() => _saving = true);
    final result = await sl<PedigreeBirdsRepository>().updateBird(birdId, {
      backendKey: value,
    });
    if (!mounted) return;
    result.fold(
      (failure) {
        controller.text = original;
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.message),
            backgroundColor: AppColors.error,
          ),
        );
      },
      (_) async {
        await widget.cubit.load();
        if (!mounted) return;
        setState(() => _saving = false);
      },
    );
    if (thenStart != null) _beginEditing(thenStart);
  }

  Future<void> _openFullEditor() async {
    setState(() => _editing = _InlineField.none);
    await openPedigreeTreeNode(
      context: context,
      treeKey: widget.treeKey,
      position: widget.position,
      node: widget.node,
      cubit: widget.cubit,
      isReadOnly: false,
    );
  }

  // Deletes this node AND everything above it in the tree (its father,
  // mother, and their own ancestors) via [PedigreeTreeCubit.removeNode] —
  // gated behind a confirmation dialog since it can't be undone.
  Future<void> _confirmAndDelete() async {
    if (_saving || _deleting) return;
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.pedigreeDeleteNodeTitle),
        content: Text(l.pedigreeDeleteNodeConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _deleting = true);
    await widget.cubit.removeNode(widget.treeKey, widget.position);
    if (!mounted) return;
    setState(() => _deleting = false);

    final failureMessage = widget.cubit.state.status == PedigreeTreeStatus.error
        ? widget.cubit.state.errorMessage
        : null;
    if (failureMessage != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failureMessage),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  /// [text] as shown on the card: plain, or word by word in the colours picked
  /// on the style sheet's Words tab.
  Widget _styledText(
    String text,
    PedigreeRichText? rich,
    TextStyle style, {
    TextAlign? align,
  }) {
    if (rich == null || !rich.hasStyle) {
      return _aligned(Text(text, style: style, textAlign: align), align);
    }
    final spans = <InlineSpan>[];
    for (var l = 0; l < rich.lines.length; l++) {
      if (l > 0) spans.add(const TextSpan(text: '\n'));
      final line = rich.lines[l];
      for (var w = 0; w < line.length; w++) {
        final word = line[w];
        spans.add(
          TextSpan(
            text: w == 0 ? word.text : ' ${word.text}',
            style: TextStyle(
              color: colorFromHex(word.color),
              fontWeight: word.bold ? FontWeight.w800 : null,
            ),
          ),
        );
      }
    }
    return _aligned(
      Text.rich(TextSpan(style: style, children: spans), textAlign: align),
      align,
    );
  }

  /// Text only lines up left/centre/right inside the full box width.
  Widget _aligned(Widget text, TextAlign? align) =>
      align == null ? text : SizedBox(width: double.infinity, child: text);

  /// [base] with the Font tab's choices applied. Sizes follow the slider
  /// relative to its neutral 12 pt, so the change is visible on this small
  /// card without pretending to match the provider's exact point sizes.
  TextStyle _previewStyle(TextStyle base, PedigreeTextPreview? preview) {
    if (preview == null || preview.isEmpty) return base;
    var style = base;
    final size = preview.fontSize;
    if (size != null && base.fontSize != null) {
      style = style.copyWith(
        fontSize: base.fontSize! * (size / 12).clamp(0.6, 1.9),
      );
    }
    final bold = preview.bold;
    if (bold != null) {
      style = style.copyWith(
        fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
      );
    }
    return _withFontFamily(style, preview.fontFamily);
  }

  /// Best-effort face for the provider's font names: Mada ships with the app,
  /// Cairo comes from Google Fonts, DejaVu Serif is shown as the system serif
  /// and the other sans faces as the system sans. The PDF uses the real font.
  TextStyle _withFontFamily(TextStyle style, String? family) {
    switch (family) {
      case null:
        return style;
      case 'Mada':
        return style.copyWith(fontFamily: 'Mada');
      case 'Cairo':
        return GoogleFonts.cairo(textStyle: style);
      case 'DejaVu Serif':
        return style.copyWith(fontFamily: 'serif');
      default:
        return style.copyWith(fontFamily: 'sans-serif');
    }
  }

  TextAlign? _alignOf(PedigreeTextPreview? preview) =>
      switch (preview?.hAlign) {
        'Left' => TextAlign.left,
        'Center' => TextAlign.center,
        'Right' => TextAlign.right,
        _ => null,
      };

  Widget _descriptionText(String description, TextStyle style) {
    if (description.isEmpty) {
      return Text(
        localizedText(ar: '+ إضافة وصف', en: '+ Add description'),
        style: style,
      );
    }
    return _styledText(
      description,
      widget.styleDescriptionRich,
      style,
      align: _alignOf(widget.styleDescriptionText),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ring = _ringCtrl.text.trim();
    final genColor = AppColors.pedigreeGenerationColor(widget.position.length);

    if (ring.isEmpty &&
        widget.node?.birdId == null &&
        _editing == _InlineField.none) {
      return GestureDetector(
        onTap: _openFullEditor,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: widget.selected
                  ? AppColors.purple
                  : AppColors.primary.withValues(alpha: 0.3),
              width: widget.selected ? 2.2 : 1.2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.add_circle_outline,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(height: 4),
              Text(
                PedigreeNode.positionLabel(widget.position),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 9, color: AppColors.primary),
              ),
            ],
          ),
        ),
      );
    }

    final outerBorderColor = _styling
        ? AppColors.primary
        : widget.selected
        ? AppColors.purple
        : AppColors.border;
    final name = _nameCtrl.text.trim();
    final description = _descCtrl.text.trim();
    final nameStyle = _previewStyle(
      TextStyle(
        fontSize: 9.5,
        height: 1.15,
        fontWeight: FontWeight.w600,
        color:
            widget.styleNameTextColor ??
            (name.isEmpty ? AppColors.textHint : AppColors.textPrimary),
      ),
      widget.styleNameText,
    );
    final descStyle = _previewStyle(
      TextStyle(
        fontSize: 8.5,
        height: 1.15,
        color:
            widget.styleDescriptionTextColor ??
            (description.isEmpty ? AppColors.textHint : AppColors.textPrimary),
      ),
      widget.styleDescriptionText,
    );
    final ringStyle = _previewStyle(
      TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: widget.styleRingTextColor ?? genColor,
        fontFamily: 'monospace',
      ),
      widget.styleRingText,
    );
    final ringAlign = _alignOf(widget.styleRingText);
    final nameAlign = _alignOf(widget.styleNameText);
    final displayName = name.isEmpty
        ? localizedText(ar: '+ إضافة اسم', en: '+ Add name')
        : name;

    return ConstrainedBox(
      // A floor, not a fixed size — [widget.height] already matches this
      // node's measured content, but a minHeight lets the box grow further,
      // live, as the user types more into the name/description fields.
      constraints: BoxConstraints(minHeight: widget.height),
      child: Container(
        width: widget.width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: outerBorderColor,
            width: _styling
                ? 2.8
                : widget.selected || widget.hasCustomStyle
                ? 2.2
                : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        // Ring/name/description are pedigree data — always pasted in
        // English/Latin script regardless of app locale — so this card's
        // content forces LTR instead of following the ambient (possibly
        // RTL) Directionality.
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(6, 4, 4, 4),
                decoration: BoxDecoration(
                  color:
                      widget.styleHeaderBackgroundColor ??
                      genColor.withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(9),
                  ),
                  border: widget.styleHeaderBorderColor != null
                      ? Border.all(
                          color: widget.styleHeaderBorderColor!,
                          width: 1.4,
                        )
                      : null,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _editing == _InlineField.ring
                          ? PedigreeInlineTextField(
                              controller: _ringCtrl,
                              focusNode: _ringFocus,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: widget.styleRingTextColor ?? genColor,
                              fontFamily: 'monospace',
                              hintText: localizedText(ar: 'الحلقة', en: 'Ring'),
                              onDone: () => _advance(_InlineField.ring),
                            )
                          : GestureDetector(
                              onTap: () => _startEditing(_InlineField.ring),
                              child: _styledText(
                                ring,
                                widget.styleRingRich,
                                ringStyle,
                                align: ringAlign,
                              ),
                            ),
                    ),
                    if (widget.node?.gender == 'male')
                      const Icon(
                        Icons.male_rounded,
                        size: 14,
                        color: AppColors.blue,
                      )
                    else if (widget.node?.gender == 'female')
                      const Icon(
                        Icons.female_rounded,
                        size: 14,
                        color: AppColors.purple,
                      ),
                    if ((widget.node?.photo?.trim().isNotEmpty ?? false))
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 4),
                        child: Icon(
                          Icons.photo_rounded,
                          size: 13,
                          color: genColor,
                        ),
                      ),
                    if (widget.onEditStyle != null)
                      _PulsingPaletteButton(
                        active: widget.hasCustomStyle,
                        editing: _styling,
                        idleColor: genColor.withValues(alpha: 0.75),
                        onTap: _openStyleEditor,
                      ),
                    if (_saving || _deleting)
                      const Padding(
                        padding: EdgeInsetsDirectional.only(start: 4),
                        child: SizedBox(
                          width: 11,
                          height: 11,
                          child: CircularProgressIndicator(strokeWidth: 1.5),
                        ),
                      )
                    else ...[
                      if (widget.node?.birdId != null)
                        InkWell(
                          onTap: _confirmAndDelete,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(start: 4),
                            child: Icon(
                              Icons.delete_outline_rounded,
                              size: 14,
                              color: AppColors.error.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                      if (widget.node?.birdId != null)
                        InkWell(
                          onTap: _openFullEditor,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(start: 4),
                            child: Icon(
                              Icons.open_in_full_rounded,
                              size: 13,
                              color: genColor.withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(6, 3, 6, 3),
                decoration: BoxDecoration(
                  color: widget.styleBodyBackgroundColor,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(9),
                  ),
                  border: widget.styleBodyBorderColor != null
                      ? Border.all(
                          color: widget.styleBodyBorderColor!,
                          width: 1.4,
                        )
                      : null,
                ),
                // No line caps or ellipsis — the card is already sized (by the
                // canvas layout) to fit this content exactly.
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _editing == _InlineField.name
                        ? PedigreeInlineTextField(
                            controller: _nameCtrl,
                            focusNode: _nameFocus,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            hintText: localizedText(ar: 'الاسم', en: 'Name'),
                            onDone: () => _advance(_InlineField.name),
                          )
                        : GestureDetector(
                            onTap: () => _startEditing(_InlineField.name),
                            child: name.isEmpty
                                ? Text(displayName, style: nameStyle)
                                : _styledText(
                                    displayName,
                                    widget.styleNameRich,
                                    nameStyle,
                                    align: nameAlign,
                                  ),
                          ),
                    const SizedBox(height: 2),
                    _editing == _InlineField.description
                        ? PedigreeInlineDescriptionField(
                            controller: _descCtrl,
                            focusNode: _descFocus,
                            style: descStyle,
                            hintText: localizedText(
                              ar: '+ إضافة وصف',
                              en: '+ Add description',
                            ),
                            onDone: () => _advance(_InlineField.description),
                          )
                        : GestureDetector(
                            onTap: () =>
                                _startEditing(_InlineField.description),
                            child: _descriptionText(description, descStyle),
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The card header's color-customization button: a palette icon that gently
/// breathes (scale 1.0 to 1.15) so the feature is noticed, without moving
/// neighbouring icons — the scale is paint-only, layout stays fixed. Holds
/// still while its sheet is open and whenever the OS asks for reduced motion.
class _PulsingPaletteButton extends StatefulWidget {
  final bool active;
  final bool editing;
  final Color idleColor;
  final VoidCallback onTap;

  const _PulsingPaletteButton({
    required this.active,
    required this.editing,
    required this.idleColor,
    required this.onTap,
  });

  @override
  State<_PulsingPaletteButton> createState() => _PulsingPaletteButtonState();
}

class _PulsingPaletteButtonState extends State<_PulsingPaletteButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 1.0,
    end: 1.15,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant _PulsingPaletteButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.editing != widget.editing) _syncAnimation();
  }

  void _syncAnimation() {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion || widget.editing) {
      _controller.stop();
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final highlighted = widget.active || widget.editing;
    final label = localizedText(
      ar: 'تخصيص الألوان والخط',
      en: 'Customize colors & font',
    );
    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        child: InkResponse(
          onTap: widget.onTap,
          radius: 18,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
            child: ScaleTransition(
              scale: _scale,
              child: Icon(
                highlighted ? Icons.palette_rounded : Icons.palette_outlined,
                size: pedigreeCardPaletteIconSize,
                color: highlighted ? AppColors.primary : widget.idleColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
