import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/error_message_resolver.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../races/model/race_model.dart';
import '../../../races/model/races_repository.dart';
import '../../../races/view/widgets/race_rank_badge.dart';
import '../../model/auction_bird_draft.dart';
import '../../model/auction_create_payload.dart';
import '../../viewmodel/auctions_bloc.dart';
import '../widgets/auction_bird_source_picker.dart';
import '../widgets/auction_create_widgets.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

class _BirdEntry {
  final AuctionBirdDraft draft;
  final TextEditingController priceCtrl;
  // المزاد الصامت only — this item's secret reserve price.
  final TextEditingController reserveCtrl;
  String? priceError;

  // Filled during the upload phase of _submit()
  List<String> uploadedMediaUrls = [];
  String? uploadedVideoUrl;

  // Previous race results for this bird's ring number (req #3), fetched
  // right after the bird is added.
  bool loadingHistory = true;
  List<RaceResultModel> pastResults = [];

  RaceResultModel? get bestResult => pastResults.isEmpty
      ? null
      : pastResults.reduce((a, b) => a.rank <= b.rank ? a : b);

  _BirdEntry({required this.draft, String initialPrice = ''})
    : priceCtrl = TextEditingController(text: initialPrice),
      reserveCtrl = TextEditingController();

  void dispose() {
    priceCtrl.dispose();
    reserveCtrl.dispose();
  }
}

class AuctionCreateRacingPage extends StatefulWidget {
  const AuctionCreateRacingPage({super.key});

  @override
  State<AuctionCreateRacingPage> createState() =>
      _AuctionCreateRacingPageState();
}

class _AuctionCreateRacingPageState extends State<AuctionCreateRacingPage> {
  late final AuctionsBloc _auctionsBloc;
  final RacesRepository _racesRepository = sl<RacesRepository>();

  int _step = 1;
  static const int _totalSteps = 3;

  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  final TextEditingController _minBidCtrl = TextEditingController(text: '1.00');
  final TextEditingController _tagsCtrl = TextEditingController();
  final TextEditingController _autoExtendCtrl = TextEditingController(
    text: '5',
  );

  String? _thumbnailUrl;
  DateTime? _startTime;
  DateTime? _endTime;
  final List<_BirdEntry> _birds = [];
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

  bool _isSubmitting = false;
  // IDs collected as birds are sequentially created
  final List<int> _createdBirdIds = [];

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
    _autoExtendCtrl.dispose();
    for (final e in _birds) {
      e.dispose();
    }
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

  bool _validateStep1() {
    if (_titleCtrl.text.trim().isEmpty) {
      _showError(AppLocalizations.of(context).pleaseEnterAuctionTitle);
      return false;
    }
    if (_descCtrl.text.trim().isEmpty) {
      _showError(AppLocalizations.of(context).yrjaIdkhalAlwsf3);
      return false;
    }
    if (_thumbnailUrl == null) {
      _showError(AppLocalizations.of(context).no50);
      return false;
    }
    if (_startTime == null || _endTime == null) {
      _showError(AppLocalizations.of(context).no51);
      return false;
    }
    if (!_endTime!.isAfter(_startTime!)) {
      _showError(AppLocalizations.of(context).no52);
      return false;
    }
    if ((double.tryParse(_minBidCtrl.text.trim()) ?? 0) <= 0) {
      _showError(AppLocalizations.of(context).minimumBid8);
      return false;
    }
    return true;
  }

  bool _validateStep2() {
    if (_birds.length < 2) {
      _showError(AppLocalizations.of(context).add12);
      return false;
    }
    final ringNumbers = _birds.map((e) => e.draft.ringNumber.trim()).toList();
    final uniqueRingNumbers = ringNumbers.toSet();
    if (uniqueRingNumbers.length != ringNumbers.length) {
      _showError(AppLocalizations.of(context).no53);
      return false;
    }
    bool allValid = true;
    setState(() {
      for (final entry in _birds) {
        final price = double.tryParse(entry.priceCtrl.text.trim()) ?? 0;
        entry.priceError = price <= 0
            ? AppLocalizations.of(context).enterValidPrice
            : null;
        if (price <= 0) allValid = false;
      }
    });
    if (!allValid) {
      _showError(AppLocalizations.of(context).yrjaIdkhalAsaarShyhaLjmya2);
    }
    return allValid;
  }

