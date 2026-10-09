import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/error/error_message_resolver.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/auction_bird_draft.dart';
import '../../model/auction_create_payload.dart';
import '../../viewmodel/auctions_bloc.dart';
import '../widgets/auction_bird_source_picker.dart';
import '../widgets/auction_create_widgets.dart';

class AuctionCreateSinglePage extends StatefulWidget {
  const AuctionCreateSinglePage({super.key});

  @override
  State<AuctionCreateSinglePage> createState() =>
      _AuctionCreateSinglePageState();
}

class _AuctionCreateSinglePageState extends State<AuctionCreateSinglePage> {
  late final AuctionsBloc _auctionsBloc;

  int _step = 1;

  final _formKey1 = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();

  AuctionBirdDraft? _birdDraft;
  DateTime? _startTime;
  DateTime? _endTime;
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

  final _startingPriceCtrl = TextEditingController();
  final _minBidCtrl = TextEditingController(text: '1.00');
  final _descCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();
  final _autoExtendMinutesCtrl = TextEditingController();
  final _silentReservePriceCtrl = TextEditingController();

  bool _isSubmitting = false;
  bool _waitingForBird = false;

  @override
  void initState() {
    super.initState();
    _auctionsBloc = sl<AuctionsBloc>();
  }

  @override
  void dispose() {
    _auctionsBloc.close();
    _startingPriceCtrl.dispose();
    _minBidCtrl.dispose();
    _descCtrl.dispose();
    _tagsCtrl.dispose();
    _autoExtendMinutesCtrl.dispose();
    _silentReservePriceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickBird() async {
    final result = await pickAuctionBird(
      context,
      bloc: _auctionsBloc,
      initialDraft: _birdDraft,
    );
    if (result != null) setState(() => _birdDraft = result);
  }

  bool _validateStep1() {
    if (!(_formKey1.currentState?.validate() ?? false)) return false;
    if (_birdDraft == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).migratedText018)),
      );
      return false;
    }
    if ((double.tryParse(_startingPriceCtrl.text.trim()) ?? 0) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).migratedText019)),
      );
      return false;
    }
    return true;
  }

  bool _validateStep2() {
    if (!(_formKey2.currentState?.validate() ?? false)) return false;
    if (!_modeChosen) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).auctionModeRequiredError),
        ),
      );
      return false;
    }
    if (_descCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).yrjaIdkhalAlwsf2)),
      );
      return false;
    }
    final now = DateTime.now();
    if (_startTime == null || _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).migratedText020)),
      );
      return false;
    }
    if (!_startTime!.isAfter(now)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).migratedText021)),
      );
      return false;
    }
    if (!_endTime!.isAfter(_startTime!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).migratedText022)),
      );
      return false;
    }
    if ((double.tryParse(_minBidCtrl.text.trim()) ?? 0) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).pleaseEnterValidMinBid),
        ),
      );
      return false;
    }
    if (_isConditional) {
      if (_depositTiers.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).yrjaAkhtyarMdaSdadAlarbwn3,
            ),
          ),
        );
        return false;
      }
      if (_failurePolicy == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).yrjaThdydAlijraAndAdm3),
          ),
        );
        return false;
      }
    }
    if (_paymentMethods.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).add13)),
      );
      return false;
    }
    if (_raffleEnabled && _rafflePrizeType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).rafflePrizeTypeRequiredError,
          ),
        ),
      );
      return false;
    }
    if (_selectedPackageId == null && !_useFreeAuctionCredit) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).noActivePackageWarning),
        ),
      );
      return false;
    }
    return true;
  }

  void _onNext() {
    if (_step == 1) {
      if (_validateStep1()) setState(() => _step = 2);
    } else {
      if (_validateStep2()) _submit();
    }
  }

  Future<void> _submit() async {
    final draft = _birdDraft!;
    setState(() => _isSubmitting = true);

    try {
      final ring = draft.ringNumber.isEmpty ? 'bird' : draft.ringNumber;

      final List<String> mediaUrls = List<String>.from(
        draft.existingImageUrls,
      );
      for (final file in draft.localImageFiles) {
        final url = await CloudinaryService.uploadImage(file.path, ring);
        if (url != null) mediaUrls.add(url);
      }
      if (!mounted) return;

      if (mediaUrls.isEmpty) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).migratedText023),
          ),
        );
        return;
      }

      // The backend rejects bird creation without a Zajel video, so a failed
      // upload here must stop the flow with a clear message instead of
      // silently omitting `video_url` and letting the API round-trip fail.
      String? videoUrl = draft.existingVideoUrl;
      if (draft.localVideoPath != null) {
        videoUrl = await CloudinaryService.uploadVideo(
          draft.localVideoPath!,
          ring,
        );
        if (!mounted) return;
        if (videoUrl == null || videoUrl.isEmpty) {
          setState(() => _isSubmitting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).migratedText001),
            ),
          );
          return;
        }
      }

      _waitingForBird = true;
      _auctionsBloc.add(
        AuctionBirdCreateRequested({
          'name': draft.name,
          'ring_number': draft.ringNumber,
          'gender': draft.gender,
          'colour': draft.colour,
          'breed': draft.breed,
          'notes': draft.notes,
          if (draft.approximatePrice.isNotEmpty)
            'approximate_price': draft.approximatePrice,
          'media_urls': mediaUrls,
          if (videoUrl != null && videoUrl.isNotEmpty) 'video_url': videoUrl,
          if (draft.birthDateIso != null) 'birth_date': draft.birthDateIso,
          if (draft.fatherId != null) 'father': draft.fatherId,
          if (draft.motherId != null) 'mother': draft.motherId,
        }),
      );
    } catch (e) {
      // Defensive: CloudinaryService already swallows its own upload errors
      // and returns null, but this still guards against any other
      // unexpected failure in the flow leaving the button stuck spinning.
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(resolveErrorMessage(e)),
          backgroundColor: Colors.red,
        ),
      );
    }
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
          if (_waitingForBird &&
              state.createdBird != null &&
              !state.isCreatingBird) {
            _waitingForBird = false;
            final bird = state.createdBird!;
            _auctionsBloc.add(
              AuctionCreateRequested(
                AuctionCreatePayload(
                  title: '${_birdDraft!.name} - ${_birdDraft!.ringNumber}',
                  description: _descCtrl.text.trim(),
                  auctionType: 'single',
                  startTime: _startTime!.toUtc().toIso8601String(),
                  endTime: _endTime!.toUtc().toIso8601String(),
                  autoExtendEnabled: _autoExtend,
                  autoExtendMinutes: _autoExtend
                      ? int.tryParse(_autoExtendMinutesCtrl.text.trim())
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
                  tags: _tagsCtrl.text.trim().isNotEmpty
                      ? _tagsCtrl.text.trim()
                      : null,
                  items: [
                    AuctionItemInput(
                      birdId: bird.id,
                      startingPrice: _startingPriceCtrl.text.trim(),
                      silentReservePrice: _isSilentAuction &&
                              _silentReservePriceCtrl.text.trim().isNotEmpty
                          ? _silentReservePriceCtrl.text.trim()
                          : null,
                    ),
                  ],
                  sellerPackageId: _selectedPackageId,
                  thumbnailUrl: bird.thumbnailUrl ?? '',
                  visibility: _followersOnly ? 'followers_only' : 'public',
                ),
                rollbackBirdIds: {bird.id},
              ),
            );
          }
          if (state.birdCreateError != null && _isSubmitting) {
            setState(() {
              _isSubmitting = false;
              _waitingForBird = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.birdCreateError!),
                backgroundColor: Colors.red,
              ),
            );
          }
          if (state.createError != null && _isSubmitting) {
            setState(() => _isSubmitting = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.createError!),
                backgroundColor: Colors.red,
              ),
            );
          }
          if (state.createdAuction != null) {
            showAuctionCreatedModal(context);
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppColors.pageBackground,
            appBar: PPWAppBar(
              title: AppLocalizations.of(context).singleType2,
              showCartAction: false,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  if (_step > 1) {
                    setState(() => _step -= 1);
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
                  labels: [AppLocalizations.of(context).altayr, l.settings],
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: _step == 1 ? _buildStep1() : _buildStep2(),
                  ),
                ),
                AcBottomBar(
                  isLoading: _isSubmitting,
                  onNext: _onNext,
                  isLastStep: _step == 2,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStep1() {
    return Form(
      key: _formKey1,
      child: Column(
        children: [
          AcSectionCard(
            title: AppLocalizations.of(context).altayr2,
            trailing: null,
            children: [
              if (_birdDraft == null)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _pickBird,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(AppLocalizations.of(context).addBirdLabel),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(child: AcBirdChip(bird: _birdDraft!)),
                    TextButton(
                      onPressed: _pickBird,
                      child: Text(
                        AppLocalizations.of(context).change,
                        style: TextStyle(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          AcSectionCard(
            title: AppLocalizations.of(context).no60,
            trailing: null,
            children: [
              AcFieldLabel(AppLocalizations.of(context).no61),
              AcTextInput(
                controller: _startingPriceCtrl,
                hint: '0.00',
                maxLines: 1,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return AppLocalizations.of(context).fieldRequiredError;
                  }
                  if ((double.tryParse(v.trim()) ?? 0) <= 0) {
                    return AppLocalizations.of(context).yrjaIdkhalQymaShyha4;
                  }
                  return null;
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return Form(
      key: _formKey2,
      child: Column(
        children: [
          AcSectionCard(
            title: AppLocalizations.of(context).auction17,
            trailing: null,
            children: [
              AcFieldLabel(AppLocalizations.of(context).description),
              AcTextInput(
                controller: _descCtrl,
                hint: AppLocalizations.of(context).auctionDescHint,
                maxLines: 3,
                validator: (v) => v == null || v.trim().isEmpty
                    ? AppLocalizations.of(context).yrjaIdkhalAlwsf2
                    : null,
              ),
            ],
          ),
          AcSectionCard(
            title: AppLocalizations.of(context).altwqyt4,
            trailing: null,
            children: [
              AcFieldLabel(AppLocalizations.of(context).wqtAlbdaya),
              AcDateButton(
                hint: AppLocalizations.of(context).akhtrWqtAlbdaya,
                value: _startTime != null ? acFmtDt(_startTime!) : null,
                onTap: () async {
                  final picked = await acPickDateTime(
                    context,
                    _startTime ?? DateTime.now(),
                    isStartTime: true,
                  );
                  if (picked != null) setState(() => _startTime = picked);
                },
              ),
              const SizedBox(height: 12),
              AcFieldLabel(AppLocalizations.of(context).wqtAlnhaya),
              AcDateButton(
                hint: AppLocalizations.of(context).akhtrWqtAlnhaya,
                value: _endTime != null ? acFmtDt(_endTime!) : null,
                onTap: () async {
                  final picked = await acPickDateTime(
                    context,
                    _endTime ?? DateTime.now().add(const Duration(days: 1)),
                  );
                  if (picked != null) setState(() => _endTime = picked);
                },
              ),
            ],
          ),
          AcSectionCard(
            title: AppLocalizations.of(context).iadadatAlmzayda4,
            trailing: null,
            children: [
              AcFieldLabel(AppLocalizations.of(context).minBidField),
              AcTextInput(
                controller: _minBidCtrl,
                hint: '1.00',
                maxLines: 1,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return AppLocalizations.of(context).fieldRequiredError;
                  }
                  if ((double.tryParse(v.trim()) ?? 0) <= 0) {
                    return AppLocalizations.of(context).yrjaIdkhalQymaShyha5;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              AcFieldLabel(AppLocalizations.of(context).alwswmAkhtyary4),
              AcTextInput(
                controller: _tagsCtrl,
                hint: AppLocalizations.of(context).mthalNadrSrya,
                maxLines: 1,
                keyboardType: TextInputType.text,
                validator: null,
              ),
            ],
          ),
          AcSectionCard(
            title: AppLocalizations.of(context).auctionSettings,
            trailing: null,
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
          AcSectionCard(
            title: AppLocalizations.of(context).additionalFeaturesTitle,
            trailing: null,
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
          AcSectionCard(
            title: AppLocalizations.of(context).altmdydAltlqayy4,
            trailing: null,
            children: [
              AcToggleRow(
                label: AppLocalizations.of(context).autoExtend,
                subtitle: AppLocalizations.of(context).auction25,
                value: _autoExtend,
                onChanged: _isSilentAuction
                    ? null
                    : (v) => setState(() => _autoExtend = v),
              ),
              if (_autoExtend) ...[
                const SizedBox(height: 12),
                AcFieldLabel(AppLocalizations.of(context).mdaAltmdydBaldqayq4),
                AcTextInput(
                  controller: _autoExtendMinutesCtrl,
                  hint: '5',
                  maxLines: 1,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (_autoExtend) {
                      if (v == null || v.trim().isEmpty) {
                        return AppLocalizations.of(context).fieldRequiredError;
                      }
                      final minutes = int.tryParse(v.trim()) ?? 0;
                      if (minutes < 3 || minutes > 5) {
                        return AppLocalizations.of(context).almhlaYjbAnTkwnByn7;
                      }
                    }
                    return null;
                  },
                ),
              ],
            ],
          ),
          AcSectionCard(
            title: AppLocalizations.of(context).auction26,
            trailing: null,
            children: [
              if (_isConditional) ...[
                AcDepositTiersSelector(
                  selected: _depositTiers,
                  onChanged: (tiers) => setState(() => _depositTiers = tiers),
                ),
                const SizedBox(height: 12),
                AcFailurePolicySelector(
                  value: _failurePolicy,
                  onChanged: (policy) =>
                      setState(() => _failurePolicy = policy),
                ),
              ] else ...[
                Text(
                  AppLocalizations.of(context).migratedText008,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              AcPaymentMethodsSection(
                onChanged: (methods) =>
                    setState(() => _paymentMethods = methods),
              ),
            ],
          ),
          AcSectionCard(
            title: AppLocalizations.of(context).roomPrivacyTitle,
            trailing: null,
            children: [
              AcToggleRow(
                label: AppLocalizations.of(context).roomPrivacyToggleLabel,
                subtitle: AppLocalizations.of(context).roomPrivacyToggleSubtitle,
                value: _followersOnly,
                onChanged: (v) => setState(() => _followersOnly = v),
              ),
            ],
          ),
          AcSectionCard(
            title: AppLocalizations.of(context).package,
            trailing: null,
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
      ),
    );
  }
}
