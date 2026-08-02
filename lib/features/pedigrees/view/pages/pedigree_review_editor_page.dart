import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/widgets/file_source_sheet.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/pedigree_document_model.dart';
import '../../model/pedigree_reference_data.dart';
import '../../model/pedigree_review_node.dart';
import '../../model/pedigree_tree_model.dart';
import '../../viewmodel/pedigree_box_mapper.dart';
import '../../viewmodel/pedigree_tree_cubit.dart';
import '../../viewmodel/pedigrees_bloc.dart';
import '../../viewmodel/pedigrees_event.dart';
import '../../viewmodel/pedigrees_state.dart';
import '../widgets/pedigree_certificate_viewer.dart';
import '../widgets/pedigree_tree_canvas.dart';
import 'pedigree_tree_page.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// Split-screen review editor: the original certificate (zoomable, with box
/// overlays) beside an editable pedigree laid out in the same order. Tapping a
/// box highlights its field and vice-versa. Ends with a gender + bird-status
/// bottom sheet, then saves the whole tree in one call.
class PedigreeReviewEditorPage extends StatefulWidget {
  final PedigreeDocumentModel document;

  const PedigreeReviewEditorPage({super.key, required this.document});

  @override
  State<PedigreeReviewEditorPage> createState() =>
      _PedigreeReviewEditorPageState();
}

class _PedigreeReviewEditorPageState extends State<PedigreeReviewEditorPage> {
  static const String _addGenerationPickerValue = '__add_generation__';

  late final List<PedigreeBox> _boxes;
  late Map<String, PedigreeBox> _pathToBox;
  late Map<int, String> _boxIndexToPath;
  late int _maxGen;
  late final Map<String, _CellState> _cells;

  String? _selectedPath;
  bool _uploading = false;
  // Fraction of the main axis given to the image panel (drag to resize).
  double _split = 0.5;

  @override
  void initState() {
    super.initState();
    _boxes = PedigreeBox.parseAll(widget.document.extractedBoxes);
    _pathToBox = PedigreeBoxMapper.mapToPositions(_boxes);
    _rebuildReverseMapping();
    _maxGen = _boxes.isEmpty
        ? 1
        : PedigreeBoxMapper.maxAssignedGeneration(_pathToBox);

    _cells = {};
    for (int gen = 0; gen <= _maxGen; gen++) {
      _createGenerationCells(gen);
    }
  }

  void _rebuildReverseMapping() {
    _boxIndexToPath = {
      for (final entry in _pathToBox.entries) entry.value.index: entry.key,
    };
  }

  void _createGenerationCells(int generation) {
    for (final path in PedigreeNode.positionsForGeneration(generation)) {
      _cells[path] = _CellState(
        path: path,
        box: _pathToBox[path],
        onChanged: () => setState(() {}),
      );
    }
  }

  void _addGeneration() {
    if (_maxGen >= PedigreeBoxMapper.maxGeneration) return;
    setState(() {
      _maxGen += 1;
      _createGenerationCells(_maxGen);
    });
  }

  @override
  void dispose() {
    for (final cell in _cells.values) {
      cell.dispose();
    }
    super.dispose();
  }

  void _select(String? path) {
    setState(() => _selectedPath = path);
  }

