import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/locale/localized_text.dart';
import '../../../../core/services/permission_service.dart';
import '../../viewmodel/pigeon_id_bloc.dart';
import 'pigeon_id_preview_page.dart';

import '../../../../l10n/app_localizations.dart';

class ZajelScannerPage extends StatefulWidget {
  /// When provided, bypasses PigeonIdBloc — the scanner just records and
  /// returns the merged video path via [onVideoRecorded], then pops.
  final String? ringNumber;
  final void Function(String videoPath)? onVideoRecorded;

  const ZajelScannerPage({super.key, this.ringNumber, this.onVideoRecorded});

  @override
  State<ZajelScannerPage> createState() => _ZajelScannerPageState();
}

class _ZajelScannerPageState extends State<ZajelScannerPage> {
  List<_ScanStep> _steps = [];

  // Camera
  CameraController? _cameraController;
  bool _cameraReady = false;
  String? _cameraError;
  bool _permissionPermanentlyDenied = false;

  // Accelerometer (used only for the leveler visual aid, not for auto-capture)
  StreamSubscription<AccelerometerEvent>? _accelSub;
  double _tiltOffset = 0.5;

  // Scan state
  int _currentStep = 0;
  bool _isStable = false;
  bool _allDone = false;

  // Video recording
  bool _isRecording = false;
  bool _isChangingRecordingState = false;
  int _recordingElapsedSeconds = 0;
  Timer? _recordingTimer;
  final Map<int, String> _clipPaths = {};
  final ImagePicker _videoPicker = ImagePicker();
  String? _additionalVideoPath;
  bool _isPickingAdditionalVideo = false;

  // FFmpeg processing
  bool _isProcessing = false;
  bool _hasProcessedVideo = false;
  String? _processingError;