  bool _validateStep3() {
    if (!_modeChosen) {
      _showError(AppLocalizations.of(context).auctionModeRequiredError);
      return false;
    }
    if (_autoExtend) {
      final minutes = int.tryParse(_autoExtendCtrl.text.trim()) ?? 0;
      if (minutes < 3 || minutes > 5) {
        _showError(AppLocalizations.of(context).almhlaYjbAnTkwnByn5);
        return false;
      }
    }
    if (_isConditional) {
      if (_depositTiers.isEmpty) {
        _showError(AppLocalizations.of(context).yrjaAkhtyarMdaSdadAlarbwn3);
        return false;
      }
      if (_failurePolicy == null) {
        _showError(AppLocalizations.of(context).yrjaThdydAlijraAndAdm3);
        return false;
      }
    }
    if (_paymentMethods.isEmpty) {
      _showError(AppLocalizations.of(context).add13);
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
    // in step 1 — birds/media are added in the steps since then and can
    // take long enough for the previously-picked start time to lapse.
    if (_startTime != null && !_startTime!.isAfter(DateTime.now())) {
      _showError(AppLocalizations.of(context).migratedText021);
      return false;
    }
    return true;
  }

  void _onNext() {
    if (_step == 1 && !_validateStep1()) return;
    if (_step == 2 && !_validateStep2()) return;
    if (_step == 3 && !_validateStep3()) return;
    if (_step < _totalSteps) {
      setState(() => _step++);
    } else {
      _submit();
    }
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);

    try {
      // Upload media for each bird
      for (final entry in _birds) {
        final ring = entry.draft.ringNumber.isEmpty
            ? 'bird'
            : entry.draft.ringNumber;
        final List<String> urls = [...entry.draft.existingImageUrls];
        for (final file in entry.draft.localImageFiles) {
          final url = await CloudinaryService.uploadImage(file.path, ring);
          if (url != null) urls.add(url);
        }
        if (!mounted) return;
        if (urls.isEmpty) {
          setState(() => _isSubmitting = false);
          _showError(
            AppLocalizations.of(context).fshlRfaSwrTayr2(entry.draft.name),
          );
          return;
        }
        entry.uploadedMediaUrls = urls;
        entry.uploadedVideoUrl = entry.draft.existingVideoUrl;

        if (entry.draft.localVideoPath != null) {
          entry.uploadedVideoUrl = await CloudinaryService.uploadVideo(
            entry.draft.localVideoPath!,
            ring,
          );
          if (!mounted) return;
          // The backend rejects bird creation without a Zajel video, so a
          // failed upload here must stop the flow instead of silently
          // omitting `video_url` and letting the API round-trip fail.
          if (entry.uploadedVideoUrl == null ||
              entry.uploadedVideoUrl!.isEmpty) {
            setState(() => _isSubmitting = false);
            _showError(AppLocalizations.of(context).migratedText001);
            return;
          }
        }
      }

      // All uploads done — start sequential bird creation
      _createdBirdIds.clear();
      _createNextBird();
    } catch (e) {
      // Defensive: CloudinaryService already swallows its own upload errors
      // and returns null, but this still guards against any other
      // unexpected failure in the flow leaving the button stuck spinning.
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showError(resolveErrorMessage(e));
    }
  }

  void _createNextBird() {
    final entry = _birds[_createdBirdIds.length];
    _auctionsBloc.add(
      AuctionBirdCreateRequested({
        'name': entry.draft.name,
        'ring_number': entry.draft.ringNumber,
        'gender': entry.draft.gender,
        'colour': entry.draft.colour,
        'breed': entry.draft.breed,
        'notes': entry.draft.notes,
        if (entry.draft.classification.isNotEmpty)
          'classification': entry.draft.classification,
        if (entry.draft.approximatePrice.isNotEmpty)
          'approximate_price': entry.draft.approximatePrice,
        if (entry.draft.raceRecords.isNotEmpty)
          'race_records': entry.draft.raceRecords
              .map((r) => r.toJson())
              .toList(),
        'media_urls': entry.uploadedMediaUrls,
        if (entry.uploadedVideoUrl != null &&
            entry.uploadedVideoUrl!.isNotEmpty)
          'video_url': entry.uploadedVideoUrl,
        if (entry.draft.birthDateIso != null)
          'birth_date': entry.draft.birthDateIso,
        if (entry.draft.fatherId != null) 'father': entry.draft.fatherId,
        if (entry.draft.motherId != null) 'mother': entry.draft.motherId,
      }),
    );
  }