  Future<void> _handleBoxTap(PedigreeBox box) async {
    final mappedPath = _boxIndexToPath[box.index];
    if (mappedPath != null) {
      _select(mappedPath);
      return;
    }

    final path = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => _PathPickerSheet(
        box: box,
        paths: _cells.keys.toList(),
        pathToBox: _pathToBox,
        canAddGeneration: _maxGen < PedigreeBoxMapper.maxGeneration,
      ),
    );
    if (!mounted || path == null) return;
    if (path == _addGenerationPickerValue) {
      _addGeneration();
      await _handleBoxTap(box);
      return;
    }
    await _assignBoxToPath(box, path);
  }

  Future<void> _showBoxPicker(_CellState cell) async {
    final result = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _BoxPickerSheet(
        boxes: _boxes,
        path: cell.path,
        pathToBox: _pathToBox,
      ),
    );
    if (result == null || !mounted) return;
    if (result == -1) {
      _unlinkBox(cell.path);
      return;
    }
    final box = _boxes.firstWhere((candidate) => candidate.index == result);
    await _assignBoxToPath(box, cell.path);
  }

  Future<void> _assignBoxToPath(PedigreeBox box, String targetPath) async {
    final sourcePath = _boxIndexToPath[box.index];
    if (sourcePath == targetPath) {
      _select(targetPath);
      return;
    }

    final targetCell = _cells[targetPath]!;
    final sourceCell = sourcePath == null ? null : _cells[sourcePath];
    final dirtyCells = [
      if (targetCell.dirty) targetCell,
      if (sourceCell?.dirty == true) sourceCell!,
    ];
    if (dirtyCells.isNotEmpty && !await _confirmMappingReplacement()) return;
    if (!mounted) return;

    final displacedBox = targetCell.box;
    final updatedMapping = PedigreeBoxMapper.reassignBox(
      _pathToBox,
      box: box,
      targetPath: targetPath,
    );
    setState(() {
      if (sourcePath != null && sourceCell != null) {
        sourceCell.applyBox(displacedBox, notify: false);
      }

      targetCell.applyBox(box, notify: false);
      _pathToBox = updatedMapping;
      _rebuildReverseMapping();
      _selectedPath = targetPath;
    });
  }

  void _unlinkBox(String path) {
    final cell = _cells[path];
    if (cell?.box == null) return;
    setState(() {
      cell!.applyBox(null, replaceText: false, notify: false);
      _pathToBox.remove(path);
      _rebuildReverseMapping();
      _selectedPath = path;
    });
  }

  Future<bool> _confirmMappingReplacement() async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(
              localizedText(ar: 'تغيير ربط المربع؟', en: 'Change box mapping?'),
            ),
            content: Text(
              localizedText(
                ar: 'سيتم استبدال النص المعدّل في الخانات المتأثرة بنص OCR للمربعات الجديدة.',
                en: 'Edited text in the affected cells will be replaced with the newly mapped boxes’ OCR text.',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(localizedText(ar: 'إلغاء', en: 'Cancel')),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(localizedText(ar: 'تغيير', en: 'Change')),
              ),
            ],
          ),
        ) ??
        false;
  }

  String? _validate() {
    final l = AppLocalizations.of(context);
    final subject = _cells[''];
    if (subject == null || subject.ringCtrl.text.trim().isEmpty) {
      return l.yjbThdydAhdAlmrbaatBaatbarh;
    }
    final filled = _cells.values
        .where((c) => c.ringCtrl.text.trim().isNotEmpty)
        .toList();
    // Every filled ancestor must have its parent slot filled too — the backend
    // rejects orphan paths (e.g. FF without F).
    final filledPaths = filled.map((c) => c.path).toSet();
    for (final path in filledPaths) {
      if (path.isEmpty) continue;
      final parent = path.substring(0, path.length - 1);
      if (!filledPaths.contains(parent)) {
        return localizedText(
          ar:
              'أدخل رقم "${PedigreeNode.positionLabel(parent)}" قبل '
              '"${PedigreeNode.positionLabel(path)}".',
          en:
              'Fill "${PedigreeNode.positionLabel(parent)}" before '
              '"${PedigreeNode.positionLabel(path)}".',
        );
      }
    }
    return null;
  }

  Future<void> _onContinue() async {
    final error = _validate();
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.error),
      );
      return;
    }
    final result = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _FinalizeSheet(),
    );
    if (result == null || !mounted) return;
    await _save(
      subjectSex: result['sex']!,
      subjectStatus: result['status']!,
      salePrice: result['salePrice'],
      buyerName: result['buyerName'],
      buyerPhone: result['buyerPhone'],
      pointName: result['pointName'],
    );
  }

  Future<void> _save({
    required String subjectSex,
    required String subjectStatus,
    String? salePrice,
    String? buyerName,
    String? buyerPhone,
    String? pointName,
  }) async {
    setState(() => _uploading = true);
    final filled = _cells.values
        .where((c) => c.ringCtrl.text.trim().isNotEmpty)
        .toList();

    final nodes = <PedigreeReviewNode>[];
    for (final cell in filled) {
      String? photoUrl;
      if (cell.localPhotoPath != null) {
        final uploaded = await CloudinaryService.uploadImage(
          cell.localPhotoPath!,
          cell.ringCtrl.text.trim(),
        );
        if (!mounted) return;
        if (uploaded == null) {
          setState(() => _uploading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                localizedText(
                  ar: 'فشل رفع صورة الطائر، حاول مرة أخرى.',
                  en: 'Bird photo upload failed, please try again.',
                ),
              ),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
        photoUrl = uploaded;
      }
      nodes.add(
        PedigreeReviewNode(
          path: cell.path.toUpperCase(),
          boxId: cell.box?.boxId,
          ringNumber: cell.ringCtrl.text.trim(),
          name: cell.nameCtrl.text.trim().isEmpty
              ? null
              : cell.nameCtrl.text.trim(),
          description: cell.descCtrl.text.trim().isEmpty
              ? null
              : cell.descCtrl.text.trim(),
          photo: photoUrl,
          // The subject's gender and status were chosen in the bottom sheet.
          sex: cell.path.isEmpty ? subjectSex : null,
          status: cell.path.isEmpty ? subjectStatus : null,
          salePrice: cell.path.isEmpty ? salePrice : null,
          buyerName: cell.path.isEmpty ? buyerName : null,
          buyerPhone: cell.path.isEmpty ? buyerPhone : null,
          pointName: cell.path.isEmpty ? pointName : null,
        ),
      );
    }

    if (!mounted) return;
    setState(() => _uploading = false);
    context.read<PedigreesBloc>().add(
      PedigreeTreeReviewSubmitted(documentId: widget.document.id, nodes: nodes),
    );
  }

  Future<void> _pickPhoto(_CellState cell) async {
    final file = await FileSourceSheet.show(context);
    final path = file?.path;
    if (path == null) return;
    setState(() => cell.localPhotoPath = path);
  }

  Future<void> _openEditSheet(_CellState cell) async {
    _select(cell.path);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EditCellSheet(
        cell: cell,
        onPickPhoto: () => _pickPhoto(cell),
        onManageMapping: () => _showBoxPicker(cell),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PedigreesBloc, PedigreesState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == PedigreesStatus.treeReviewed) {
          _showSuccessThenExit();
        } else if (state.status == PedigreesStatus.error &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: PPWAppBar(
          title: localizedText(ar: 'مراجعة وتعديل', en: 'Review & Edit'),
          showCartAction: false,
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(child: _buildSplit(context)),
              _ContinueBar(
                busy: _uploading,
                onPressed: _uploading ? null : _onContinue,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSplit(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final imagePanel = PedigreeCertificateViewer(
          imageUrl: widget.document.previewUrl ?? widget.document.fileUrl,
          isPdf: _isPdfUrl(widget.document.fileUrl),
          boxes: _boxes,
          boxIndexToPath: _boxIndexToPath,
          selectedPath: _selectedPath,
          onBoxTapped: _handleBoxTap,
        );
        final treePanel = _TreeEditorPanel(
          cells: _cells,
          maxGen: _maxGen,
          selectedPath: _selectedPath,
          onSelect: _select,
          onOpenFullEditor: _openEditSheet,
          onAddGeneration: _maxGen < PedigreeBoxMapper.maxGeneration
              ? _addGeneration
              : null,
        );

        if (isWide) {
          final leftWidth = constraints.maxWidth * _split;
          return Row(
            children: [
              SizedBox(width: leftWidth, child: imagePanel),
              _DragDivider(
                horizontal: false,
                onDrag: (delta) => setState(() {
                  _split = (_split + delta / constraints.maxWidth).clamp(
                    0.25,
                    0.75,
                  );
                }),
              ),
              Expanded(child: treePanel),
            ],
          );
        }
        final topHeight = constraints.maxHeight * _split;
        return Column(
          children: [
            SizedBox(height: topHeight, child: imagePanel),
            _DragDivider(
              horizontal: true,
              onDrag: (delta) => setState(() {
                _split = (_split + delta / constraints.maxHeight).clamp(
                  0.25,
                  0.75,
                );
              }),
            ),
            Expanded(child: treePanel),
          ],
        );
      },
    );
  }

  bool _isPdfUrl(String? url) {
    if (url == null) return false;
    final path = Uri.tryParse(url)?.path ?? url;
    return path.toLowerCase().endsWith('.pdf');
  }

  void _showSuccessThenExit() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: AppColors.success,
              size: 56,
            ),
            const SizedBox(height: 14),
            Text(
              localizedText(
                ar: 'تم حفظ شهادة النسب بنجاح',
                en: 'Pedigree saved successfully',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext); // close dialog
              _openTreeThenPop();
            },
            child: Text(localizedText(ar: 'عرض الشجرة', en: 'View tree')),
          ),
        ],
      ),
    );
  }

  void _openTreeThenPop() {
    final subject = _cells[''];
    final treeKey = subject?.ringCtrl.text.trim() ?? '';
    final treeCubit = sl<PedigreeTreeCubit>()..load();
    // Replace the editor with the rendered tree; the certificates list stays
    // beneath it in the stack.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: treeCubit,
          child: PedigreeTreePage(treeKey: treeKey),
        ),
      ),
    );
  }
}

