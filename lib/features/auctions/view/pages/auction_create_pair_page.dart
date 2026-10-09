import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/error_message_resolver.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/auction_bird_draft.dart';
import '../../model/auction_create_payload.dart';
import '../../viewmodel/auctions_bloc.dart';
import '../widgets/auction_bird_source_picker.dart';
import '../widgets/auction_create_widgets.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';

class AuctionCreatePairPage extends StatefulWidget {
  const AuctionCreatePairPage({super.key});

  @override
  State<AuctionCreatePairPage> createState() => _AuctionCreatePairPageState();
}

class _AuctionCreatePairPageState extends State<AuctionCreatePairPage> {
  late final AuctionsBloc _auctionsBloc;

  int _step = 1;
  static const int _totalSteps = 4;

  AuctionBirdDraft? _bird1;
  AuctionBirdDraft? _bird2;

  // Upload results set during _submit() before BLoC bird creation
  List<String> _bird1UploadedUrls = [];
  String? _bird1UploadedVideoUrl;
  List<String> _bird2UploadedUrls = [];
  String? _bird2UploadedVideoUrl;
  final List<int> _createdBirdIds = [];

  String? _thumbnailUrl;
  DateTime? _startTime;
  DateTime? _endTime;

  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  final TextEditingController _minBidCtrl = TextEditingController(text: '1.00');
  final TextEditingController _tagsCtrl = TextEditingController();
  final TextEditingController _startingPriceCtrl = TextEditingController();
  final TextEditingController _autoExtendCtrl = TextEditingController(
    text: '5',
  );

  bool _autoExtend = false;
  bool _isConditional = false;
  // Seller must explicitly pick a mode — no radio is preselected.
  bool _modeChosen = false;
  bool _followersOnly = false;
  Map<String, String> _paymentMethods = {};
  Set<int> _depositTiers = {};
  String? _failurePolicy;
  int? _selectedPackageId;
  bool _useFreeAuctionCredit = false;