  AuctionCreatePayload _buildPayload(List<AuctionItemInput> items) {
    return AuctionCreatePayload(
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      auctionType: 'racing',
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
      items: items,
      sellerPackageId: _selectedPackageId,
      thumbnailUrl: _thumbnailUrl,
      visibility: _followersOnly ? 'followers_only' : 'public',
    );
  }

  Future<void> _addBird() async {
    final result = await pickAuctionBird(
      context,
      bloc: _auctionsBloc,
      showRacingFields: true,
    );
    if (result == null) return;
    final entry = _BirdEntry(draft: result);
    setState(() {
      _birds.add(entry);
      // req #4 — order race birds by seller-assigned classification
      _birds.sort(
        (a, b) => a.draft.classification.compareTo(b.draft.classification),
      );
    });
    _loadHistoryFor(entry);
  }

  Future<void> _loadHistoryFor(_BirdEntry entry) async {
    final result = await _racesRepository.searchResults(
      birdRingNumber: entry.draft.ringNumber,
    );
    if (!mounted) return;
    setState(() {
      entry.loadingHistory = false;
      entry.pastResults = result.fold((_) => [], (page) => page.results);
    });
  }

  void _removeBird(int index) {
    setState(() {
      _birds[index].dispose();
      _birds.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocProvider.value(
      value: _auctionsBloc,
      child: BlocConsumer<AuctionsBloc, AuctionsState>(
        listenWhen: (p, c) =>
            p.createdBird?.id != c.createdBird?.id ||
            p.birdCreateError != c.birdCreateError ||
            p.createError != c.createError ||
            p.createdAuction != c.createdAuction,
        listener: (context, state) {
          if (_isSubmitting &&
              state.createdBird != null &&
              !state.isCreatingBird) {
            final birdId = state.createdBird!.id;
            if (!_createdBirdIds.contains(birdId)) {
              _createdBirdIds.add(birdId);

              if (_createdBirdIds.length < _birds.length) {
                _createNextBird();
              } else {
                final items = List.generate(
                  _birds.length,
                  (i) => AuctionItemInput(
                    birdId: _createdBirdIds[i],
                    startingPrice: _birds[i].priceCtrl.text.trim(),
                    silentReservePrice: _isSilentAuction &&
                            _birds[i].reserveCtrl.text.trim().isNotEmpty
                        ? _birds[i].reserveCtrl.text.trim()
                        : null,
                  ),
                );
                _auctionsBloc.add(
                  AuctionCreateRequested(
                    _buildPayload(items),
                    rollbackBirdIds: _createdBirdIds.toSet(),
                  ),
                );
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
          return Scaffold(
            backgroundColor: AppColors.pageBackground,
            appBar: PPWAppBar(
              title: AppLocalizations.of(context).racingType6,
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
                    l.details,
                    AppLocalizations.of(context).racingType7,
                    l.settings,
                  ],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: _buildStepContent(),
                  ),
                ),
                AcBottomBar(
                  isLoading: _isSubmitting,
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

  Widget _buildStepContent() {
    switch (_step) {
      case 1:
        return _buildStep1();
      case 2:
        return _buildStep2();
      case 3:
        return _buildStep3();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AcSectionCard(
          title: AppLocalizations.of(context).auction21,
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
          title: AppLocalizations.of(context).no54,
          children: [
            AcFieldLabel(AppLocalizations.of(context).no55),
            AcThumbnailPicker(
              onUploaded: (url) => setState(() => _thumbnailUrl = url),
              uploadedUrl: _thumbnailUrl,
            ),
          ],
        ),
        const SizedBox(height: 16),
        AcSectionCard(
          title: AppLocalizations.of(context).altwqyt3,
          children: [
            AcFieldLabel(AppLocalizations.of(context).wqtAlbd3),
            AcDateButton(
              hint: AppLocalizations.of(context).akhtrWqtAlbd3,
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
            AcFieldLabel(AppLocalizations.of(context).no56),
            AcDateButton(
              hint: AppLocalizations.of(context).no57,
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
          title: AppLocalizations.of(context).iadadatAlmzayda3,
          children: [
            AcFieldLabel(AppLocalizations.of(context).minimumBid9),
            AcTextInput(
              controller: _minBidCtrl,
              hint: '1.00',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) {
                if ((double.tryParse(v ?? '') ?? 0) <= 0) {
                  return AppLocalizations.of(context).yrjaIdkhalQymaShyha3;
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            AcFieldLabel(AppLocalizations.of(context).alwswmAkhtyary3),
            AcTextInput(
              controller: _tagsCtrl,
              hint: AppLocalizations.of(context).racingType8,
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

  Widget _buildStep2() {
    if (_birds.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 60),
            Icon(
              Icons.flutter_dash,
              size: 64,
              color: AppColors.primary.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context).migratedText014,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context).migratedText015,
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _addBird,
              icon: const Icon(Icons.add),
              label: Text(AppLocalizations.of(context).migratedText016),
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
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _birds.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final entry = _birds[index];
            return AcSectionCard(
              title: AppLocalizations.of(context).tayr2(index + 1),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => _removeBird(index),
              ),
              children: [
                AcBirdChip(bird: entry.draft),
                const SizedBox(height: 10),
                _RaceHistorySummary(entry: entry),
                const SizedBox(height: 12),
                AcFieldLabel(AppLocalizations.of(context).no58),
                AcTextInput(
                  controller: entry.priceCtrl,
                  hint: '0.00',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (v) {
                    if ((double.tryParse(v ?? '') ?? 0) <= 0) {
                      return AppLocalizations.of(context).enterValidPrice;
                    }
                    return null;
                  },
                ),
                if (entry.priceError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      entry.priceError!,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: _addBird,
          icon: const Icon(Icons.add),
          label: Text(AppLocalizations.of(context).migratedText016),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: BorderSide(color: AppColors.primary),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
            if (_isSilentAuction && _birds.isNotEmpty) ...[
              const SizedBox(height: 12),
              AcFieldLabel(AppLocalizations.of(context).silentReservePriceField),
              const SizedBox(height: 6),
              ..._birds.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.draft.name,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      AcTextInput(
                        controller: entry.reserveCtrl,
                        hint: '0.00',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return null;
                          final reserve = double.tryParse(v.trim());
                          final starting = double.tryParse(
                            entry.priceCtrl.text.trim(),
                          );
                          if (reserve != null &&
                              starting != null &&
                              reserve < starting) {
                            return AppLocalizations.of(
                              context,
                            ).silentReservePriceTooLowError;
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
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
          title: AppLocalizations.of(context).altmdydAltlqayy3,
          children: [
            AcToggleRow(
              label: AppLocalizations.of(context).autoExtend,
              subtitle: AppLocalizations.of(context).no59,
              value: _autoExtend,
              onChanged: _isSilentAuction
                  ? null
                  : (v) => setState(() => _autoExtend = v),
            ),
            if (_autoExtend) ...[
              const SizedBox(height: 12),
              AcFieldLabel(AppLocalizations.of(context).mdaAltmdydBaldqayq3),
              AcTextInput(
                controller: _autoExtendCtrl,
                hint: '5',
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (!_autoExtend) return null;
                  final minutes = int.tryParse(v?.trim() ?? '') ?? 0;
                  if (minutes < 3 || minutes > 5) {
                    return AppLocalizations.of(context).almhlaYjbAnTkwnByn6;
                  }
                  return null;
                },
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        AcSectionCard(
          title: AppLocalizations.of(context).shrwtAldfa3,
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
}

// ── Per-bird race-history summary (req #3) ──────────────────────────────────────

class _RaceHistorySummary extends StatelessWidget {
  const _RaceHistorySummary({required this.entry});

  final _BirdEntry entry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (entry.loadingHistory) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 4),
        child: SizedBox(
          height: 16,
          width: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    final best = entry.bestResult;
    final manualCount = entry.draft.raceRecords.length;
    final classification = entry.draft.classification;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (best != null)
          Row(
            children: [
              RaceRankBadge(rank: best.rank, size: 22),
              const SizedBox(width: 8),
              Text(
                localizedText(
                  ar: 'أفضل ترتيب رسمي: #${best.rank} — ${entry.pastResults.length} سباق مسجل',
                  en: 'Best official standings: #${best.rank} — ${entry.pastResults.length} registered race',
                ),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          )
        else
          Text(
            l.migratedText017,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        if (manualCount > 0) ...[
          const SizedBox(height: 4),
          Text(
            localizedText(
              ar: 'سجل سباقات أدخله البائع: $manualCount',
              en: 'Race record entered by seller: $manualCount',
            ),
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
        if (classification.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            localizedText(
              ar: 'التصنيف: $classification',
              en: 'Category: $classification',
            ),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ],
    );
  }
}