// ── Per-cell editable state ───────────────────────────────────────────────────

class _CellState {
  final String path;
  PedigreeBox? box;
  final TextEditingController ringCtrl;
  final TextEditingController nameCtrl;
  final TextEditingController descCtrl;
  final FocusNode ringFocus = FocusNode();
  final FocusNode nameFocus = FocusNode();
  final FocusNode descFocus = FocusNode();
  String? localPhotoPath;
  bool dirty = false;

  String _initialRing;
  String _initialName;
  String _initialDesc;
  final VoidCallback _onChanged;
  bool _syncingBox = false;

  _CellState({
    required this.path,
    required this.box,
    required VoidCallback onChanged,
  }) : _onChanged = onChanged,
       _initialRing = box?.ringGuess ?? '',
       _initialName = box?.nameGuess ?? '',
       _initialDesc = box?.descriptionGuess ?? '',
       ringCtrl = TextEditingController(text: box?.ringGuess ?? ''),
       nameCtrl = TextEditingController(text: box?.nameGuess ?? ''),
       descCtrl = TextEditingController(text: box?.descriptionGuess ?? '') {
    void listen() {
      if (_syncingBox) return;
      final nowDirty =
          ringCtrl.text != _initialRing ||
          nameCtrl.text != _initialName ||
          descCtrl.text != _initialDesc;
      if (nowDirty != dirty) {
        dirty = nowDirty;
        onChanged();
      }
    }

    ringCtrl.addListener(listen);
    nameCtrl.addListener(listen);
    descCtrl.addListener(listen);
  }

  void applyBox(
    PedigreeBox? value, {
    bool replaceText = true,
    bool notify = true,
  }) {
    box = value;
    if (replaceText) {
      _syncingBox = true;
      final ring = value?.ringGuess ?? '';
      final name = value?.nameGuess ?? '';
      final description = value?.descriptionGuess ?? '';
      ringCtrl.text = ring;
      nameCtrl.text = name;
      descCtrl.text = description;
      _initialRing = ring;
      _initialName = name;
      _initialDesc = description;
      dirty = false;
      _syncingBox = false;
    }
    if (notify) _onChanged();
  }

  void dispose() {
    ringCtrl.dispose();
    nameCtrl.dispose();
    descCtrl.dispose();
    ringFocus.dispose();
    nameFocus.dispose();
    descFocus.dispose();
  }
}

// ── Tree editor panel (editable, laid out like the saved pedigree tree) ───────

// Holds computed layout dimensions passed through the canvas hierarchy.
class _TreeEditorPanel extends StatelessWidget {
  final Map<String, _CellState> cells;
  final int maxGen;
  final String? selectedPath;
  final ValueChanged<String> onSelect;
  final ValueChanged<_CellState> onOpenFullEditor;
  final VoidCallback? onAddGeneration;