  // المزاد الصامت — mutually exclusive with auto-extend.
  bool _isSilentAuction = false;
  // السحب الإلكتروني بعد المزاد (spec §3.5).
  bool _raffleEnabled = false;
  String? _rafflePrizeType;
  final TextEditingController _silentReservePriceCtrl = TextEditingController();

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _auctionsBloc = sl<AuctionsBloc>();
  }

  @override
  void dispose() {
    _auctionsBloc.close();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _minBidCtrl.dispose();
    _tagsCtrl.dispose();
    _startingPriceCtrl.dispose();
    _autoExtendCtrl.dispose();
    _silentReservePriceCtrl.dispose();
    super.dispose();
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  void _rollbackCreatedBirds() {
    final ids = List<int>.from(_createdBirdIds);
    _createdBirdIds.clear();
    for (final id in ids) {
      _auctionsBloc.add(AuctionBirdDeleteRequested(id));
    }
  }

  bool _validateStep3() {
    if (_titleCtrl.text.trim().isEmpty) {
      _showError(AppLocalizations.of(context).pleaseEnterAuctionTitle);
      return false;
    }
    if (_descCtrl.text.trim().isEmpty) {
      _showError(AppLocalizations.of(context).yrjaIdkhalAlwsf2);
      return false;
    }
    if (_thumbnailUrl == null) {
      _showError(AppLocalizations.of(context).no40);
      return false;
    }
    if (_startTime == null) {
      _showError(AppLocalizations.of(context).pleaseSelectStartTime);
      return false;
    }
    if (_endTime == null) {
      _showError(AppLocalizations.of(context).pleaseSelectEndTime);
      return false;
    }
    if (!_endTime!.isAfter(_startTime!)) {
      _showError(AppLocalizations.of(context).no41);
      return false;
    }
    final minBid = double.tryParse(_minBidCtrl.text.trim()) ?? 0;
    if (minBid <= 0) {
      _showError(AppLocalizations.of(context).minimumBid6);
      return false;
    }
    return true;
  }

  bool _validateStep4() {
    if (!_modeChosen) {
      _showError(AppLocalizations.of(context).auctionModeRequiredError);
      return false;
    }
    final price = double.tryParse(_startingPriceCtrl.text.trim()) ?? 0;
    if (price <= 0) {
      _showError(AppLocalizations.of(context).no42);
      return false;
    }
    if (_autoExtend) {
      final minutes = int.tryParse(_autoExtendCtrl.text.trim()) ?? 0;
      if (minutes < 3 || minutes > 5) {
        _showError(AppLocalizations.of(context).almhlaYjbAnTkwnByn3);
        return false;
      }
    }
    if (_isConditional) {
      if (_depositTiers.isEmpty) {
        _showError(AppLocalizations.of(context).yrjaAkhtyarMdaSdadAlarbwn2);
        return false;
      }
      if (_failurePolicy == null) {
        _showError(AppLocalizations.of(context).yrjaThdydAlijraAndAdm2);
        return false;
      }
    }
    if (_paymentMethods.isEmpty) {
      _showError(AppLocalizations.of(context).add8);
      return false;
    }
    if (_raffleEnabled && _rafflePrizeType == null) {
      _showError(AppLocalizations.of(context).rafflePrizeTypeRequiredError);
      return false;
    }
    if (_selectedPackageId == null && !_useFreeAuctionCredit) {
      _showError(AppLocalizations.of(context).noActivePackageWarning);
      return false;
    }
    // Re-check here (the last validator before submission) rather than only
    // in step 3 — bird pairing/media happens in the steps since then and can
    // take long enough for the previously-picked start time to lapse.
    if (_startTime != null && !_startTime!.isAfter(DateTime.now())) {
      _showError(AppLocalizations.of(context).migratedText021);
      return false;
    }
    return true;
  }

  void _onNext() {
    if (_step == 1) {
      if (_bird1 == null) {
        _showError(AppLocalizations.of(context).add10);
        return;
      }
    } else if (_step == 2) {
      if (_bird2 == null) {
        _showError(AppLocalizations.of(context).add11);
        return;
      }
      if (_bird1!.ringNumber.trim() == _bird2!.ringNumber.trim()) {
        _showError(AppLocalizations.of(context).no43);
        return;
      }
    } else if (_step == 3) {
      if (!_validateStep3()) return;
    } else if (_step == 4) {
      if (!_validateStep4()) return;
    }

    if (_step < _totalSteps) {
      setState(() => _step++);
    } else {
      _submit();
    }
  }

  Future<void> _submit() async {
    setState(() {
      _isSubmitting = true;
      _createdBirdIds.clear();
    });

    try {
      // Upload bird 1 media
      final ring1 = _bird1!.ringNumber.isEmpty ? 'bird1' : _bird1!.ringNumber;
      final urls1 = <String>[..._bird1!.existingImageUrls];
      for (final f in _bird1!.localImageFiles) {
        final url = await CloudinaryService.uploadImage(f.path, ring1);
        if (url != null) urls1.add(url);
      }
      if (!mounted) return;
      if (urls1.isEmpty) {
        setState(() => _isSubmitting = false);
        _showError(AppLocalizations.of(context).fshlRfaSwrAltayrAlawl);
        return;
      }
      _bird1UploadedUrls = urls1;
      _bird1UploadedVideoUrl = _bird1!.existingVideoUrl;
      if (_bird1!.localVideoPath != null) {
        _bird1UploadedVideoUrl = await CloudinaryService.uploadVideo(
          _bird1!.localVideoPath!,
          ring1,
        );
        if (!mounted) return;
        // The backend rejects bird creation without a Zajel video, so a
        // failed upload here must stop the flow instead of silently
        // omitting `video_url` and letting the API round-trip fail.
        if (_bird1UploadedVideoUrl == null || _bird1UploadedVideoUrl!.isEmpty) {
          setState(() => _isSubmitting = false);
          _showError(AppLocalizations.of(context).migratedText001);
          return;
        }
      }

      // Upload bird 2 media
      final ring2 = _bird2!.ringNumber.isEmpty ? 'bird2' : _bird2!.ringNumber;
      final urls2 = <String>[..._bird2!.existingImageUrls];
      for (final f in _bird2!.localImageFiles) {
        final url = await CloudinaryService.uploadImage(f.path, ring2);
        if (url != null) urls2.add(url);
      }
      if (!mounted) return;
      if (urls2.isEmpty) {
        setState(() => _isSubmitting = false);
        _showError(AppLocalizations.of(context).fshlRfaSwrAltayrAlthany);
        return;
      }
      _bird2UploadedUrls = urls2;
      _bird2UploadedVideoUrl = _bird2!.existingVideoUrl;
      if (_bird2!.localVideoPath != null) {
        _bird2UploadedVideoUrl = await CloudinaryService.uploadVideo(
          _bird2!.localVideoPath!,
          ring2,
        );
        if (!mounted) return;
        if (_bird2UploadedVideoUrl == null || _bird2UploadedVideoUrl!.isEmpty) {
          setState(() => _isSubmitting = false);
          _showError(AppLocalizations.of(context).migratedText001);
          return;
        }
      }

      // Create bird 1 via BLoC — bird 2 + auction follow in the listener
      _auctionsBloc.add(
        AuctionBirdCreateRequested({
          'name': _bird1!.name,
          'ring_number': _bird1!.ringNumber,
          'gender': _bird1!.gender,
          'colour': _bird1!.colour,
          'breed': _bird1!.breed,
          'notes': _bird1!.notes,
          if (_bird1!.approximatePrice.isNotEmpty)
            'approximate_price': _bird1!.approximatePrice,
          'media_urls': _bird1UploadedUrls,
          if (_bird1UploadedVideoUrl != null &&
              _bird1UploadedVideoUrl!.isNotEmpty)
            'video_url': _bird1UploadedVideoUrl,
          if (_bird1!.birthDateIso != null)
            'birth_date': _bird1!.birthDateIso,
          if (_bird1!.fatherId != null) 'father': _bird1!.fatherId,
          if (_bird1!.motherId != null) 'mother': _bird1!.motherId,
        }),
      );
    } catch (e) {
      // Defensive: CloudinaryService already swallows its own upload errors
      // and returns null, but this still guards against any other
      // unexpected failure in the flow leaving the button stuck spinning.
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showError(resolveErrorMessage(e));
    }
  }

  void _createBird2InBloc() {
    _auctionsBloc.add(
      AuctionBirdCreateRequested({
        'name': _bird2!.name,
        'ring_number': _bird2!.ringNumber,
        'gender': _bird2!.gender,
        'colour': _bird2!.colour,
        'breed': _bird2!.breed,
        'notes': _bird2!.notes,
        if (_bird2!.approximatePrice.isNotEmpty)
          'approximate_price': _bird2!.approximatePrice,
        'media_urls': _bird2UploadedUrls,
        if (_bird2UploadedVideoUrl != null &&
            _bird2UploadedVideoUrl!.isNotEmpty)
          'video_url': _bird2UploadedVideoUrl,
        if (_bird2!.birthDateIso != null) 'birth_date': _bird2!.birthDateIso,
        if (_bird2!.fatherId != null) 'father': _bird2!.fatherId,
        if (_bird2!.motherId != null) 'mother': _bird2!.motherId,
      }),
    );
  }

  void _finishAuction() {
    final payload = AuctionCreatePayload(
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      auctionType: 'pair',
      startTime: _startTime!.toUtc().toIso8601String(),
      endTime: _endTime!.toUtc().toIso8601String(),
      autoExtendEnabled: _autoExtend,
      autoExtendMinutes: _autoExtend
          ? int.tryParse(_autoExtendCtrl.text.trim())
          : null,
      minBidIncrement: _minBidCtrl.text.trim(),
      biddingMode: _isSilentAuction ? 'silent' : 'open',
      raffleEnabled: _raffleEnabled,
      rafflePrizeType: _raffleEnabled ? _rafflePrizeType : null,
      isConditional: _isConditional,
      paymentMethods: _paymentMethods,
      depositTiers: _isConditional
          ? (_depositTiers.toList()..sort())
          : const [],
      failurePolicy: _isConditional ? _failurePolicy : null,
      tags: _tagsCtrl.text.trim().isNotEmpty ? _tagsCtrl.text.trim() : null,
      items: [
        AuctionItemInput(
          birdId: _createdBirdIds[0],
          pairedBirdId: _createdBirdIds[1],
          startingPrice: _startingPriceCtrl.text.trim(),
          silentReservePrice: _isSilentAuction &&
                  _silentReservePriceCtrl.text.trim().isNotEmpty
              ? _silentReservePriceCtrl.text.trim()
              : null,
        ),
      ],
      sellerPackageId: _selectedPackageId,
      thumbnailUrl: _thumbnailUrl,
      visibility: _followersOnly ? 'followers_only' : 'public',
    );
    _auctionsBloc.add(
      AuctionCreateRequested(
        payload,
        rollbackBirdIds: _createdBirdIds.toSet(),
      ),
    );
  }

  Future<void> _pickBird1() async {
    final result = await pickAuctionBird(
      context,
      bloc: _auctionsBloc,
      initialDraft: _bird1,
    );
    if (result != null) setState(() => _bird1 = result);
  }

  Future<void> _pickBird2() async {
    final result = await pickAuctionBird(
      context,
      bloc: _auctionsBloc,
      initialDraft: _bird2,
    );
    if (result != null) setState(() => _bird2 = result);
  }

  Widget _buildStep1() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          if (_bird1 == null) ...[
            Icon(
              Icons.add_circle_outline,
              size: 72,
              color: AppColors.primary.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context).migratedText010,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _pickBird1,
              icon: const Icon(Icons.add),
              label: Text(AppLocalizations.of(context).migratedText011),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ] else ...[
            AcSectionCard(
              title: AppLocalizations.of(context).altayrAlawl,
              children: [
                AcBirdChip(bird: _bird1!),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _pickBird1,
                  icon: const Icon(Icons.swap_horiz),
                  label: Text(AppLocalizations.of(context).change),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          if (_bird2 == null) ...[
            Icon(
              Icons.add_circle_outline,
              size: 72,
              color: AppColors.primary.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 20),
            Text(
              AppLocalizations.of(context).migratedText012,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _pickBird2,
              icon: const Icon(Icons.add),
              label: Text(AppLocalizations.of(context).migratedText013),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ] else ...[
            AcSectionCard(
              title: AppLocalizations.of(context).altayrAlthany,
              children: [
                AcBirdChip(bird: _bird2!),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _pickBird2,
                  icon: const Icon(Icons.swap_horiz),
                  label: Text(AppLocalizations.of(context).change),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AcSectionCard(
          title: AppLocalizations.of(context).auction17,
          children: [
            AcFieldLabel(AppLocalizations.of(context).auctionTitleLabel),
            AcTextInput(
              controller: _titleCtrl,
              hint: AppLocalizations.of(context).auctionTitleHint,
              validator: (v) => v == null || v.isEmpty
                  ? AppLocalizations.of(context).fieldRequiredError
                  : null,
            ),
            const SizedBox(height: 12),
            AcFieldLabel(AppLocalizations.of(context).description),
            AcTextInput(
              controller: _descCtrl,
              hint: AppLocalizations.of(context).auctionDescHint,
              maxLines: 3,
              validator: (v) => v == null || v.isEmpty
                  ? AppLocalizations.of(context).fieldRequiredError
                  : null,
            ),
          ],
        ),
        const SizedBox(height: 16),
        AcSectionCard(
          title: AppLocalizations.of(context).no44,
          children: [
            AcFieldLabel(AppLocalizations.of(context).no45),
            AcThumbnailPicker(
              onUploaded: (url) => setState(() => _thumbnailUrl = url),
              uploadedUrl: _thumbnailUrl,
            ),
          ],
        ),
        const SizedBox(height: 16),
        AcSectionCard(
          title: AppLocalizations.of(context).altwqyt2,
          children: [
            AcFieldLabel(AppLocalizations.of(context).wqtAlbd2),
            AcDateButton(
              hint: AppLocalizations.of(context).akhtrWqtAlbd2,
              onTap: () async {
                final dt = await acPickDateTime(
                  context,
                  _startTime ?? DateTime.now(),
                  isStartTime: true,
                );
                if (dt != null) setState(() => _startTime = dt);
              },
              value: _startTime != null ? acFmtDt(_startTime!) : null,
            ),
            const SizedBox(height: 12),
            AcFieldLabel(AppLocalizations.of(context).no46),
            AcDateButton(
              hint: AppLocalizations.of(context).no47,
              onTap: () async {
                final dt = await acPickDateTime(
                  context,
                  _endTime ?? DateTime.now().add(const Duration(days: 1)),
                );
                if (dt != null) setState(() => _endTime = dt);
              },
              value: _endTime != null ? acFmtDt(_endTime!) : null,
            ),
          ],
        ),
        const SizedBox(height: 16),
        AcSectionCard(
          title: AppLocalizations.of(context).iadadatAlmzayda2,
          children: [
            AcFieldLabel(AppLocalizations.of(context).minimumBid7),
            AcTextInput(
              controller: _minBidCtrl,
              hint: '1.00',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) {
                final val = double.tryParse(v ?? '');
                if (val == null || val <= 0) {
                  return AppLocalizations.of(context).yrjaIdkhalQymaShyha2;
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            AcFieldLabel(AppLocalizations.of(context).alwswmAkhtyary2),
            AcTextInput(
              controller: _tagsCtrl,
              hint: AppLocalizations.of(context).mthalNadrMmyz2,
            ),
          ],
        ),
        const SizedBox(height: 16),
        AcSectionCard(
          title: AppLocalizations.of(context).package,
          children: [
            AcPackageSelector(
              selectedId: _selectedPackageId,
              onSelected: (id) => setState(() {
                _selectedPackageId = id;
                _useFreeAuctionCredit = false;
              }),
              useFreeCredit: _useFreeAuctionCredit,
              onFreeCreditChanged: (v) => setState(() {
                _useFreeAuctionCredit = v;
                if (v) _selectedPackageId = null;
              }),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStep4() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AcSectionCard(
          title: AppLocalizations.of(context).price,
          children: [
            AcFieldLabel(AppLocalizations.of(context).no48),
            AcTextInput(
              controller: _startingPriceCtrl,
              hint: '0.00',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) {
                final val = double.tryParse(v ?? '');
                if (val == null || val <= 0) {
                  return AppLocalizations.of(context).enterValidPrice;
                }
                return null;
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        AcSectionCard(
          title: AppLocalizations.of(context).auctionSettings,
          children: [
            AcAuctionModeSelector(
              value: !_modeChosen
                  ? null
                  : (_isSilentAuction
                      ? 'silent'
                      : (_isConditional ? 'conditional' : 'normal')),
              onChanged: (mode) => setState(() {
                _modeChosen = true;
                _isSilentAuction = mode == 'silent';
                _isConditional = mode == 'conditional';
                if (_isSilentAuction) _autoExtend = false;
              }),
            ),
            if (_isSilentAuction) ...[
              const SizedBox(height: 12),
              AcFieldLabel(AppLocalizations.of(context).silentReservePriceField),
              AcTextInput(
                controller: _silentReservePriceCtrl,
                hint: '0.00',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final reserve = double.tryParse(v.trim());
                  final starting = double.tryParse(_startingPriceCtrl.text.trim());
                  if (reserve != null && starting != null && reserve < starting) {
                    return AppLocalizations.of(context).silentReservePriceTooLowError;
                  }
                  return null;
                },
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        AcSectionCard(
          title: AppLocalizations.of(context).additionalFeaturesTitle,
          children: [
            AcToggleRow(
              label: AppLocalizations.of(context).raffleToggleLabel,
              subtitle: AppLocalizations.of(context).raffleToggleDesc,
              value: _raffleEnabled,
              onChanged: (v) => setState(() {
                _raffleEnabled = v;
                if (!v) _rafflePrizeType = null;
              }),
            ),
            if (_raffleEnabled) ...[
              const SizedBox(height: 10),
              AcFieldLabel(AppLocalizations.of(context).rafflePrizeTypeLabel),
              const SizedBox(height: 6),
              AcRafflePrizeSelector(
                selected: _rafflePrizeType,
                onChanged: (v) => setState(() => _rafflePrizeType = v),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        AcSectionCard(
          title: AppLocalizations.of(context).altmdydAltlqayy2,
          children: [
            AcToggleRow(
              label: AppLocalizations.of(context).autoExtend,
              subtitle: AppLocalizations.of(context).no49,
              value: _autoExtend,
              onChanged: _isSilentAuction
                  ? null
                  : (v) => setState(() => _autoExtend = v),
            ),
            if (_autoExtend) ...[
              const SizedBox(height: 12),
              AcFieldLabel(AppLocalizations.of(context).mdaAltmdydBaldqayq2),
              AcTextInput(
                controller: _autoExtendCtrl,
                hint: '5',
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (!_autoExtend) return null;
                  final minutes = int.tryParse(v?.trim() ?? '') ?? 0;
                  if (minutes < 3 || minutes > 5) {
                    return AppLocalizations.of(context).almhlaYjbAnTkwnByn4;
                  }
                  return null;
                },
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        AcSectionCard(
          title: AppLocalizations.of(context).shrwtAldfa2,
          children: [
            if (_isConditional) ...[
              AcDepositTiersSelector(
                selected: _depositTiers,
                onChanged: (tiers) => setState(() => _depositTiers = tiers),
              ),
              const SizedBox(height: 12),
              AcFailurePolicySelector(
                value: _failurePolicy,
                onChanged: (policy) => setState(() => _failurePolicy = policy),
              ),
            ] else ...[
              Text(
                AppLocalizations.of(context).migratedText008,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
            const SizedBox(height: 12),
            AcPaymentMethodsSection(
              onChanged: (methods) => setState(() => _paymentMethods = methods),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AcSectionCard(
          title: AppLocalizations.of(context).roomPrivacyTitle,
          children: [
            AcToggleRow(
              label: AppLocalizations.of(context).roomPrivacyToggleLabel,
              subtitle: AppLocalizations.of(context).roomPrivacyToggleSubtitle,
              value: _followersOnly,
              onChanged: (v) => setState(() => _followersOnly = v),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStepContent() {
    switch (_step) {
      case 1:
        return _buildStep1();
      case 2:
        return _buildStep2();
      case 3:
        return _buildStep3();
      case 4:
        return _buildStep4();
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocProvider.value(
      value: _auctionsBloc,
      child: BlocConsumer<AuctionsBloc, AuctionsState>(
        listenWhen: (prev, curr) =>
            _isSubmitting &&
            (prev.createdBird?.id != curr.createdBird?.id ||
                prev.birdCreateError != curr.birdCreateError ||
                prev.createError != curr.createError ||
                prev.createdAuction != curr.createdAuction),
        listener: (context, state) {
          if (_isSubmitting &&
              state.createdBird != null &&
              !state.isCreatingBird) {
            final birdId = state.createdBird!.id;
            if (!_createdBirdIds.contains(birdId)) {
              _createdBirdIds.add(birdId);
              if (_createdBirdIds.length == 1) {
                _createBird2InBloc();
              } else {
                _finishAuction();
              }
            }
          }
          if (_isSubmitting && state.birdCreateError != null) {
            setState(() {
              _isSubmitting = false;
            });
            _rollbackCreatedBirds();
            _showError(state.birdCreateError!);
          }
          if (_isSubmitting && state.createError != null) {
            setState(() {
              _isSubmitting = false;
              _createdBirdIds.clear();
            });
            _showError(state.createError!);
          }
          if (state.createdAuction != null) {
            showAuctionCreatedModal(context);
          }
        },
        builder: (context, state) {
          final isLoading = _isSubmitting || state.isCreating;
          return Scaffold(
            appBar: PPWAppBar(
              title: AppLocalizations.of(context).pairType5,
              showCartAction: false,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios),
                onPressed: () {
                  if (_step > 1) {
                    setState(() => _step--);
                  } else {
                    Navigator.pop(context);
                  }
                },
              ),
            ),
            body: Column(
              children: [
                AcStepIndicator(
                  current: _step,
                  labels: [
                    AppLocalizations.of(context).altayrAlawl2,
                    AppLocalizations.of(context).altayrAlthany2,
                    l.details,
                    AppLocalizations.of(context).alasaar,
                  ],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: _buildStepContent(),
                  ),
                ),
                AcBottomBar(
                  isLoading: isLoading,
                  onNext: _onNext,
                  isLastStep: _step == _totalSteps,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
