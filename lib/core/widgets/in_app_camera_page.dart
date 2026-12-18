import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../locale/localized_text.dart';
import '../utils/image_darkness.dart';
import '../services/permission_service.dart';

/// Takes a photo with an in-app camera preview instead of handing off to the
/// device's camera app.
///
/// `ImagePicker.pickImage(source: ImageSource.camera)` sends the app to the
/// background while the system camera is open; on low-RAM phones Android
/// kills the backgrounded app ("kill background"), so after the shot the user
/// lands on a blank screen and the app cold-restarts with the photo lost.
/// Staying in-process avoids that entirely. Falls back to the system camera
/// only when no camera can be opened in-app.
Future<XFile?> captureFromCamera(BuildContext context) async {
  final granted = await PermissionService.ensureCameraPermission(context);
  if (!granted || !context.mounted) return null;

  List<CameraDescription> cameras;
  try {
    cameras = await availableCameras();
  } catch (_) {
    cameras = const [];
  }
  if (!context.mounted) return null;

  if (cameras.isEmpty) {
    return ImagePicker().pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
      maxWidth: 1920,
      maxHeight: 1920,
    );
  }

  return Navigator.of(context, rootNavigator: true).push<XFile>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => InAppCameraPage(cameras: cameras),
    ),
  );
}

class InAppCameraPage extends StatefulWidget {
  final List<CameraDescription> cameras;

  const InAppCameraPage({super.key, required this.cameras});

  @override
  State<InAppCameraPage> createState() => _InAppCameraPageState();
}

class _InAppCameraPageState extends State<InAppCameraPage>
    with WidgetsBindingObserver {
  CameraController? _controller;
  int _cameraIndex = 0;
  bool _capturing = false;
  XFile? _captured;
  bool _capturedIsBlack = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final backIndex = widget.cameras.indexWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
    );
    _cameraIndex = backIndex >= 0 ? backIndex : 0;
    _initController();
  }

  Future<void> _initController() async {
    final old = _controller;
    _controller = null;
    if (mounted) setState(() {});
    await old?.dispose();

    final controller = CameraController(
      widget.cameras[_cameraIndex],
      // ~1080p is plenty for a receipt and keeps memory + upload size low.
      ResolutionPreset.veryHigh,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    try {
      await controller.initialize();
    } catch (_) {
      await controller.dispose();
      if (mounted) {
        setState(
          () => _error = localizedText(
            ar: 'تعذر فتح الكاميرا',
            en: 'Could not open the camera',
          ),
        );
      }
      return;
    }
    if (!mounted) {
      await controller.dispose();
      return;
    }
    setState(() {
      _controller = controller;
      _error = null;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      _controller = null;
      controller.dispose();
      if (mounted) setState(() {});
    } else if (state == AppLifecycleState.resumed && _captured == null) {
      _initController();
    }
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || _capturing) return;
    setState(() => _capturing = true);
    try {
      final file = await controller.takePicture();
      final black = await isNearlyBlackImage(await file.readAsBytes());
      if (mounted) {
        setState(() {
          _captured = file;
          _capturedIsBlack = black;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = localizedText(
            ar: 'تعذر التقاط الصورة، حاول مرة أخرى',
            en: 'Could not take the photo, try again',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  void _switchCamera() {
    if (widget.cameras.length < 2) return;
    _cameraIndex = (_cameraIndex + 1) % widget.cameras.length;
    _initController();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(child: Center(child: _buildPreview())),
            _captured == null ? _buildShutterBar() : _buildReviewBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview() {
    if (_captured != null) {
      return Image.file(File(_captured!.path), fit: BoxFit.contain);
    }
    if (_error != null) {
      return Text(
        _error!,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        textAlign: TextAlign.center,
      );
    }
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const CircularProgressIndicator(color: Colors.white);
    }
    return CameraPreview(controller);
  }

  Widget _buildShutterBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          const SizedBox(width: 48),
          GestureDetector(
            onTap: _capture,
            child: Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _capturing ? Colors.white38 : Colors.white,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 48,
            child: widget.cameras.length > 1
                ? IconButton(
                    icon: const Icon(
                      Icons.cameraswitch_rounded,
                      color: Colors.white,
                    ),
                    onPressed: _switchCamera,
                  )
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildReviewBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_capturedIsBlack) ...[
            Text(
              localizedText(
                ar: 'الصورة تبدو سوداء. تأكد أن العدسة غير مغطاة وأن الإضاءة كافية، ثم أعد الالتقاط.',
                en: 'The photo looks black. Make sure the lens is uncovered and there is enough light, then retake.',
              ),
              style: const TextStyle(color: Colors.amber, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _captured = null;
                      _capturedIsBlack = false;
                    });
                    if (_controller == null) _initController();
                  },
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(localizedText(ar: 'إعادة', en: 'Retake')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white54),
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pop(_captured),
                  icon: const Icon(Icons.check_rounded),
                  label: Text(
                    localizedText(ar: 'استخدام الصورة', en: 'Use photo'),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