  const _TreeEditorPanel({
    required this.cells,
    required this.maxGen,
    required this.selectedPath,
    required this.onSelect,
    required this.onOpenFullEditor,
    required this.onAddGeneration,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _GenerationToolbar(
          maxGeneration: maxGen,
          onAddGeneration: onAddGeneration,
        ),
        Expanded(
          // cell.dirty/box/localPhotoPath changes already trigger a parent
          // setState (full rebuild); this listenable only needs to catch
          // live ring/name/description keystrokes so cards update without a
          // dirty-flag transition.
          child: ListenableBuilder(
            listenable: Listenable.merge([
              for (final cell in cells.values) cell.ringCtrl,
              for (final cell in cells.values) cell.nameCtrl,
              for (final cell in cells.values) cell.descCtrl,
            ]),
            builder: (context, _) => PedigreeTreeCanvas(
              nodes: {
                for (final entry in cells.entries)
                  entry.key: PedigreeTreeCanvasNode(
                    ringNumber: entry.value.ringCtrl.text,
                    name: entry.value.nameCtrl.text.trim().isEmpty
                        ? null
                        : entry.value.nameCtrl.text.trim(),
                    description: entry.value.descCtrl.text.trim().isEmpty
                        ? null
                        : entry.value.descCtrl.text.trim(),
                    isLinked: entry.value.box != null,
                    hasPhoto: entry.value.localPhotoPath != null,
                    isDirty: entry.value.dirty,
                  ),
              },
              maxGen: maxGen,
              selectedPath: selectedPath,
              cardBuilder: (context, position, node, selected, width, height) =>
                  _InlineEditableNodeCard(
                    cell: cells[position]!,
                    selected: selected,
                    width: width,
                    height: height,
                    onSelect: () => onSelect(position),
                    onOpenFullEditor: () => onOpenFullEditor(cells[position]!),
                  ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Inline-editable node card ───────────────────────────────────────────────

enum _InlineField { none, ring, name, description }

/// Tap the ring/name/description text directly to edit it in place — the
/// full modal sheet (photo, box mapping, a roomier description field)
/// stays one tap away via the small expand icon, so both editing styles
/// coexist on the same card.
class _InlineEditableNodeCard extends StatefulWidget {
  final _CellState cell;
  final bool selected;
  final double width;
  final double height;
  final VoidCallback onSelect;
  final VoidCallback onOpenFullEditor;

  const _InlineEditableNodeCard({
    required this.cell,
    required this.selected,
    required this.width,
    required this.height,
    required this.onSelect,
    required this.onOpenFullEditor,
  });

  @override
  State<_InlineEditableNodeCard> createState() =>
      _InlineEditableNodeCardState();
}

class _InlineEditableNodeCardState extends State<_InlineEditableNodeCard> {
  _InlineField _editing = _InlineField.none;
  // Separate from the cell's own ring/name/descFocus (which the full modal
  // sheet's fields use) so inline editing and the modal never fight over
  // the same FocusNode if both happen to be mounted at once.
  final _ringFocus = FocusNode();
  final _nameFocus = FocusNode();
  final _descFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _ringFocus.addListener(() => _handleFocusChange(_InlineField.ring));
    _nameFocus.addListener(() => _handleFocusChange(_InlineField.name));
    _descFocus.addListener(() => _handleFocusChange(_InlineField.description));
  }

  @override
  void dispose() {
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
      if (mounted && _editing == field) {
        setState(() => _editing = _InlineField.none);
      }
    });
  }

  void _startEditing(_InlineField field) {
    widget.onSelect();
    setState(() => _editing = field);
    final focus = _focusFor(field);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) FocusScope.of(context).requestFocus(focus);
    });
  }

  // Shared by the field's IME "next"/"done" action and tapping away from
  // it — ring/name auto-advance to the next field (mirrors the modal's
  // auto-advance), description just closes.
  void _advance(_InlineField from) {
    switch (from) {
      case _InlineField.ring:
        _startEditing(_InlineField.name);
      case _InlineField.name:
        _startEditing(_InlineField.description);
      case _InlineField.description:
      case _InlineField.none:
        setState(() => _editing = _InlineField.none);
        FocusScope.of(context).unfocus();
    }
  }

  void _openFullEditor() {
    setState(() => _editing = _InlineField.none);
    widget.onOpenFullEditor();
  }

  @override
  Widget build(BuildContext context) {
    final cell = widget.cell;
    final ring = cell.ringCtrl.text.trim();
    final name = cell.nameCtrl.text.trim();
    final description = cell.descCtrl.text.trim();
    final genColor = AppColors.pedigreeGenerationColor(cell.path.length);

    if (ring.isEmpty && _editing != _InlineField.ring) {
      return GestureDetector(
        onTap: () => _startEditing(_InlineField.ring),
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
                PedigreeNode.positionLabel(cell.path),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 9, color: AppColors.primary),
              ),
            ],
          ),
        ),
      );
    }

    final borderColor = widget.selected
        ? AppColors.purple
        : cell.dirty
        ? AppColors.success
        : AppColors.border;

    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: borderColor,
          width: widget.selected ? 2.2 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(6, 4, 4, 4),
            decoration: BoxDecoration(
              color: genColor.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(9),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _editing == _InlineField.ring
                      ? _InlineTextField(
                          controller: cell.ringCtrl,
                          focusNode: _ringFocus,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: genColor,
                          fontFamily: 'monospace',
                          hintText: localizedText(ar: 'الحلقة', en: 'Ring'),
                          onDone: () => _advance(_InlineField.ring),
                        )
                      : GestureDetector(
                          onTap: () => _startEditing(_InlineField.ring),
                          child: Text(
                            ring,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: genColor,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                ),
                if (cell.box != null)
                  Icon(Icons.link_rounded, size: 12, color: genColor),
                if (cell.localPhotoPath != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 4),
                    child: Icon(Icons.photo_rounded, size: 12, color: genColor),
                  ),
                InkWell(
                  onTap: _openFullEditor,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 4),
                    child: Icon(
                      Icons.open_in_full_rounded,
                      size: 11,
                      color: genColor.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 3, 6, 3),
              // Mirrors the read-only card's fit-to-height logic: the name
              // only claims as many lines as it actually needs (measured,
              // not assumed), and the description gets whatever's left,
              // ellipsizing only once it truly runs out of room.
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const nameFontSize = 9.5;
                  const descFontSize = 8.5;
                  const rowGap = 2.0;
                  final nameStyle = TextStyle(
                    fontSize: nameFontSize,
                    fontWeight: FontWeight.w600,
                    color: name.isEmpty
                        ? AppColors.textHint
                        : AppColors.textSecondary,
                  );
                  const descStyle = TextStyle(
                    fontSize: descFontSize,
                    color: AppColors.textHint,
                  );
                  // Measured (not assumed via fontSize * a constant), so the
                  // math below matches how these styles actually render.
                  final nameLineH = pedigreeCardLineHeight(context, nameStyle);
                  final descLineH = pedigreeCardLineHeight(context, descStyle);

                  final displayName = name.isEmpty
                      ? localizedText(ar: '+ إضافة اسم', en: '+ Add name')
                      : name;
                  final naturalNameLines = pedigreeCardWrappedLineCount(
                    context,
                    displayName,
                    nameStyle,
                    constraints.maxWidth,
                  );
                  final maxNameH = constraints.maxHeight - rowGap - descLineH;
                  final nameMaxLines = math.max(
                    1,
                    math.min(naturalNameLines, (maxNameH / nameLineH).floor()),
                  );
                  final nameRowH = nameMaxLines * nameLineH + rowGap;
                  final descMaxLines = descLineH <= 0
                      ? 0
                      : math.max(
                          0,
                          ((constraints.maxHeight - nameRowH) / descLineH)
                              .floor(),
                        );
                  final showDescription =
                      _editing == _InlineField.description || descMaxLines > 0;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _editing == _InlineField.name
                          ? _InlineTextField(
                              controller: cell.nameCtrl,
                              focusNode: _nameFocus,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                              hintText: localizedText(ar: 'الاسم', en: 'Name'),
                              onDone: () => _advance(_InlineField.name),
                            )
                          : GestureDetector(
                              onTap: () => _startEditing(_InlineField.name),
                              child: Text(
                                displayName,
                                maxLines: nameMaxLines,
                                overflow: TextOverflow.ellipsis,
                                style: nameStyle,
                              ),
                            ),
                      if (showDescription) const SizedBox(height: 2),
                      if (showDescription)
                        _editing == _InlineField.description
                            ? _InlineTextField(
                                controller: cell.descCtrl,
                                focusNode: _descFocus,
                                fontSize: 8.5,
                                color: AppColors.textHint,
                                hintText: localizedText(
                                  ar: 'الوصف',
                                  en: 'Description',
                                ),
                                onDone: () =>
                                    _advance(_InlineField.description),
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
                                  maxLines: descMaxLines <= 0
                                      ? 1
                                      : descMaxLines,
                                  overflow: TextOverflow.ellipsis,
                                  style: descStyle,
                                ),
                              ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineTextField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final double fontSize;
  final FontWeight? fontWeight;
  final Color color;
  final String? fontFamily;
  final String hintText;
  final VoidCallback onDone;

  const _InlineTextField({
    required this.controller,
    required this.focusNode,
    required this.fontSize,
    required this.color,
    required this.hintText,
    required this.onDone,
    this.fontWeight,
    this.fontFamily,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: true,
      maxLines: 1,
      textAlign: TextAlign.start,
      textInputAction: TextInputAction.next,
      onSubmitted: (_) => onDone(),
      onTapOutside: (_) => onDone(),
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        fontFamily: fontFamily,
        height: 1.1,
      ),
      decoration: InputDecoration(
        isDense: true,
        isCollapsed: true,
        contentPadding: EdgeInsets.zero,
        border: InputBorder.none,
        hintText: hintText,
        hintStyle: TextStyle(fontSize: fontSize, color: AppColors.textHint),
      ),
    );
  }
}

