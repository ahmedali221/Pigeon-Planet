import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../viewmodel/pedigree_box_mapper.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

/// Zoomable (pinch, double-tap, +/- buttons) preview of a pedigree
/// certificate image or rasterized PDF page, with optional OCR box overlays.
/// Shared by the review editor (tappable overlays) and the plain document
/// detail page (no overlays) so both get the same zoom experience.
class PedigreeCertificateViewer extends StatefulWidget {
  final String? imageUrl;
  final bool isPdf;
  final List<PedigreeBox> boxes;
  final Map<int, String> boxIndexToPath;
  final String? selectedPath;
  final ValueChanged<PedigreeBox>? onBoxTapped;

  const PedigreeCertificateViewer({
    super.key,
    required this.imageUrl,
    required this.isPdf,
    this.boxes = const [],
    this.boxIndexToPath = const {},
    this.selectedPath,
    this.onBoxTapped,
  });

  @override
  State<PedigreeCertificateViewer> createState() =>
      _PedigreeCertificateViewerState();
}

class _PedigreeCertificateViewerState
    extends State<PedigreeCertificateViewer> {
  static const double _minScale = 1;
  static const double _maxScale = 8;

  final TransformationController _controller = TransformationController();
  final GlobalKey _viewerKey = GlobalKey();
  Future<double>? _aspectFuture;
  TapDownDetails? _lastTap;
  double _scale = _minScale;
  bool _isTransformed = false;
  bool _showBoxes = true;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleTransformationChanged);
    if (widget.imageUrl != null) {
      _aspectFuture = _resolveAspect(widget.imageUrl!);
    }
  }

  @override
  void didUpdateWidget(covariant PedigreeCertificateViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl == widget.imageUrl) return;
    _controller.value = Matrix4.identity();
    _aspectFuture = widget.imageUrl == null
        ? null
        : _resolveAspect(widget.imageUrl!);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTransformationChanged);
    _controller.dispose();
    super.dispose();
  }

  void _handleTransformationChanged() {
    final nextScale = _controller.value.getMaxScaleOnAxis();
    final nextIsTransformed = !_controller.value.isIdentity();
    if (((nextScale - _scale).abs() < 0.01 &&
            nextIsTransformed == _isTransformed) ||
        !mounted) {
      return;
    }
    setState(() {
      _scale = nextScale;
      _isTransformed = nextIsTransformed;
    });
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
        if (!completer.isCompleted) completer.completeError(error);
        stream.removeListener(listener);
      },
    );
    stream.addListener(listener);
    return completer.future;
  }

  Future<void> _retryPreview() async {
    final url = widget.imageUrl;
    if (url == null) return;
    await NetworkImage(url).evict();
    if (!mounted) return;
    final next = _resolveAspect(url);
    setState(() => _aspectFuture = next);
  }

  void _resetZoom() {
    _controller.value = Matrix4.identity();
  }

  void _changeZoom(double amount) {
    _zoomTo((_scale + amount).clamp(_minScale, _maxScale).toDouble());
  }

  void _zoomTo(double targetScale, {Offset? focalPoint}) {
    if (targetScale <= _minScale) {
      _resetZoom();
      return;
    }

    final renderBox =
        _viewerKey.currentContext?.findRenderObject() as RenderBox?;
    final viewportPoint =
        focalPoint ?? renderBox?.size.center(Offset.zero) ?? Offset.zero;
    final scenePoint = _controller.toScene(viewportPoint);
    _controller.value = Matrix4.identity()
      ..translateByDouble(viewportPoint.dx, viewportPoint.dy, 0, 1)
      ..scaleByDouble(targetScale, targetScale, targetScale, 1)
      ..translateByDouble(-scenePoint.dx, -scenePoint.dy, 0, 1);
  }

  void _handleDoubleTap() {
    if (_scale <= _minScale + 0.01) {
      _zoomTo(2.5, focalPoint: _lastTap?.localPosition);
    } else {
      _resetZoom();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.imageUrl == null) {
      return _PreviewMessage(
        icon: Icons.image_not_supported_outlined,
        title: localizedText(
          ar: 'لا تتوفر معاينة للشهادة',
          en: 'No certificate preview available',
        ),
      );
    }
    return Container(
      color: const Color(0xFFF1F3F7),
      child: FutureBuilder<double>(
        future: _aspectFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _PreviewMessage(
              icon: Icons.broken_image_outlined,
              title: localizedText(
                ar: 'تعذر تحميل صورة الشهادة',
                en: 'Could not load certificate preview',
              ),
              actionLabel: localizedText(ar: 'إعادة المحاولة', en: 'Retry'),
              onAction: _retryPreview,
            );
          }
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.purple),
            );
          }
          final aspect = snapshot.data!;
          return Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                onDoubleTapDown: (details) => _lastTap = details,
                onDoubleTap: _handleDoubleTap,
                child: InteractiveViewer(
                  key: _viewerKey,
                  transformationController: _controller,
                  minScale: _minScale,
                  maxScale: _maxScale,
                  boundaryMargin: const EdgeInsets.all(48),
                  clipBehavior: Clip.hardEdge,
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
                              Image.network(
                                widget.imageUrl!,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.medium,
                              ),
                              if (_showBoxes)
                                for (final box in widget.boxes)
                                  _BoxOverlay(
                                    box: box,
                                    width: w,
                                    height: h,
                                    selected:
                                        widget.boxIndexToPath[box.index] !=
                                            null &&
                                        widget.boxIndexToPath[box.index] ==
                                            widget.selectedPath,
                                    hasPath:
                                        widget.boxIndexToPath[box.index] !=
                                        null,
                                    onTap: widget.onBoxTapped == null
                                        ? null
                                        : () => widget.onBoxTapped!(box),
                                  ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: 12,
                start: 12,
                child: _PreviewTypeBadge(isPdf: widget.isPdf),
              ),
              PositionedDirectional(
                end: 12,
                bottom: 12,
                child: _PreviewZoomControls(
                  scale: _scale,
                  boxesVisible: _showBoxes,
                  onToggleBoxes: widget.boxes.isEmpty
                      ? null
                      : () => setState(() => _showBoxes = !_showBoxes),
                  onZoomOut: _scale <= _minScale + 0.01
                      ? null
                      : () => _changeZoom(-0.5),
                  onReset: _isTransformed ? _resetZoom : null,
                  onZoomIn: _scale >= _maxScale - 0.01
                      ? null
                      : () => _changeZoom(0.5),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PreviewTypeBadge extends StatelessWidget {
  final bool isPdf;

  const _PreviewTypeBadge({required this.isPdf});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPdf ? Icons.picture_as_pdf_rounded : Icons.image_outlined,
            size: 17,
            color: isPdf ? AppColors.error : AppColors.purple,
          ),
          const SizedBox(width: 6),
          Text(
            isPdf
                ? localizedText(
                    ar: 'معاينة PDF — الصفحة 1',
                    en: 'PDF preview — page 1',
                  )
                : localizedText(ar: 'معاينة الصورة', en: 'Image preview'),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewZoomControls extends StatelessWidget {
  final double scale;
  final bool boxesVisible;
  final VoidCallback? onToggleBoxes;
  final VoidCallback? onZoomOut;
  final VoidCallback? onReset;
  final VoidCallback? onZoomIn;

  const _PreviewZoomControls({
    required this.scale,
    required this.boxesVisible,
    required this.onToggleBoxes,
    required this.onZoomOut,
    required this.onReset,
    required this.onZoomIn,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.96),
      elevation: 3,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PreviewControlButton(
              tooltip: localizedText(ar: 'تصغير', en: 'Zoom out'),
              icon: Icons.remove_rounded,
              onPressed: onZoomOut,
            ),
            SizedBox(
              width: 48,
              child: Text(
                '${(scale * 100).round()}%',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            _PreviewControlButton(
              tooltip: localizedText(ar: 'تكبير', en: 'Zoom in'),
              icon: Icons.add_rounded,
              onPressed: onZoomIn,
            ),
            _PreviewControlButton(
              tooltip: localizedText(ar: 'إعادة ضبط العرض', en: 'Reset view'),
              icon: Icons.center_focus_strong_rounded,
              onPressed: onReset,
            ),
            _PreviewControlButton(
              tooltip: boxesVisible
                  ? localizedText(
                      ar: 'إخفاء المربعات',
                      en: 'Hide detected boxes',
                    )
                  : localizedText(
                      ar: 'إظهار المربعات',
                      en: 'Show detected boxes',
                    ),
              icon: boxesVisible
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              onPressed: onToggleBoxes,
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewControlButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  const _PreviewControlButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 19),
      color: AppColors.purple,
      disabledColor: AppColors.textHint,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 36, height: 36),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _PreviewMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _PreviewMessage({
    required this.icon,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: AppColors.textHint),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            if (onAction != null && actionLabel != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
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
  final VoidCallback? onTap;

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
        onTap: onTap,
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