  @override
  void initState() {
    super.initState();
    _initCamera();
    _listenAccelerometer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_steps.isEmpty) {
      final l = AppLocalizations.of(context);
      _steps = [
        _ScanStep(label: l.no11, emoji: '🦢', hint: l.no12),
        _ScanStep(
          label: l.aljnahYmynYsar,
          emoji: '🪶',
          hint: l.afrdAljnahWqrbhMnAlkamyra,
        ),
        _ScanStep(label: l.alaynMakrw, emoji: '👁️', hint: l.no13),
        _ScanStep(
          label: l.rqmAldbla,
          emoji: '🔢',
          hint: l.takdMnWdwhArqamAldbla,
        ),
      ];
    }
  }

  Future<void> _initCamera() async {
    final cameraGranted = await PermissionService.requestCameraPermission();
    if (!cameraGranted) {
      final permanentlyDenied =
          await PermissionService.isCameraPermissionPermanentlyDenied();
      if (mounted) {
        setState(() {
          _cameraError = AppLocalizations.of(context).mtlwbIthnAlkamyra;
          _permissionPermanentlyDenied = permanentlyDenied;
        });
      }
      return;
    }
    final micGranted = await PermissionService.requestMicrophonePermission();
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() {
          _cameraError = AppLocalizations.of(context).no14;
          _permissionPermanentlyDenied = false;
        });
        return;
      }
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: micGranted,
      );
      await controller.initialize();
      if (!mounted) {
        controller.dispose();
        return;
      }
      _cameraController = controller;
      setState(() {
        _cameraReady = true;
        _cameraError = null;
        _permissionPermanentlyDenied = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _cameraError = AppLocalizations.of(context).tathrTshghylAlkamyra;
          _permissionPermanentlyDenied = false;
        });
      }
    }
  }

  Future<void> _retryPermission() async {
    if (_permissionPermanentlyDenied) {
      await PermissionService.openSettings();
      return;
    }
    await _initCamera();
  }

  void _listenAccelerometer() {
    _accelSub =
        accelerometerEventStream(
          samplingPeriod: SensorInterval.normalInterval,
        ).listen((event) {
          if (!mounted) return;
          final offset = ((event.x + 2.5) / 5.0).clamp(0.0, 1.0);
          final tilt = event.x.abs() + event.z.abs();
          final nowStable = tilt < 1.5;
          setState(() {
            _tiltOffset = offset;
            _isStable = nowStable;
          });
        });
  }

  /// Recording is entirely manual: the user starts and stops every phase.
  Future<void> _toggleCapture() async {
    if (!_cameraReady ||
        _allDone ||
        _isProcessing ||
        _isChangingRecordingState) {
      return;
    }

    _isChangingRecordingState = true;
    try {
      if (_isRecording) {
        await _stopVideoRecording();
      } else {
        await _startVideoRecording();
      }
    } finally {
      _isChangingRecordingState = false;
    }
  }

  Future<void> _startVideoRecording() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) {
      _resetForRetry();
      return;
    }
    setState(() {
      _isRecording = true;
      _recordingElapsedSeconds = 0;
    });
    try {
      await controller.startVideoRecording();
    } catch (_) {
      _resetForRetry();
      return;
    }
    if (!mounted) {
      try {
        await controller.stopVideoRecording();
      } catch (_) {}
      return;
    }
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _recordingElapsedSeconds++);
    });
  }

  Future<void> _stopVideoRecording() async {
    _recordingTimer?.cancel();
    _recordingTimer = null;
    final controller = _cameraController;
    if (controller == null || !controller.value.isRecordingVideo) {
      _resetForRetry();
      return;
    }
    try {
      final xFile = await controller.stopVideoRecording();
      if (!mounted) return;
      setState(() {
        // Recording a completed phase again replaces only that phase.
        _clipPaths[_currentStep] = xFile.path;
        _isRecording = false;
        _recordingElapsedSeconds = 0;
      });
    } catch (_) {
      _resetForRetry();
    }
  }

  void _safeStopRecording() async {
    try {
      await _cameraController?.stopVideoRecording();
    } catch (_) {}
  }

  void _resetForRetry() {
    if (!mounted) return;
    _recordingTimer?.cancel();
    _recordingTimer = null;
    if (_cameraController?.value.isRecordingVideo == true) {
      _safeStopRecording();
    }
    setState(() {
      _isRecording = false;
      _recordingElapsedSeconds = 0;
    });
  }

  bool get _allStepsCaptured =>
      _steps.isNotEmpty && _clipPaths.length == _steps.length;

  void _goToStep(int step) {
    if (_isRecording || _isChangingRecordingState || _isProcessing) return;
    if (step < 0 || step >= _steps.length) return;
    setState(() => _currentStep = step);
  }

  void _openReview() {
    if (_isRecording || !_allStepsCaptured) return;
    setState(() {
      _allDone = true;
      _processingError = null;
    });
  }

  void _retakeStep(int step) {
    if (_isProcessing) return;
    setState(() {
      _currentStep = step;
      _allDone = false;
      _processingError = null;
      _hasProcessedVideo = false;
    });
  }

  Future<void> _pickAdditionalVideo() async {
    if (_isProcessing || _isPickingAdditionalVideo) return;
    setState(() => _isPickingAdditionalVideo = true);
    try {
      final video = await _videoPicker.pickVideo(source: ImageSource.gallery);
      if (video == null || !mounted) return;
      setState(() => _additionalVideoPath = video.path);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            localizedText(
              ar: 'تعذّر اختيار الفيديو. حاول مرة أخرى.',
              en: 'Could not select the video. Please try again.',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isPickingAdditionalVideo = false);
    }
  }

  void _removeAdditionalVideo() {
    if (_isProcessing) return;
    setState(() => _additionalVideoPath = null);
  }

  Future<void> _mergeClipsWithFFmpeg() async {
    if (!mounted || !_allStepsCaptured) return;
    // In standalone mode (onVideoRecorded != null) PigeonIdBloc is not in tree.
    final PigeonIdBloc? bloc = widget.onVideoRecorded == null
        ? context.read<PigeonIdBloc>()
        : null;
    final String ringNumber = widget.ringNumber?.isNotEmpty == true
        ? widget.ringNumber!
        : (bloc?.state.ringNumber ?? 'bird');
    setState(() {
      _isProcessing = true;
      _hasProcessedVideo = false;
      _processingError = null;
    });

    try {
      final dir = await getTemporaryDirectory();
      final outputPath =
          '${dir.path}/zajel_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final now = DateTime.now();
      final captureDate =
          '${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')}';
      final antiFraudCode = _generateAntiFraudCode(ringNumber);
      final appName = localizedText(ar: 'كوكب الحمام', en: 'Pigeon Planet');
      final codeLabel = localizedText(ar: 'الرمز', en: 'CODE');

      // AssetBundle files are not normal filesystem paths, so FFmpeg needs a
      // temporary copy of the PNG before it can use it as an overlay input.
      final logoData = await rootBundle.load('assets/icon/logo.png');
      final logoPath = '${dir.path}/pigeon_planet_video_logo.png';
      await File(logoPath).writeAsBytes(
        logoData.buffer.asUint8List(
          logoData.offsetInBytes,
          logoData.lengthInBytes,
        ),
        flush: true,
      );

      final orderedClipPaths = <String?>[
        for (var i = 0; i < _steps.length; i++) _clipPaths[i]!,
        _additionalVideoPath,
      ].whereType<String>().toList();

      // The optional gallery video can have a different size, codec, frame
      // rate, or orientation. Normalizing every clip before concat keeps the
      // generated file valid regardless of the selected video's format.
      final inputArgs = orderedClipPaths
          .map((path) => '-i ${_quoteFFmpegArgument(path)}')
          .join(' ');
      final normalizedFilters = <String>[
        for (var i = 0; i < orderedClipPaths.length; i++)
          '[$i:v]scale=720:1280:force_original_aspect_ratio=decrease,'
              'pad=720:1280:(ow-iw)/2:(oh-ih)/2:color=black,'
              'setsar=1,fps=30,format=yuv420p,setpts=PTS-STARTPTS[v$i]',
      ];
      final normalizedInputs = List.generate(
        orderedClipPaths.length,
        (i) => '[v$i]',
      ).join();
      final logoInputIndex = orderedClipPaths.length;

      final font = '/system/fonts/Roboto-Regular.ttf';
      final escapedAppName = _escapeDrawText(appName);
      final escapedDate = _escapeDrawText(captureDate);
      final escapedRingNumber = _escapeDrawText(ringNumber);
      final escapedCodeLabel = _escapeDrawText(codeLabel);
      final filterComplex = [
        ...normalizedFilters,
        '$normalizedInputs'
            'concat=n=${orderedClipPaths.length}:v=1:a=0[combined]',
        '[$logoInputIndex:v]scale=180:-1,format=rgba,'
            'colorchannelmixer=aa=0.82[logo]',
        '[combined][logo]overlay=16:H-h-16[watermarked]',
        "[watermarked]drawtext=fontfile=$font:text='$escapedAppName':"
            'fontsize=16:fontcolor=white@0.75:x=16:y=h-th-100:'
            'shadowcolor=black:shadowx=1:shadowy=1,'
            "drawtext=fontfile=$font:text='$escapedDate':fontsize=16:"
            'fontcolor=white@0.7:x=(w-tw)/2:y=h-th-10:'
            'shadowcolor=black:shadowx=1:shadowy=1,'
            "drawtext=fontfile=$font:text='$escapedRingNumber':fontsize=20:"
            'fontcolor=white:x=w-tw-10:y=10:box=1:'
            'boxcolor=black@0.4:boxborderw=4,'
            "drawtext=fontfile=$font:text='$escapedCodeLabel\\: "
            "$antiFraudCode':fontsize=14:fontcolor=white@0.9:"
            'x=w-tw-10:y=h-th-30:shadowcolor=black:'
            'shadowx=1:shadowy=1[outv]',
      ].join(';');

      final cmd =
          '$inputArgs -i ${_quoteFFmpegArgument(logoPath)} '
          '-filter_complex "$filterComplex" -map "[outv]" -an '
          '-c:v libx264 -preset fast -crf 23 -movflags +faststart '
          '-y ${_quoteFFmpegArgument(outputPath)}';

      final session = await FFmpegKit.execute(cmd);
      if (!mounted) return;

      final returnCode = await session.getReturnCode();
      if (ReturnCode.isSuccess(returnCode)) {
        if (widget.onVideoRecorded != null) {
          widget.onVideoRecorded!(outputPath);
          if (mounted) Navigator.pop(context, outputPath);
        } else {
          bloc!.add(PigeonIdVideoRecorded(outputPath));
          setState(() {
            _isProcessing = false;
            _hasProcessedVideo = true;
          });
        }
      } else {
        final logs = await session.getLogs();
        for (final log in logs) {
          debugPrint('[FFmpeg] ${log.getMessage()}');
        }
        setState(() {
          _isProcessing = false;
          _processingError = AppLocalizations.of(context).fshlDmjAlfydyw;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _processingError = AppLocalizations.of(context).fshlDmjAlfydyw2;
        });
      }
    }
  }

  String _quoteFFmpegArgument(String value) =>
      '"${value.replaceAll('"', '\\"')}"';

  String _escapeDrawText(String value) => value
      .replaceAll('\\', '\\\\')
      .replaceAll("'", "\\'")
      .replaceAll(':', '\\:')
      .replaceAll('%', '\\%');

  String _formatRecordingDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String _generateAntiFraudCode(String ringNumber) {
    int hash = 5381;
    for (final c
        in '$ringNumber::${DateTime.now().millisecondsSinceEpoch}'.codeUnits) {
      hash = ((hash << 5) + hash + c) & 0x7FFFFFFF;
    }
    return hash.toRadixString(16).padLeft(8, '0').toUpperCase();
  }

  void _proceedToPreview() {
    if (widget.onVideoRecorded != null) {
      Navigator.pop(context);
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<PigeonIdBloc>(),
          child: PigeonIdPreviewPage(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    _recordingTimer?.cancel();
    if (_cameraController?.value.isRecordingVideo == true) {
      _safeStopRecording();
    }
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_steps.isEmpty) return const SizedBox.shrink();
    final step = _steps[_currentStep];
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Camera viewfinder ──────────────────────────────────────────
          Positioned.fill(
            child: _cameraError != null
                ? _ErrorView(
                    message: _cameraError!,
                    retryLabel: _permissionPermanentlyDenied
                        ? AppLocalizations.of(context).openSettingsBtn
                        : AppLocalizations.of(context).retry,
                    onRetry: _retryPermission,
                  )
                : !_cameraReady
                ? Center(
                    child: CircularProgressIndicator(color: Colors.white38),
                  )
                : CameraPreview(_cameraController!),
          ),

          // ── Per-step guide overlay (CustomPainter) ─────────────────────
          if (_cameraReady && !_allDone)
            Positioned.fill(
              child: CustomPaint(
                painter: _ScanOverlayPainter(
                  step: _currentStep,
                  isStable: _isStable,
                  isRecording: _isRecording,
                ),
              ),
            ),

          // ── Center leveler line ────────────────────────────────────────
          if (_cameraReady && !_allDone)
            Positioned(
              left: 0,
              right: 0,
              top: screenSize.height / 2 - 1,
              child: _CenterLeveler(
                tiltOffset: _tiltOffset,
                isStable: _isStable,
                screenWidth: screenSize.width,
              ),
            ),

          // ── Done / Processing overlay ──────────────────────────────────
          if (_allDone)
            Positioned.fill(
              child: Container(
                color: Colors.black87,
                child: _isProcessing
                    ? _ProcessingView()
                    : _processingError != null
                    ? _ProcessingErrorView(
                        message: _processingError!,
                        onRetry: _mergeClipsWithFFmpeg,
                        onSkip: _proceedToPreview,
                      )
                    : _hasProcessedVideo
                    ? _DoneView(onPreview: _proceedToPreview)
                    : _ReadyToGenerateView(
                        steps: _steps,
                        additionalVideoName: _additionalVideoPath
                            ?.split(Platform.pathSeparator)
                            .last,
                        isPickingVideo: _isPickingAdditionalVideo,
                        onRetakeStep: _retakeStep,
                        onAddVideo: _pickAdditionalVideo,
                        onRemoveVideo: _removeAdditionalVideo,
                        onGenerate: _mergeClipsWithFFmpeg,
                      ),
              ),
            ),

          // ── Top bar — icon step indicator ──────────────────────────────
          if (!_allDone)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Icon stepper (centered)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_steps.length, (i) {
                          final isDone = _clipPaths.containsKey(i);
                          final isActive = i == _currentStep;
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (i > 0)
                                AnimatedContainer(
                                  duration: Duration(milliseconds: 400),
                                  width: 24,
                                  height: 2,
                                  color: isDone
                                      ? AppColors.primary
                                      : Colors.white24,
                                ),
                              AnimatedContainer(
                                duration: Duration(milliseconds: 300),
                                width: isActive ? 44 : 34,
                                height: isActive ? 44 : 34,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isDone
                                      ? AppColors.primary
                                      : isActive
                                      ? Colors.white
                                      : Colors.white12,
                                  boxShadow: isActive
                                      ? [
                                          BoxShadow(
                                            color: AppColors.primary.withValues(
                                              alpha: 0.5,
                                            ),
                                            blurRadius: 10,
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Center(
                                  child: isDone
                                      ? Icon(
                                          Icons.check_rounded,
                                          color: Colors.white,
                                          size: 18,
                                        )
                                      : Text(
                                          _steps[i].emoji,
                                          style: TextStyle(
                                            fontSize: isActive ? 22 : 16,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                      // Close button (start = right in RTL)
                      Positioned(
                        right: 0,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.black45,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // ── Bottom panel — step label + recording indicator ────────────
          if (!_allDone)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Container(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colors.black87, Colors.transparent],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${_currentStep + 1} / ${_steps.length}  —  ',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            step.label,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),
                      Text(
                        step.hint,
                        style: TextStyle(color: Colors.white60, fontSize: 12),
                      ),
                      SizedBox(height: 16),
                      if (_isRecording) ...[
                        Row(
                          children: [
                            Icon(
                              Icons.fiber_manual_record,
                              color: Colors.red,
                              size: 10,
                            ),
                            SizedBox(width: 6),
                            Text(
                              '${localizedText(ar: 'تسجيل', en: 'Recording')}  '
                              '${_formatRecordingDuration(_recordingElapsedSeconds)}',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5),
                        Text(
                          localizedText(
                            ar: 'اضغط زر الإيقاف عند اكتمال هذه المرحلة',
                            en: 'Tap stop when this phase is complete',
                          ),
                          style: TextStyle(color: Colors.white54, fontSize: 11),
                        ),
                      ] else
                        SizedBox(
                          height: 27,
                          child: Center(
                            child: Text(
                              _clipPaths.containsKey(_currentStep)
                                  ? localizedText(
                                      ar: 'تم حفظ هذه المرحلة — اضغط التسجيل لاستبدالها',
                                      en: 'Phase saved — tap record to replace it',
                                    )
                                  : AppLocalizations.of(
                                      context,
                                    ).migratedText170,
                              style: TextStyle(
                                color: _clipPaths.containsKey(_currentStep)
                                    ? AppColors.primary
                                    : Colors.white38,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _StepNavigationButton(
                            icon: Icons.arrow_back_rounded,
                            label: localizedText(ar: 'السابق', en: 'Previous'),
                            onTap: _currentStep > 0 && !_isRecording
                                ? () => _goToStep(_currentStep - 1)
                                : null,
                          ),
                          _CaptureButton(
                            isRecording: _isRecording,
                            onTap: _toggleCapture,
                          ),
                          _StepNavigationButton(
                            icon: _currentStep == _steps.length - 1
                                ? Icons.check_rounded
                                : Icons.arrow_forward_rounded,
                            label: _currentStep == _steps.length - 1
                                ? localizedText(ar: 'مراجعة', en: 'Review')
                                : localizedText(ar: 'التالي', en: 'Next'),
                            onTap: _isRecording
                                ? null
                                : _currentStep < _steps.length - 1
                                ? () => _goToStep(_currentStep + 1)
                                : _allStepsCaptured
                                ? _openReview
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // ── App logo — bottom-left watermark ────────────────────────────
          if (_cameraReady && !_allDone)
            Positioned(
              left: 16,
              bottom: 224,
              child: SafeArea(
                child: Container(
                  padding: EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: SvgPicture.asset(
                      'assets/brand/logo.svg',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Capture button (start / stop) ───────────────────────────────────────────────

class _CaptureButton extends StatelessWidget {
  final bool isRecording;
  final VoidCallback onTap;

  const _CaptureButton({required this.isRecording, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 72,
        height: 72,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 72,
              height: 72,
              child: CircularProgressIndicator(
                value: isRecording ? null : 0,
                strokeWidth: 3,
                backgroundColor: Colors.white24,
                valueColor: AlwaysStoppedAnimation(Colors.red),
              ),
            ),
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: Center(
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 200),
                  width: isRecording ? 22 : 46,
                  height: isRecording ? 22 : 46,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(isRecording ? 6 : 23),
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

class _StepNavigationButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _StepNavigationButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return SizedBox(
      width: 88,
      child: Material(
        color: enabled ? Colors.white12 : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  color: enabled ? Colors.white : Colors.white24,
                  size: 21,
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: enabled ? Colors.white70 : Colors.white24,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Data ───────────────────────────────────────────────────────────────────────

class _ScanStep {
  final String label;
  final String emoji;
  final String hint;
  _ScanStep({required this.label, required this.emoji, required this.hint});
}

// ── CustomPainter overlay ──────────────────────────────────────────────────────

class _ScanOverlayPainter extends CustomPainter {
  final int step;
  final bool isStable;
  final bool isRecording;

  const _ScanOverlayPainter({
    required this.step,
    required this.isStable,
    required this.isRecording,
  });

  Color get _guideColor => isStable ? AppColors.primary : Colors.white38;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    final maskPaint = Paint()..color = Colors.black.withValues(alpha: 0.55);
    final fullRect = Rect.fromLTWH(0, 0, size.width, size.height);
    final borderPaint = Paint()
      ..color = _guideColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    switch (step) {
      case 0: // Full body — tall rounded rect
        final guide = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, cy), width: 220, height: 320),
          Radius.circular(24),
        );
        _cutMask(canvas, fullRect, Path()..addRRect(guide), maskPaint);
        canvas.drawRRect(guide, borderPaint);
        _drawCornerTicks(canvas, guide.outerRect, borderPaint);

      case 1: // Wing — wide landscape rect
        final guide = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, cy), width: 300, height: 180),
          Radius.circular(16),
        );
        _cutMask(canvas, fullRect, Path()..addRRect(guide), maskPaint);
        canvas.drawRRect(guide, borderPaint);
        _drawDottedHLine(canvas, guide.outerRect, _guideColor);

      case 2: // Eye — circle with crosshair
        final radius = 110.0;
        final center = Offset(cx, cy);
        _cutMask(
          canvas,
          fullRect,
          Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
          maskPaint,
        );
        canvas.drawCircle(center, radius, borderPaint);
        _drawCrosshair(canvas, center, 20, borderPaint);

      case 3: // Ring number — small box shifted down
        final guide = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, cy + 80), width: 200, height: 80),
          Radius.circular(10),
        );
        _cutMask(canvas, fullRect, Path()..addRRect(guide), maskPaint);
        canvas.drawRRect(guide, borderPaint);
    }

    if (isRecording) {
      final recordingPaint = Paint()..color = Colors.red;
      canvas.drawCircle(const Offset(38, 92), 7, recordingPaint);
    }
  }

  void _cutMask(Canvas canvas, Rect full, Path guide, Paint paint) {
    canvas.drawPath(
      Path.combine(PathOperation.difference, Path()..addRect(full), guide),
      paint,
    );
  }

  void _drawCornerTicks(Canvas canvas, Rect r, Paint paint) {
    final len = 20.0;
    final corners = [
      [
        Offset(r.left, r.top + len),
        Offset(r.left, r.top),
        Offset(r.left + len, r.top),
      ],
      [
        Offset(r.right - len, r.top),
        Offset(r.right, r.top),
        Offset(r.right, r.top + len),
      ],
      [
        Offset(r.left, r.bottom - len),
        Offset(r.left, r.bottom),
        Offset(r.left + len, r.bottom),
      ],
      [
        Offset(r.right - len, r.bottom),
        Offset(r.right, r.bottom),
        Offset(r.right, r.bottom - len),
      ],
    ];
    final tickPaint = Paint()
      ..color = paint.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final pts in corners) {
      canvas.drawPath(
        Path()
          ..moveTo(pts[0].dx, pts[0].dy)
          ..lineTo(pts[1].dx, pts[1].dy)
          ..lineTo(pts[2].dx, pts[2].dy),
        tickPaint,
      );
    }
  }

  void _drawDottedHLine(Canvas canvas, Rect r, Color color) {
    final dotPaint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final cy = r.center.dy;
    for (double x = r.left + 8; x < r.right - 8; x += 10) {
      canvas.drawLine(Offset(x, cy), Offset(x + 5, cy), dotPaint);
    }
  }

  void _drawCrosshair(Canvas canvas, Offset center, double half, Paint paint) {
    canvas.drawLine(
      Offset(center.dx - half, center.dy),
      Offset(center.dx + half, center.dy),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - half),
      Offset(center.dx, center.dy + half),
      paint,
    );
  }

  @override
  bool shouldRepaint(_ScanOverlayPainter old) =>
      old.step != step ||
      old.isStable != isStable ||
      old.isRecording != isRecording;
}

// ── Center leveler ─────────────────────────────────────────────────────────────

class _CenterLeveler extends StatelessWidget {
  final double tiltOffset;
  final bool isStable;
  final double screenWidth;

  const _CenterLeveler({
    required this.tiltOffset,
    required this.isStable,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    final color = isStable ? AppColors.primary : Colors.white38;
    final dotLeft = (tiltOffset * screenWidth - 8).clamp(0.0, screenWidth - 16);

    return SizedBox(
      height: 16,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Horizontal line
          Positioned(
            left: 0,
            right: 0,
            top: 7,
            child: Container(height: 1, color: color),
          ),
          // Center tick
          Positioned(
            left: screenWidth / 2 - 1,
            top: 1,
            child: Container(
              width: 2,
              height: 14,
              color: color.withValues(alpha: 0.9),
            ),
          ),
          // Sliding dot
          AnimatedPositioned(
            duration: Duration(milliseconds: 80),
            left: dotLeft,
            top: 0,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: isStable ? AppColors.primary : Colors.orangeAccent,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 6),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Done / Processing sub-widgets ──────────────────────────────────────────────

class _ReadyToGenerateView extends StatelessWidget {
  final List<_ScanStep> steps;
  final String? additionalVideoName;
  final bool isPickingVideo;
  final ValueChanged<int> onRetakeStep;
  final VoidCallback onAddVideo;
  final VoidCallback onRemoveVideo;
  final VoidCallback onGenerate;

  const _ReadyToGenerateView({
    required this.steps,
    required this.additionalVideoName,
    required this.isPickingVideo,
    required this.onRetakeStep,
    required this.onAddVideo,
    required this.onRemoveVideo,
    required this.onGenerate,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 52),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.video_settings_rounded,
                  color: AppColors.primary,
                  size: 52,
                ),
                const SizedBox(height: 12),
                Text(
                  localizedText(
                    ar: 'راجع المقاطع قبل إنشاء الفيديو',
                    en: 'Review clips before generating',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  localizedText(
                    ar: 'يمكنك إعادة تصوير أي مرحلة أو إضافة فيديو اختياري.',
                    en: 'Retake any phase or add one optional video.',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white60, fontSize: 13),
                ),
                const SizedBox(height: 20),
                ...List.generate(steps.length, (index) {
                  final step = steps[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(12),
                      child: ListTile(
                        dense: true,
                        leading: CircleAvatar(
                          radius: 17,
                          backgroundColor: AppColors.primary,
                          child: const Icon(
                            Icons.check_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        title: Text(
                          '${step.emoji}  ${step.label}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        trailing: TextButton.icon(
                          onPressed: () => onRetakeStep(index),
                          icon: const Icon(Icons.replay_rounded, size: 17),
                          label: Text(localizedText(ar: 'إعادة', en: 'Retake')),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                if (additionalVideoName == null)
                  OutlinedButton.icon(
                    onPressed: isPickingVideo ? null : onAddVideo,
                    icon: isPickingVideo
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.video_library_outlined),
                    label: Text(
                      localizedText(
                        ar: 'إضافة فيديو اختياري',
                        en: 'Add optional video',
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white38),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.video_file_rounded,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            additionalVideoName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: onRemoveVideo,
                          tooltip: localizedText(ar: 'إزالة', en: 'Remove'),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Colors.white70,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 10),
                Text(
                  localizedText(
                    ar: 'سيظهر شعار التطبيق أسفل يسار الفيديو النهائي.',
                    en: 'The app logo will appear at the bottom-left of the final video.',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white38, fontSize: 11),
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: onGenerate,
                  icon: const Icon(Icons.movie_creation_outlined),
                  label: Text(
                    localizedText(
                      ar: 'إنشاء وحفظ الفيديو',
                      en: 'Generate and save video',
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProcessingView extends StatelessWidget {
  const _ProcessingView();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircularProgressIndicator(color: AppColors.primary),
        SizedBox(height: 24),
        Text(
          l.migratedText171,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8),
        Text(
          l.migratedText172,
          style: TextStyle(color: Colors.white54, fontSize: 13),
        ),
      ],
    );
  }
}

class _ProcessingErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onSkip;

  const _ProcessingErrorView({
    required this.message,
    required this.onRetry,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.error_outline_rounded, color: AppColors.error, size: 56),
        SizedBox(height: 16),
        Text(message, style: TextStyle(color: Colors.white, fontSize: 16)),
        SizedBox(height: 28),
        ElevatedButton(
          onPressed: onRetry,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Text(
            AppLocalizations.of(context).reprocessBtn,
            style: TextStyle(color: Colors.white, fontSize: 15),
          ),
        ),
        SizedBox(height: 12),
        TextButton(
          onPressed: onSkip,
          child: Text(
            AppLocalizations.of(context).migratedText173,
            style: TextStyle(color: Colors.white54, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _DoneView extends StatelessWidget {
  final VoidCallback onPreview;

  const _DoneView({required this.onPreview});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.check_rounded, color: Colors.white, size: 50),
        ),
        SizedBox(height: 20),
        Text(
          l.migratedText174,
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        Text(
          l.migratedText175,
          style: TextStyle(color: Colors.white60, fontSize: 14),
        ),
        SizedBox(height: 32),
        ElevatedButton(
          onPressed: onPreview,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Text(
            l.migratedText176,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.videocam_off_rounded, color: Colors.white38, size: 48),
            SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(color: Colors.white54, fontSize: 14),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                retryLabel,
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
