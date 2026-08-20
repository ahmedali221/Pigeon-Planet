import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../model/pedigree_birds_repository.dart';
import '../../model/pedigree_tree_model.dart';
import '../../viewmodel/pedigree_tree_cubit.dart';
import 'pedigree_inline_field.dart';
import 'pedigree_node_actions.dart';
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
  // when provided, adds a small palette button that opens that styling UI.
  final Color? styleHeaderBackgroundColor;
  final Color? styleHeaderBorderColor;
  final Color? styleBodyBackgroundColor;
  final Color? styleBodyBorderColor;
  final Color? styleRingTextColor;
  final Color? styleNameTextColor;
  final Color? styleDescriptionTextColor;
  final bool hasCustomStyle;
  final VoidCallback? onEditStyle;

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
        SnackBar(content: Text(failureMessage), backgroundColor: AppColors.error),
      );
    }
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

    final outerBorderColor = widget.selected ? AppColors.purple : AppColors.border;
    final name = _nameCtrl.text.trim();
    final description = _descCtrl.text.trim();
    final nameStyle = TextStyle(
      fontSize: 9.5,
      height: 1.15,
      fontWeight: FontWeight.w600,
      color: widget.styleNameTextColor ??
          (name.isEmpty ? AppColors.textHint : AppColors.textPrimary),
    );
    final descStyle = TextStyle(
      fontSize: 8.5,
      height: 1.15,
      color: widget.styleDescriptionTextColor ??
          (description.isEmpty ? AppColors.textHint : AppColors.textPrimary),
    );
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
            width: widget.selected || widget.hasCustomStyle ? 2.2 : 1.2,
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
                  color: widget.styleHeaderBackgroundColor ??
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
                              child: Text(
                                ring,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: widget.styleRingTextColor ?? genColor,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                    ),
                    if (widget.node?.gender == 'male')
                      const Icon(
                        Icons.male_rounded,
                        size: 12,
                        color: AppColors.blue,
                      )
                    else if (widget.node?.gender == 'female')
                      const Icon(
                        Icons.female_rounded,
                        size: 12,
                        color: AppColors.purple,
                      ),
                    if ((widget.node?.photo?.trim().isNotEmpty ?? false))
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 4),
                        child: Icon(
                          Icons.photo_rounded,
                          size: 12,
                          color: genColor,
                        ),
                      ),
                    if (widget.onEditStyle != null)
                      InkWell(
                        onTap: widget.onEditStyle,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(start: 4),
                          child: Icon(
                            widget.hasCustomStyle
                                ? Icons.palette_rounded
                                : Icons.palette_outlined,
                            size: 12,
                            color: widget.hasCustomStyle
                                ? AppColors.primary
                                : genColor.withValues(alpha: 0.7),
                          ),
                        ),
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
                            padding: const EdgeInsetsDirectional.only(
                              start: 4,
                            ),
                            child: Icon(
                              Icons.delete_outline_rounded,
                              size: 12,
                              color: AppColors.error.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                      if (widget.node?.birdId != null)
                        InkWell(
                          onTap: _openFullEditor,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: 4,
                            ),
                            child: Icon(
                              Icons.open_in_full_rounded,
                              size: 11,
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
                            child: Text(displayName, style: nameStyle),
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
                            child: Text(
                              description.isEmpty
                                  ? localizedText(
                                      ar: '+ إضافة وصف',
                                      en: '+ Add description',
                                    )
                                  : description,
                              style: descStyle,
                            ),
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
