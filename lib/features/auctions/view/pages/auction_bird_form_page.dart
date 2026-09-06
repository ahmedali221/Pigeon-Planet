import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../core/widgets/ppw_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../pigeon_id/view/pages/zajel_scanner_page.dart';
import '../../../pigeon_id/view/widgets/video_source_sheet.dart';
import '../../model/auction_bird_draft.dart';
import '../../model/auction_bird_model.dart';
import '../widgets/race_record_widgets.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class AuctionBirdFormPage extends StatefulWidget {
  const AuctionBirdFormPage({super.key, this.showRacingFields = false, this.initial});

  /// Shows the classification + past-race-record fields — only meaningful
  /// for birds entered into a Racing/One Loft Race auction.
  final bool showRacingFields;

  /// When set, the page edits this existing auction bird instead of
  /// building a new draft: it prefills every field, uploads only newly
  /// added media, and pops the PATCH payload (a `Map`) instead of an
  /// [AuctionBirdDraft].
  final AuctionBirdModel? initial;

  bool get isEdit => initial != null;

  @override
  State<AuctionBirdFormPage> createState() => _AuctionBirdFormPageState();
}

class _AuctionBirdFormPageState extends State<AuctionBirdFormPage> {
  // Must mirror AuctionBirdCreateSerializer.MIN_MEDIA_IMAGES / MAX_MEDIA_IMAGES.
  static const int _minImages = 1;
  static const int _maxImages = 5;

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _ringCtrl = TextEditingController();
  final _colourCtrl = TextEditingController();
  final _breedCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _approxPriceCtrl = TextEditingController();
  static const List<String> _classificationOptions = ['A', 'B', 'C', 'D'];
  String? _classification;
  String _gender = 'male';
  final List<AuctionBirdRaceRecordDraft> _raceRecords = [];

  final _picker = ImagePicker();
  final List<File> _localImageFiles = [];
  final List<String> _existingImageUrls = [];
  bool _galleryPermissionDenied = false;

