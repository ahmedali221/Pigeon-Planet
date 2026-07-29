import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/widgets/file_source_sheet.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/pedigree_document_model.dart';
import '../../model/pedigree_review_node.dart';
import '../../model/pedigree_tree_model.dart';
import '../../viewmodel/pedigree_box_mapper.dart';
import '../../viewmodel/pedigree_tree_cubit.dart';
import '../../viewmodel/pedigrees_bloc.dart';
import '../../viewmodel/pedigrees_event.dart';
import '../../viewmodel/pedigrees_state.dart';
import 'pedigree_tree_page.dart';
import '../../../../l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// Split-screen review editor: the original certificate (zoomable, with box
/// overlays) beside an editable pedigree laid out in the same order. Tapping a
/// box highlights its field and vice-versa. Ends with a gender bottom sheet,
/// then saves the whole tree in one call.
class PedigreeReviewEditorPage extends StatefulWidget {
  final PedigreeDocumentModel document;

  const PedigreeReviewEditorPage({super.key, required this.document});

  @override
  State<PedigreeReviewEditorPage> createState() =>
      _PedigreeReviewEditorPageState();
}

class _PedigreeReviewEditorPageState extends State<PedigreeReviewEditorPage> {
  late final List<PedigreeBox> _boxes;
  late final Map<String, PedigreeBox> _pathToBox;
  late final Map<int, String> _boxIndexToPath;
  late final int _maxGen;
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
    _boxIndexToPath = {
      for (final entry in _pathToBox.entries) entry.value.index: entry.key,
    };
    _maxGen = _boxes.isEmpty
        ? 1
        : PedigreeBoxMapper.maxAssignedGeneration(_pathToBox);