class _GenerationToolbar extends StatelessWidget {
  final int maxGeneration;
  final VoidCallback? onAddGeneration;

  const _GenerationToolbar({
    required this.maxGeneration,
    required this.onAddGeneration,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              localizedText(
                ar: 'حتى الجيل $maxGeneration',
                en: 'Through generation $maxGeneration',
              ),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: onAddGeneration,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(
              onAddGeneration == null
                  ? localizedText(ar: 'الحد الأقصى', en: 'Maximum depth')
                  : localizedText(ar: 'إضافة جيل', en: 'Add generation'),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Edit sheet (opened by tapping a tree node) ─────────────────────────────────

class _EditCellSheet extends StatelessWidget {
  final _CellState cell;
  final VoidCallback onPickPhoto;
  final VoidCallback onManageMapping;

  const _EditCellSheet({
    required this.cell,
    required this.onPickPhoto,
    required this.onManageMapping,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hasPhoto = cell.localPhotoPath != null;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(child: _SheetHandle()),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      PedigreeNode.positionLabel(cell.path),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: onPickPhoto,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 36,
                      height: 36,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: AppColors.purpleLight,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: hasPhoto
                          ? Image.file(
                              File(cell.localPhotoPath!),
                              fit: BoxFit.cover,
                            )
                          : const Icon(
                              Icons.add_a_photo_outlined,
                              size: 18,
                              color: AppColors.purple,
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: onManageMapping,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.link_rounded,
                        size: 15,
                        color: AppColors.purple,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          cell.box == null
                              ? localizedText(
                                  ar: 'ربط بمربع ممسوح',
                                  en: 'Map a scanned box',
                                )
                              : localizedText(
                                  ar: 'المربع ${cell.box!.boxId} — تغيير',
                                  en: 'Box ${cell.box!.boxId} — change',
                                ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.purple,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.swap_horiz_rounded,
                        size: 16,
                        color: AppColors.purple,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _CellField(
                controller: cell.ringCtrl,
                focusNode: cell.ringFocus,
                nextFocus: cell.nameFocus,
                label: l.rqmAlhlqa,
                hint: localizedText(
                  ar: 'أدخل رقم الحلقة',
                  en: 'Enter ring number',
                ),
                icon: Icons.tag_rounded,
              ),
              const SizedBox(height: 12),
              _CellField(
                controller: cell.nameCtrl,
                focusNode: cell.nameFocus,
                nextFocus: cell.descFocus,
                label: l.no96,
                hint: localizedText(
                  ar: 'أدخل اسم الطائر',
                  en: 'Enter bird name',
                ),
                icon: Icons.flutter_dash_rounded,
              ),
              const SizedBox(height: 12),
              _DescriptionLinesEditor(
                controller: cell.descCtrl,
                label: l.description,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.purple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(localizedText(ar: 'تم', en: 'Done')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CellField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final FocusNode? nextFocus;
  final String label;
  final String hint;
  final IconData icon;

  const _CellField({
    required this.controller,
    required this.focusNode,
    required this.label,
    required this.hint,
    required this.icon,
    this.nextFocus,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      textAlign: TextAlign.start,
      textInputAction: nextFocus != null
          ? TextInputAction.next
          : TextInputAction.done,
      // Auto-advance to the next field so review flows without leaving the row.
      onSubmitted: (_) {
        if (nextFocus != null) {
          FocusScope.of(context).requestFocus(nextFocus);
        } else {
          FocusScope.of(context).unfocus();
        }
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 19, color: AppColors.purple),
        isDense: true,
        filled: true,
        fillColor: AppColors.inputBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

// Each OCR-detected line under a bird is its own pedigree entry (a race
// result, a lineage note, etc.) — this edits them as separate rows instead
// of one run-on text blob, while still round-tripping through [controller]
// (joined by '\n') so the rest of the cell's save/dirty-tracking plumbing,
// which only knows about a single description string, doesn't need to change.
class _DescriptionLinesEditor extends StatefulWidget {
  final TextEditingController controller;
  final String label;

  const _DescriptionLinesEditor({
    required this.controller,
    required this.label,
  });

  @override
  State<_DescriptionLinesEditor> createState() =>
      _DescriptionLinesEditorState();
}

class _DescriptionLinesEditorState extends State<_DescriptionLinesEditor> {
  late List<TextEditingController> _lineCtrls;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    _lineCtrls = _split(widget.controller.text);
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    for (final c in _lineCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  List<TextEditingController> _split(String text) {
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    return (lines.isEmpty ? [''] : lines)
        .map((l) => TextEditingController(text: l))
        .toList();
  }

  // Picks up external rewrites of the underlying description (e.g. the user
  // reassigns a different scanned box to this cell) that didn't originate
  // from this editor's own rows.
  void _onControllerChanged() {
    if (_syncing) return;
    final joined = _lineCtrls.map((c) => c.text.trim()).join('\n');
    if (joined == widget.controller.text.trim()) return;
    for (final c in _lineCtrls) {
      c.dispose();
    }
    setState(() => _lineCtrls = _split(widget.controller.text));
  }

  void _syncBack() {
    _syncing = true;
    widget.controller.text = _lineCtrls
        .map((c) => c.text.trim())
        .where((t) => t.isNotEmpty)
        .join('\n');
    _syncing = false;
  }

  void _addLine() {
    setState(() => _lineCtrls.add(TextEditingController()));
  }

  void _removeLine(int index) {
    setState(() {
      _lineCtrls.removeAt(index).dispose();
      if (_lineCtrls.isEmpty) _lineCtrls.add(TextEditingController());
    });
    _syncBack();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 6),
          child: Row(
            children: [
              const Icon(
                Icons.notes_rounded,
                size: 15,
                color: AppColors.purple,
              ),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        for (int i = 0; i < _lineCtrls.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _lineCtrls[i],
                    textAlign: TextAlign.start,
                    onChanged: (_) => _syncBack(),
                    decoration: InputDecoration(
                      hintText: localizedText(
                        ar: 'مثال: 38-1781 P 350 KM',
                        en: 'e.g. 38-1781 P 350 KM',
                      ),
                      isDense: true,
                      filled: true,
                      fillColor: AppColors.inputBg,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _removeLine(i),
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: AppColors.textHint,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        TextButton.icon(
          onPressed: _addLine,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            foregroundColor: AppColors.purple,
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: const Icon(Icons.add_rounded, size: 16),
          label: Text(
            localizedText(ar: 'إضافة سطر', en: 'Add line'),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _BoxPickerSheet extends StatelessWidget {
  final List<PedigreeBox> boxes;
  final String path;
  final Map<String, PedigreeBox> pathToBox;

  const _BoxPickerSheet({
    required this.boxes,
    required this.path,
    required this.pathToBox,
  });

  @override
  Widget build(BuildContext context) {
    final selectedBox = pathToBox[path];
    return FractionallySizedBox(
      heightFactor: 0.85,
      child: SafeArea(
        child: Column(
          children: [
            const _SheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  localizedText(
                    ar: 'اختر مربعاً لـ ${PedigreeNode.positionLabel(path)}',
                    en: 'Choose a box for ${PedigreeNode.positionLabel(path)}',
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            if (selectedBox != null)
              ListTile(
                leading: const Icon(
                  Icons.link_off_rounded,
                  color: AppColors.error,
                ),
                title: Text(
                  localizedText(
                    ar: 'إلغاء الربط مع الاحتفاظ بالنص',
                    en: 'Unlink box and keep entered text',
                  ),
                ),
                onTap: () => Navigator.pop(context, -1),
              ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: boxes.length,
                itemBuilder: (context, index) {
                  final box = boxes[index];
                  final mappedPath = _mappedPath(box, pathToBox);
                  final selected = selectedBox?.index == box.index;
                  return ListTile(
                    selected: selected,
                    selectedTileColor: AppColors.purpleLight,
                    leading: _BoxIdBadge(boxId: box.boxId),
                    title: Text(
                      box.lines.isEmpty
                          ? localizedText(
                              ar: 'لم يتم استخراج نص',
                              en: 'No text extracted',
                            )
                          : box.lines.take(2).join(' / '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: mappedPath == null
                        ? Text(localizedText(ar: 'غير مربوط', en: 'Unmapped'))
                        : Text(
                            localizedText(
                              ar: 'مربوط بـ ${PedigreeNode.positionLabel(mappedPath)}',
                              en: 'Mapped to ${PedigreeNode.positionLabel(mappedPath)}',
                            ),
                          ),
                    trailing: selected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.purple,
                          )
                        : null,
                    onTap: () => Navigator.pop(context, box.index),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String? _mappedPath(
    PedigreeBox box,
    Map<String, PedigreeBox> pathToBox,
  ) {
    for (final entry in pathToBox.entries) {
      if (entry.value.index == box.index) return entry.key;
    }
    return null;
  }
}

class _PathPickerSheet extends StatelessWidget {
  final PedigreeBox box;
  final List<String> paths;
  final Map<String, PedigreeBox> pathToBox;
  final bool canAddGeneration;

  const _PathPickerSheet({
    required this.box,
    required this.paths,
    required this.pathToBox,
    required this.canAddGeneration,
  });

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.85,
      child: SafeArea(
        child: Column(
          children: [
            const _SheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Row(
                children: [
                  _BoxIdBadge(boxId: box.boxId),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      localizedText(
                        ar: 'اختر موضعاً لهذا المربع',
                        en: 'Choose a position for this box',
                      ),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: paths.length,
                itemBuilder: (context, index) {
                  final path = paths[index];
                  final currentBox = pathToBox[path];
                  return ListTile(
                    title: Text(PedigreeNode.positionLabel(path)),
                    subtitle: currentBox == null
                        ? Text(localizedText(ar: 'فارغ', en: 'Empty'))
                        : Text(
                            localizedText(
                              ar: 'المربع الحالي ${currentBox.boxId}',
                              en: 'Currently ${currentBox.boxId}',
                            ),
                          ),
                    trailing: currentBox == null
                        ? null
                        : const Icon(Icons.swap_horiz_rounded),
                    onTap: () => Navigator.pop(context, path),
                  );
                },
              ),
            ),
            if (canAddGeneration)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(
                      context,
                      _PedigreeReviewEditorPageState._addGenerationPickerValue,
                    ),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(
                      localizedText(
                        ar: 'إضافة جيل آخر',
                        en: 'Add another generation',
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _BoxIdBadge extends StatelessWidget {
  final String boxId;

  const _BoxIdBadge({required this.boxId});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 42),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.purpleLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        boxId,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.purple,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}

// ── Continue bar ──────────────────────────────────────────────────────────────

class _ContinueBar extends StatelessWidget {
  final bool busy;
  final VoidCallback? onPressed;

  const _ContinueBar({required this.busy, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.purple,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  localizedText(ar: 'متابعة', en: 'Continue'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }
}

// ── Drag divider ──────────────────────────────────────────────────────────────

class _DragDivider extends StatelessWidget {
  final bool horizontal;
  final ValueChanged<double> onDrag;

  const _DragDivider({required this.horizontal, required this.onDrag});

  @override
  Widget build(BuildContext context) {
    final handle = Container(
      alignment: Alignment.center,
      color: AppColors.pageBackground,
      child: Container(
        width: horizontal ? 44 : 4,
        height: horizontal ? 4 : 44,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
    return MouseRegion(
      cursor: horizontal
          ? SystemMouseCursors.resizeRow
          : SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        onVerticalDragUpdate: horizontal ? (d) => onDrag(d.delta.dy) : null,
        onHorizontalDragUpdate: horizontal ? null : (d) => onDrag(d.delta.dx),
        child: SizedBox(
          width: horizontal ? double.infinity : 16,
          height: horizontal ? 16 : double.infinity,
          child: handle,
        ),
      ),
    );
  }
}

// ── Gender + bird-status bottom sheet ───────────────────────────────────────

class _FinalizeSheet extends StatefulWidget {
  const _FinalizeSheet();

  @override
  State<_FinalizeSheet> createState() => _FinalizeSheetState();
}

class _FinalizeSheetState extends State<_FinalizeSheet> {
  String _sex = 'unknown';
  String _status = 'stock';
  final _salePriceCtrl = TextEditingController();
  final _buyerNameCtrl = TextEditingController();
  final _buyerPhoneCtrl = TextEditingController();
  final _pointNameCtrl = TextEditingController();

  bool get _isSold => _status == 'sold';
  bool get _isOlr => _status == 'active_olr' || _status == 'lost_olr';

  @override
  void dispose() {
    _salePriceCtrl.dispose();
    _buyerNameCtrl.dispose();
    _buyerPhoneCtrl.dispose();
    _pointNameCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final l = AppLocalizations.of(context);
    if (_isSold &&
        (_salePriceCtrl.text.trim().isEmpty ||
            _buyerNameCtrl.text.trim().isEmpty ||
            _buyerPhoneCtrl.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.pedigreeSoldFieldsRequiredError),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_isOlr && _pointNameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.pedigreeOlrPointNameRequiredError),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    Navigator.pop(context, {
      'sex': _sex,
      'status': _status,
      if (_isSold) 'salePrice': _salePriceCtrl.text.trim(),
      if (_isSold) 'buyerName': _buyerNameCtrl.text.trim(),
      if (_isSold) 'buyerPhone': _buyerPhoneCtrl.text.trim(),
      if (_isOlr) 'pointName': _pointNameCtrl.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                localizedText(
                  ar: 'آخر خطوة قبل الحفظ',
                  en: 'Last step before saving',
                ),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                localizedText(ar: 'اختر جنس الطائر', en: 'Select Bird Gender'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                localizedText(
                  ar: 'للطائر الذي تفحصه فقط — لا يمكن للمسح الذكي اكتشاف الجنس. أجناس الأجداد تُحدَّد تلقائياً من موضعهم في الشجرة (الأب دائماً ذكر، الأم دائماً أنثى).',
                  en:
                      "For this scanned bird only — OCR can't detect gender. "
                      "Ancestors keep their gender inferred from their tree "
                      "position (a father slot is always male, a mother slot "
                      "always female).",
                ),
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              _GenderOption(
                label: localizedText(ar: 'ذكر', en: 'Male'),
                icon: Icons.male_rounded,
                iconColor: AppColors.blue,
                value: 'male',
                groupValue: _sex,
                onChanged: (v) => setState(() => _sex = v),
              ),
              _GenderOption(
                label: localizedText(ar: 'أنثى', en: 'Female'),
                icon: Icons.female_rounded,
                iconColor: AppColors.purple,
                value: 'female',
                groupValue: _sex,
                onChanged: (v) => setState(() => _sex = v),
              ),
              _GenderOption(
                label: localizedText(ar: 'غير محدد', en: 'Unknown'),
                icon: Icons.help_outline_rounded,
                iconColor: AppColors.textSecondary,
                value: 'unknown',
                groupValue: _sex,
                onChanged: (v) => setState(() => _sex = v),
              ),
              const SizedBox(height: 20),
              Text(
                l.pedigreeStatusLabel,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                localizedText(
                  ar: 'ما هي حالة هذا الطائر الآن؟ اختيار "مباع" أو حالات OLR يضيف حقولاً مطلوبة إضافية أدناه.',
                  en:
                      'What state is this bird in right now? Picking "Sold" '
                      'or an OLR status adds required fields below.',
                ),
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              _StatusDropdown(
                value: _status,
                onChanged: (v) => setState(() => _status = v),
              ),
              if (_isSold) ...[
                const SizedBox(height: 14),
                _InfoNote(
                  icon: Icons.sell_rounded,
                  text: localizedText(
                    ar: 'حددت أن هذا الطائر مباع — بيانات البيع مطلوبة.',
                    en: 'You marked this bird as sold — sale details are required.',
                  ),
                ),
                const SizedBox(height: 10),
                _SheetTextField(
                  controller: _salePriceCtrl,
                  label: l.pedigreeSalePriceLabel,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                _SheetTextField(
                  controller: _buyerNameCtrl,
                  label: l.pedigreeBuyerNameLabel,
                ),
                const SizedBox(height: 12),
                _SheetTextField(
                  controller: _buyerPhoneCtrl,
                  label: l.pedigreeBuyerPhoneLabel,
                  hint: l.pedigreeBuyerPhoneHint,
                  keyboardType: TextInputType.phone,
                ),
              ],
              if (_isOlr) ...[
                const SizedBox(height: 14),
                _InfoNote(
                  icon: Icons.flag_rounded,
                  text: localizedText(
                    ar: 'حددت حالة OLR — اسم النقطة/المحطة مطلوب.',
                    en: 'You marked this bird as OLR — the point/station name is required.',
                  ),
                ),
                const SizedBox(height: 10),
                _SheetTextField(
                  controller: _pointNameCtrl,
                  label: l.pedigreePointNameLabel,
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.purple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    localizedText(ar: 'حفظ شهادة النسب', en: 'Save Pedigree'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusDropdown extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _StatusDropdown({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppColors.inputBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
      items: [
        for (final o in PedigreeRef.statuses)
          DropdownMenuItem(value: o.value, child: Text(o.label)),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}

class _SheetTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final TextInputType? keyboardType;

  const _SheetTextField({
    required this.controller,
    required this.label,
    this.hint,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textAlign: TextAlign.start,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint ?? label,
        isDense: true,
        filled: true,
        fillColor: AppColors.inputBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _GenderOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color iconColor;
  final String value;
  final String groupValue;
  final ValueChanged<String> onChanged;

  const _GenderOption({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    return InkWell(
      onTap: () => onChanged(value),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? AppColors.purple : AppColors.textSecondary,
              size: 22,
            ),
            const SizedBox(width: 12),
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoNote extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoNote({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.purpleLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.purple),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.35,
                color: AppColors.purple,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