  String? _videoLocalPath;
  String? _existingVideoUrl;
  VideoPlayerController? _videoCtrl;
  bool _videoInitialized = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial == null) return;
    _nameCtrl.text = initial.name;
    _ringCtrl.text = initial.ringNumber;
    _colourCtrl.text = initial.colour;
    _breedCtrl.text = initial.breed;
    _notesCtrl.text = initial.notes;
    _approxPriceCtrl.text = initial.approximatePrice ?? '';
    _gender = initial.gender;
    _classification = initial.classification.isEmpty ? null : initial.classification;
    _raceRecords.addAll(
      initial.raceRecords.map(
        (r) => AuctionBirdRaceRecordDraft(
          raceName: r.raceName,
          raceDate: r.raceDate,
          distanceKm: r.distanceKm,
          rank: r.rank,
        ),
      ),
    );
    _existingImageUrls.addAll(initial.mediaUrls);
    _existingVideoUrl = initial.videoUrl;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ringCtrl.dispose();
    _colourCtrl.dispose();
    _breedCtrl.dispose();
    _notesCtrl.dispose();
    _approxPriceCtrl.dispose();
    _videoCtrl?.dispose();
    super.dispose();
  }

  // ── Race records (One Loft Race birds only) ─────────────────────────────────

  Future<void> _addRaceRecord() async {
    final record = await showDialog<AuctionBirdRaceRecordDraft>(
      context: context,
      builder: (_) => const RaceRecordDialog(),
    );
    if (record != null) {
      setState(() => _raceRecords.add(record));
    }
  }

  void _removeRaceRecord(int index) =>
      setState(() => _raceRecords.removeAt(index));

  // ── Images ───────────────────────────────────────────────────────────────────

  int get _totalImages => _existingImageUrls.length + _localImageFiles.length;

  Future<void> _pickImages() async {
    if (_totalImages >= _maxImages) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            localizedText(
              ar: 'الحد الأقصى $_maxImages صور',
              en: 'Maximum of $_maxImages images',
            ),
          ),
        ),
      );
      return;
    }
    final picked = await _picker.pickMultiImage(
      imageQuality: 80,
      maxWidth: 1280,
    );
    if (!mounted) return;
    if (picked.isEmpty) {
      final permanentlyDenied =
          await PermissionService.isGalleryPermissionPermanentlyDenied();
      if (!mounted) return;
      setState(() => _galleryPermissionDenied = permanentlyDenied);
      return;
    }
    final remaining = _maxImages - _totalImages;
    final accepted = picked.take(remaining).toList();
    setState(() {
      _galleryPermissionDenied = false;
      for (final xf in accepted) {
        _localImageFiles.add(File(xf.path));
      }
    });
    if (accepted.length < picked.length && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            localizedText(
              ar: 'الحد الأقصى $_maxImages صور',
              en: 'Maximum of $_maxImages images',
            ),
          ),
        ),
      );
    }
  }

  void _removeImage(int index) =>
      setState(() => _localImageFiles.removeAt(index));

  void _removeExistingImage(int index) =>
      setState(() => _existingImageUrls.removeAt(index));

  // ── Video ────────────────────────────────────────────────────────────────────

  Future<void> _chooseVideoSource() async {
    final choice = await showVideoSourceSheet(context);
    if (choice == null || !mounted) return;
    if (choice == VideoSourceChoice.record) {
      await _launchZajelScanner();
    } else {
      await _pickVideoFromGallery();
    }
  }

  Future<void> _launchZajelScanner() async {
    final ringNumber = _ringCtrl.text.trim();
    await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => ZajelScannerPage(
          ringNumber: ringNumber.isEmpty ? 'bird' : ringNumber,
          onVideoRecorded: _handleVideoRecorded,
        ),
      ),
    );
  }

  Future<void> _pickVideoFromGallery() async {
    final granted = await PermissionService.ensureGalleryPermission(context);
    if (!granted || !mounted) return;
    final video = await _picker.pickVideo(source: ImageSource.gallery);
    if (video == null || !mounted) return;
    _handleVideoRecorded(video.path);
  }

  void _handleVideoRecorded(String localPath) {
    _videoCtrl?.dispose();
    setState(() {
      _videoLocalPath = localPath;
      _videoCtrl = null;
      _videoInitialized = false;
    });
    final ctrl = VideoPlayerController.file(File(localPath));
    ctrl.initialize().then((_) {
      if (mounted) {
        setState(() {
          _videoCtrl = ctrl;
          _videoInitialized = true;
        });
      }
    });
  }

  void _removeVideo() {
    _videoCtrl?.dispose();
    setState(() {
      _videoLocalPath = null;
      _existingVideoUrl = null;
      _videoCtrl = null;
      _videoInitialized = false;
    });
  }

  // ── Submit ───────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_totalImages < _minImages) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            localizedText(
              ar: 'يجب إضافة $_minImages صور على الأقل',
              en: 'You must add at least $_minImages images',
            ),
          ),
        ),
      );
      return;
    }
    if (_videoLocalPath == null && _existingVideoUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).migratedText001)),
      );
      return;
    }

    if (!widget.isEdit) {
      Navigator.of(context).pop(
        AuctionBirdDraft(
          name: _nameCtrl.text.trim(),
          ringNumber: _ringCtrl.text.trim(),
          gender: _gender,
          colour: _colourCtrl.text.trim(),
          breed: _breedCtrl.text.trim(),
          notes: _notesCtrl.text.trim(),
          classification: _classification ?? '',
          approximatePrice: _approxPriceCtrl.text.trim(),
          raceRecords: List.from(_raceRecords),
          localImageFiles: List.from(_localImageFiles),
          localVideoPath: _videoLocalPath,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final ring = _ringCtrl.text.trim().isEmpty ? 'bird' : _ringCtrl.text.trim();

    final mediaUrls = List<String>.from(_existingImageUrls);
    for (final file in _localImageFiles) {
      final url = await CloudinaryService.uploadImage(file.path, ring);
      if (url != null) mediaUrls.add(url);
    }
    if (!mounted) return;

    var videoUrl = _existingVideoUrl;
    if (_videoLocalPath != null) {
      videoUrl = await CloudinaryService.uploadVideo(_videoLocalPath!, ring);
      if (!mounted) return;
    }

    setState(() => _isSubmitting = false);
    Navigator.of(context).pop(<String, dynamic>{
      'name': _nameCtrl.text.trim(),
      'ring_number': _ringCtrl.text.trim(),
      'gender': _gender,
      'colour': _colourCtrl.text.trim(),
      'breed': _breedCtrl.text.trim(),
      'notes': _notesCtrl.text.trim(),
      'classification': _classification ?? '',
      if (_approxPriceCtrl.text.trim().isNotEmpty)
        'approximate_price': _approxPriceCtrl.text.trim(),
      'race_records': _raceRecords.map((r) => r.toJson()).toList(),
      'media_urls': mediaUrls,
      if (videoUrl != null && videoUrl.isNotEmpty) 'video_url': videoUrl,
    });
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: widget.isEdit
            ? AppLocalizations.of(context).editBirdLabel
            : AppLocalizations.of(context).addBirdLabel,
        showCartAction: false,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SectionCard(
              title: AppLocalizations.of(context).almalwmatAlasasya,
              children: [
                _FieldLabel(AppLocalizations.of(context).pedigreeNameHint),
                _Input(
                  controller: _nameCtrl,
                  hint: AppLocalizations.of(context).mthalSbyd,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? AppLocalizations.of(context).mtlwb
                      : null,
                ),
                const SizedBox(height: 12),
                _FieldLabel(
                  AppLocalizations.of(context).pedigreeRingNumberLabel,
                ),
                _Input(
                  controller: _ringCtrl,
                  hint: AppLocalizations.of(context).mthal,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? AppLocalizations.of(context).mtlwb2
                      : null,
                ),
                const SizedBox(height: 12),
                _FieldLabel(AppLocalizations.of(context).gender),
                _GenderRadio(
                  value: _gender,
                  onChanged: (v) => setState(() => _gender = v),
                ),
                const SizedBox(height: 12),
                _FieldLabel(AppLocalizations.of(context).pedigreeColourLabel),
                _Input(
                  controller: _colourCtrl,
                  hint: AppLocalizations.of(context).mthalAbyd,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? AppLocalizations.of(context).mtlwb3
                      : null,
                ),
                const SizedBox(height: 12),
                _FieldLabel(AppLocalizations.of(context).breed),
                _Input(
                  controller: _breedCtrl,
                  hint: AppLocalizations.of(context).mthalHwmr,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? AppLocalizations.of(context).mtlwb4
                      : null,
                ),
                const SizedBox(height: 12),
                _FieldLabel(
                  AppLocalizations.of(context).pedigreeApproximatePriceLabel,
                ),
                _Input(
                  controller: _approxPriceCtrl,
                  hint: AppLocalizations.of(
                    context,
                  ).pedigreeApproximatePriceLabel,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                _FieldLabel(AppLocalizations.of(context).no21),
                _Input(
                  controller: _notesCtrl,
                  hint: AppLocalizations.of(context).mwasfatIdafyaAnAltayr,
                  maxLines: 3,
                ),
              ],
            ),

            if (widget.showRacingFields) ...[
              const SizedBox(height: 16),
              _SectionCard(
                title: AppLocalizations.of(context).racingType5,
                children: [
                  _FieldLabel(AppLocalizations.of(context).altsnyfAkhtyary),
                  DropdownButtonFormField<String>(
                    initialValue: _classification,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.inputBg,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                    hint: Text(AppLocalizations.of(context).migratedText002),
                    items: _classificationOptions
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _classification = v),
                  ),
                  const SizedBox(height: 14),
                  _FieldLabel(AppLocalizations.of(context).previous2),
                  if (_raceRecords.isNotEmpty) ...[
                    ..._raceRecords.asMap().entries.map(
                      (e) => RaceRecordTile(
                        record: e.value,
                        onRemove: () => _removeRaceRecord(e.key),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  OutlinedButton.icon(
                    onPressed: _addRaceRecord,
                    icon: const Icon(Icons.emoji_events_outlined),
                    label: Text(AppLocalizations.of(context).migratedText003),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 44),
                      side: const BorderSide(color: AppColors.border),
                      foregroundColor: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 16),

            _SectionCard(
              title: AppLocalizations.of(
                context,
              ).swrAltayrMtlwbSwrAla(_minImages),
              children: [
                if (_existingImageUrls.isNotEmpty) ...[
                  SizedBox(
                    height: 100,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _existingImageUrls.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, i) => Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              _existingImageUrls[i],
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 4,
                            left: 4,
                            child: GestureDetector(
                              onTap: () => _removeExistingImage(i),
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(2),
                                child: const Icon(
                                  Icons.close,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (_localImageFiles.isNotEmpty) ...[
                  SizedBox(
                    height: 100,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _localImageFiles.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, i) => Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              _localImageFiles[i],
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 4,
                            left: 4,
                            child: GestureDetector(
                              onTap: () => _removeImage(i),
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(2),
                                child: const Icon(
                                  Icons.close,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (_galleryPermissionDenied) ...[
                  _PermissionDeniedPlaceholder(
                    message: AppLocalizations.of(context).lmYtmMnhIthnAlwswl,
                  ),
                  const SizedBox(height: 12),
                ],
                OutlinedButton.icon(
                  onPressed: _totalImages >= _maxImages ? null : _pickImages,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: Text(AppLocalizations.of(context).migratedText004),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    side: const BorderSide(color: AppColors.border),
                    foregroundColor: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$_totalImages / $_maxImages',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _totalImages >= _minImages
                        ? AppColors.primary
                        : AppColors.error,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  localizedText(
                    ar: 'يفضّل إضافة صورة شهادة البديجري (النسب) وأي صور أخرى توضّح الطائر بشكل أفضل.',
                    en: 'It’s best to also add a photo of the pedigree certificate and any other photos that show the bird more clearly.',
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            _SectionCard(
              title: AppLocalizations.of(context).fydywAlzajlMtlwb,
              children: [
                if (_videoLocalPath != null) ...[
                  if (_videoInitialized && _videoCtrl != null)
                    _VideoPreview(
                      controller: _videoCtrl!,
                      onRemove: _removeVideo,
                    )
                  else
                    const SizedBox(
                      height: 60,
                      child: Center(
                        child: CircularProgressIndicator.adaptive(),
                      ),
                    ),
                  const SizedBox(height: 12),
                ] else if (_existingVideoUrl != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.primary),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.videocam, size: 18, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context).iaadaTswyrAlfydyw,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: _removeVideo,
                          child: const Icon(Icons.close, size: 18, color: AppColors.error),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (_videoLocalPath == null && _existingVideoUrl == null)
                  OutlinedButton.icon(
                    onPressed: _chooseVideoSource,
                    icon: const Icon(Icons.videocam_outlined),
                    label: Text(
                      localizedText(ar: 'إضافة فيديو', en: 'Add video'),
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      side: const BorderSide(color: AppColors.border),
                      foregroundColor: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 24),

            PpwSubmitButton(
              isLoading: _isSubmitting,
              label: widget.isEdit
                  ? AppLocalizations.of(context).pedigreeSaveChangesButton
                  : AppLocalizations.of(context).pedigreeSaveBirdButton,
              onPressed: _isSubmitting ? null : _submit,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ── Video preview ──────────────────────────────────────────────────────────────

class _VideoPreview extends StatefulWidget {
  const _VideoPreview({required this.controller, this.onRemove});

  final VideoPlayerController controller;
  final VoidCallback? onRemove;

  @override
  State<_VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<_VideoPreview> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_rebuild);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: AspectRatio(
            aspectRatio: widget.controller.value.aspectRatio,
            child: Stack(
              alignment: Alignment.center,
              children: [
                VideoPlayer(widget.controller),
                GestureDetector(
                  onTap: () => widget.controller.value.isPlaying
                      ? widget.controller.pause()
                      : widget.controller.play(),
                  child: AnimatedOpacity(
                    opacity: widget.controller.value.isPlaying ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (widget.onRemove != null)
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: widget.onRemove,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.black54,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(4),
                child: const Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }
}

// ── Permission placeholder ─────────────────────────────────────────────────────

class _PermissionDeniedPlaceholder extends StatelessWidget {
  const _PermissionDeniedPlaceholder({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.no_photography_outlined,
                color: AppColors.error,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l.migratedText005,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: PermissionService.openSettings,
            icon: const Icon(Icons.settings_outlined, size: 18),
            label: Text(l.openSettingsBtn),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 40),
              side: const BorderSide(color: AppColors.error),
              foregroundColor: AppColors.error,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared form widgets ────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.divider, height: 1),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _Input extends StatelessWidget {
  const _Input({
    required this.controller,
    this.hint,
    this.maxLines = 1,
    this.validator,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String? hint;
  final int maxLines;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.inputBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
    );
  }
}

class _GenderRadio extends StatelessWidget {
  const _GenderRadio({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        _RadioOption(
          label: l.male,
          selected: value == 'male',
          onTap: () => onChanged('male'),
        ),
        const SizedBox(width: 12),
        _RadioOption(
          label: l.female,
          selected: value == 'female',
          onTap: () => onChanged('female'),
        ),
        const SizedBox(width: 12),
        _RadioOption(
          label: l.notSpecified,
          selected: value == 'unspecified',
          onTap: () => onChanged('unspecified'),
        ),
      ],
    );
  }
}

class _RadioOption extends StatelessWidget {
  const _RadioOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : AppColors.inputBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