    _cells = {};
    for (int gen = 0; gen <= _maxGen; gen++) {
      for (final path in PedigreeNode.positionsForGeneration(gen)) {
        final box = _pathToBox[path];
        _cells[path] = _CellState(
          path: path,
          box: box,
          onChanged: () => setState(() {}),
        );
      }
    }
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
    final sex = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _GenderSheet(),
    );
    if (sex == null || !mounted) return;
    await _save(sex);
  }

  Future<void> _save(String subjectSex) async {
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
          // The subject's gender was chosen in the bottom sheet.
          sex: cell.path.isEmpty ? subjectSex : null,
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
        final isWide = constraints.maxWidth >= 600;
        final imagePanel = _ImagePanel(
          imageUrl: widget.document.previewUrl ?? widget.document.fileUrl,
          boxes: _boxes,
          boxIndexToPath: _boxIndexToPath,
          selectedPath: _selectedPath,
          onBoxTapped: _select,
        );
        final gridPanel = _GridPanel(
          cells: _cells,
          maxGen: _maxGen,
          selectedPath: _selectedPath,
          onCellTapped: _select,
          onPickPhoto: _pickPhoto,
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
              Expanded(child: gridPanel),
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
            Expanded(child: gridPanel),
          ],
        );
      },
    );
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
  final PedigreeBox? box;
  final TextEditingController ringCtrl;
  final TextEditingController nameCtrl;
  final TextEditingController descCtrl;
  final FocusNode ringFocus = FocusNode();
  final FocusNode nameFocus = FocusNode();
  final FocusNode descFocus = FocusNode();
  String? localPhotoPath;
  bool dirty = false;

  final String _initialRing;
  final String _initialName;
  final String _initialDesc;

  _CellState({
    required this.path,
    required this.box,
    required VoidCallback onChanged,
  }) : _initialRing = box?.ringGuess ?? '',
       _initialName = box?.nameGuess ?? '',
       _initialDesc = box?.descriptionGuess ?? '',
       ringCtrl = TextEditingController(text: box?.ringGuess ?? ''),
       nameCtrl = TextEditingController(text: box?.nameGuess ?? ''),
       descCtrl = TextEditingController(text: box?.descriptionGuess ?? '') {
    void listen() {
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

  void dispose() {
    ringCtrl.dispose();
    nameCtrl.dispose();
    descCtrl.dispose();
    ringFocus.dispose();
    nameFocus.dispose();
    descFocus.dispose();
  }
}

// ── Image panel (zoomable + box overlays) ─────────────────────────────────────

class _ImagePanel extends StatefulWidget {
  final String? imageUrl;
  final List<PedigreeBox> boxes;
  final Map<int, String> boxIndexToPath;
  final String? selectedPath;
  final ValueChanged<String?> onBoxTapped;

  const _ImagePanel({
    required this.imageUrl,
    required this.boxes,
    required this.boxIndexToPath,
    required this.selectedPath,
    required this.onBoxTapped,
  });

  @override
  State<_ImagePanel> createState() => _ImagePanelState();
}

class _ImagePanelState extends State<_ImagePanel> {
  final TransformationController _controller = TransformationController();
  Future<double>? _aspectFuture;
  TapDownDetails? _lastTap;

  @override
  void initState() {
    super.initState();
    if (widget.imageUrl != null) {
      _aspectFuture = _resolveAspect(widget.imageUrl!);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<double> _resolveAspect(String url) async {
    final image = NetworkImage(url);
    final stream = image.resolve(const ImageConfiguration());
    final completer = Completer<double>();
    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        if (!completer.isCompleted) {
          completer.complete(info.image.width / info.image.height);
        }
        stream.removeListener(listener);
      },
      onError: (error, _) {
        if (!completer.isCompleted) completer.complete(1.0);
        stream.removeListener(listener);
      },
    );
    stream.addListener(listener);
    return completer.future;
  }

  void _handleDoubleTap() {
    if (_controller.value.isIdentity()) {
      final position = _lastTap?.localPosition ?? Offset.zero;
      final scaled = Matrix4.identity()
        ..translateByDouble(-position.dx * 1.5, -position.dy * 1.5, 0, 1)
        ..scaleByDouble(2.5, 2.5, 2.5, 1);
      _controller.value = scaled;
    } else {
      _controller.value = Matrix4.identity();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.imageUrl == null) {
      return Container(
        color: Colors.black12,
        child: const Center(child: Icon(Icons.image_not_supported_outlined)),
      );
    }
    return Container(
      color: Colors.black,
      child: FutureBuilder<double>(
        future: _aspectFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }
          final aspect = snapshot.data!;
          return GestureDetector(
            onDoubleTapDown: (d) => _lastTap = d,
            onDoubleTap: _handleDoubleTap,
            child: InteractiveViewer(
              transformationController: _controller,
              minScale: 1,
              maxScale: 5,
              child: Center(
                child: AspectRatio(
                  aspectRatio: aspect,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      final h = constraints.maxHeight;
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(widget.imageUrl!, fit: BoxFit.fill),
                          for (final box in widget.boxes)
                            _BoxOverlay(
                              box: box,
                              width: w,
                              height: h,
                              selected:
                                  widget.boxIndexToPath[box.index] != null &&
                                  widget.boxIndexToPath[box.index] ==
                                      widget.selectedPath,
                              hasPath:
                                  widget.boxIndexToPath[box.index] != null,
                              onTap: () => widget.onBoxTapped(
                                widget.boxIndexToPath[box.index],
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BoxOverlay extends StatelessWidget {
  final PedigreeBox box;
  final double width;
  final double height;
  final bool selected;
  final bool hasPath;
  final VoidCallback onTap;

  const _BoxOverlay({
    required this.box,
    required this.width,
    required this.height,
    required this.selected,
    required this.hasPath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? AppColors.purple
        : hasPath
        ? AppColors.primary
        : Colors.white54;
    return Positioned(
      left: box.x0 * width,
      top: box.y0 * height,
      width: (box.x1 - box.x0) * width,
      height: (box.y1 - box.y0) * height,
      child: GestureDetector(
        onTap: hasPath ? onTap : null,
        child: Container(
          decoration: BoxDecoration(
            color: selected
                ? AppColors.purple.withValues(alpha: 0.25)
                : Colors.transparent,
            border: Border.all(color: color, width: selected ? 2.5 : 1.5),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}

// ── Grid panel (editable, certificate order) ──────────────────────────────────

class _GridPanel extends StatelessWidget {
  final Map<String, _CellState> cells;
  final int maxGen;
  final String? selectedPath;
  final ValueChanged<String?> onCellTapped;
  final ValueChanged<_CellState> onPickPhoto;

  const _GridPanel({
    required this.cells,
    required this.maxGen,
    required this.selectedPath,
    required this.onCellTapped,
    required this.onPickPhoto,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int gen = 0; gen <= maxGen; gen++)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: SizedBox(
                width: 230,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        PedigreeNode.generationName(gen),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    for (final path in PedigreeNode.positionsForGeneration(gen))
                      _CellCard(
                        cell: cells[path]!,
                        selected: selectedPath == path,
                        onTap: () => onCellTapped(path),
                        onPickPhoto: () => onPickPhoto(cells[path]!),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CellCard extends StatelessWidget {
  final _CellState cell;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onPickPhoto;

  const _CellCard({
    required this.cell,
    required this.selected,
    required this.onTap,
    required this.onPickPhoto,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hasPhoto = cell.localPhotoPath != null;
    final borderColor = selected
        ? AppColors.purple
        : cell.dirty
        ? AppColors.success
        : AppColors.border;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cell.dirty ? AppColors.success.withValues(alpha: 0.06) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: borderColor,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    PedigreeNode.positionLabel(cell.path),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                InkWell(
                  onTap: onPickPhoto,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 32,
                    height: 32,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: AppColors.purpleLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: hasPhoto
                        ? Image.file(File(cell.localPhotoPath!), fit: BoxFit.cover)
                        : const Icon(
                            Icons.add_a_photo_outlined,
                            size: 16,
                            color: AppColors.purple,
                          ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _CellField(
              controller: cell.ringCtrl,
              focusNode: cell.ringFocus,
              nextFocus: cell.nameFocus,
              hint: l.rqmAlhlqa,
            ),
            const SizedBox(height: 8),
            _CellField(
              controller: cell.nameCtrl,
              focusNode: cell.nameFocus,
              nextFocus: cell.descFocus,
              hint: l.no96,
            ),
            const SizedBox(height: 8),
            _CellField(
              controller: cell.descCtrl,
              focusNode: cell.descFocus,
              hint: l.description,
            ),
          ],
        ),
      ),
    );
  }
}

class _CellField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final FocusNode? nextFocus;
  final String hint;

  const _CellField({
    required this.controller,
    required this.focusNode,
    required this.hint,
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
        hintText: hint,
        isDense: true,
        filled: true,
        fillColor: AppColors.inputBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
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
        onVerticalDragUpdate: horizontal
            ? (d) => onDrag(d.delta.dy)
            : null,
        onHorizontalDragUpdate: horizontal
            ? null
            : (d) => onDrag(d.delta.dx),
        child: SizedBox(
          width: horizontal ? double.infinity : 16,
          height: horizontal ? 16 : double.infinity,
          child: handle,
        ),
      ),
    );
  }
}

// ── Gender bottom sheet ───────────────────────────────────────────────────────

class _GenderSheet extends StatefulWidget {
  const _GenderSheet();

  @override
  State<_GenderSheet> createState() => _GenderSheetState();
}

class _GenderSheetState extends State<_GenderSheet> {
  String _sex = 'unknown';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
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
              localizedText(ar: 'اختر جنس الطائر', en: 'Select Bird Gender'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            _GenderOption(
              label: localizedText(ar: 'ذكر', en: 'Male'),
              value: 'male',
              groupValue: _sex,
              onChanged: (v) => setState(() => _sex = v),
            ),
            _GenderOption(
              label: localizedText(ar: 'أنثى', en: 'Female'),
              value: 'female',
              groupValue: _sex,
              onChanged: (v) => setState(() => _sex = v),
            ),
            _GenderOption(
              label: localizedText(ar: 'غير محدد', en: 'Unknown'),
              value: 'unknown',
              groupValue: _sex,
              onChanged: (v) => setState(() => _sex = v),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, _sex),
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
            // Referenced so the unused-import analyzer stays quiet if l is only
            // needed conditionally in future; keeps localisation handy.
            const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}

class _GenderOption extends StatelessWidget {
  final String label;
  final String value;
  final String groupValue;
  final ValueChanged<String> onChanged;

  const _GenderOption({
    required this.label,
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
