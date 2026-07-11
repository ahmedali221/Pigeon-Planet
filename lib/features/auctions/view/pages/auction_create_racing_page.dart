import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../races/model/race_model.dart';
import '../../../races/model/races_repository.dart';
import '../../../races/view/widgets/race_rank_badge.dart';
import '../../model/auction_bird_draft.dart';
import '../../model/auction_create_payload.dart';
import '../../viewmodel/auctions_bloc.dart';
import '../widgets/auction_create_widgets.dart';
import 'auction_bird_form_page.dart';

class _BirdEntry {
  final AuctionBirdDraft draft;
  final TextEditingController priceCtrl;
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
    : priceCtrl = TextEditingController(text: initialPrice);

  void dispose() {
    priceCtrl.dispose();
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
  final TextEditingController _paymentDeadlineDaysCtrl =
      TextEditingController();

  String? _thumbnailUrl;
  DateTime? _startTime;
  DateTime? _endTime;
  final List<_BirdEntry> _birds = [];
  bool _autoExtend = false;
  bool _isConditional = false;
  Map<String, String> _paymentMethods = {};
  Set<int> _depositTiers = {};
  String? _failurePolicy;
  int? _selectedPackageId;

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
    _paymentDeadlineDaysCtrl.dispose();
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

  bool _validateStep1() {
    if (_titleCtrl.text.trim().isEmpty) {
      _showError('يرجى إدخال عنوان المزاد');
      return false;
    }
    if (_descCtrl.text.trim().isEmpty) {
      _showError('يرجى إدخال الوصف');
      return false;
    }
    if (_thumbnailUrl == null) {
      _showError('يرجى رفع صورة الغلاف');
      return false;
    }
    if (_startTime == null || _endTime == null) {
      _showError('يرجى تحديد وقتي البدء والانتهاء');
      return false;
    }
    if (!_endTime!.isAfter(_startTime!)) {
      _showError('يجب أن يكون وقت الانتهاء بعد وقت البدء');
      return false;
    }
    if ((double.tryParse(_minBidCtrl.text.trim()) ?? 0) <= 0) {
      _showError('يرجى إدخال الحد الأدنى للزيادة');
      return false;
    }
    return true;
  }

  bool _validateStep2() {
    if (_birds.length < 2) {
      _showError('يجب إضافة طائرين على الأقل لمزاد السباق');
      return false;
    }
    final ringNumbers = _birds.map((e) => e.draft.ringNumber.trim()).toList();
    final uniqueRingNumbers = ringNumbers.toSet();
    if (uniqueRingNumbers.length != ringNumbers.length) {
      _showError('لا يمكن إضافة نفس رقم الحلقة أكثر من مرة في نفس المزاد');
      return false;
    }
    bool allValid = true;
    setState(() {
      for (final entry in _birds) {
        final price = double.tryParse(entry.priceCtrl.text.trim()) ?? 0;
        entry.priceError = price <= 0 ? 'يرجى إدخال سعر صحيح' : null;
        if (price <= 0) allValid = false;
      }
    });
    if (!allValid) _showError('يرجى إدخال أسعار صحيحة لجميع الطيور');
    return allValid;
  }

  bool _validateStep3() {
    if (_autoExtend) {
      final minutes = int.tryParse(_autoExtendCtrl.text.trim()) ?? 0;
      if (minutes < 3 || minutes > 5) {
        _showError('المهلة يجب أن تكون بين 3 و 5 دقائق');
        return false;
      }
    }
    if (!_isConditional && _paymentDeadlineDaysCtrl.text.trim().isNotEmpty) {
      final days = int.tryParse(_paymentDeadlineDaysCtrl.text.trim()) ?? 0;
      if (days <= 0) {
        _showError('يرجى إدخال عدد أيام صحيح');
        return false;
      }
    }
    if (_isConditional) {
      if (_depositTiers.isEmpty) {
        _showError('يرجى اختيار مدة سداد واحدة على الأقل للعربون');
        return false;
      }
      if (_failurePolicy == null) {
        _showError('يرجى تحديد الإجراء عند عدم دفع العربون');
        return false;
      }
      if (_paymentMethods.isEmpty) {
        _showError('يرجى إضافة طريقة دفع واحدة على الأقل');
        return false;
      }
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

    // Upload media for each bird
    for (final entry in _birds) {
      final ring = entry.draft.ringNumber.isEmpty
          ? 'bird'
          : entry.draft.ringNumber;
      final List<String> urls = [];
      for (final file in entry.draft.localImageFiles) {
        final url = await CloudinaryService.uploadImage(file.path, ring);
        if (url != null) urls.add(url);
      }
      if (!mounted) return;
      if (urls.isEmpty) {
        setState(() => _isSubmitting = false);
        _showError(
          'فشل رفع صور طائر "${entry.draft.name}"، يرجى المحاولة مجدداً',
        );
        return;
      }
      entry.uploadedMediaUrls = urls;

      if (entry.draft.localVideoPath != null) {
        entry.uploadedVideoUrl = await CloudinaryService.uploadVideo(
          entry.draft.localVideoPath!,
          ring,
        );
        if (!mounted) return;
      }
    }

    // All uploads done — start sequential bird creation
    _createdBirdIds.clear();
    _createNextBird();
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
        if (entry.draft.raceRecords.isNotEmpty)
          'race_records': entry.draft.raceRecords
              .map((r) => r.toJson())
              .toList(),
        'media_urls': entry.uploadedMediaUrls,
        if (entry.uploadedVideoUrl != null &&
            entry.uploadedVideoUrl!.isNotEmpty)
          'video_url': entry.uploadedVideoUrl,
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
      paymentDeadlineDays:
          !_isConditional && _paymentDeadlineDaysCtrl.text.trim().isNotEmpty
          ? int.tryParse(_paymentDeadlineDaysCtrl.text.trim())
          : null,
      minBidIncrement: _minBidCtrl.text.trim(),
      isConditional: _isConditional,
      paymentMethods: _isConditional ? _paymentMethods : {},
      depositTiers: _isConditional
          ? (_depositTiers.toList()..sort())
          : const [],
      failurePolicy: _isConditional ? _failurePolicy : null,
      tags: _tagsCtrl.text.trim().isNotEmpty ? _tagsCtrl.text.trim() : null,
      items: items,
      sellerPackageId: _selectedPackageId,
      thumbnailUrl: _thumbnailUrl,
    );
  }

  Future<void> _addBird() async {
    final result = await Navigator.push<AuctionBirdDraft?>(
      context,
      MaterialPageRoute(
        builder: (_) => const AuctionBirdFormPage(showRacingFields: true),
      ),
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
                  ),
                );
                _auctionsBloc.add(AuctionCreateRequested(_buildPayload(items)));
              }
            }
          }
          if (_isSubmitting && state.birdCreateError != null) {
            setState(() {
              _isSubmitting = false;
              _createdBirdIds.clear();
            });
            _showError(state.birdCreateError!);
          }
          if (_isSubmitting && state.createError != null) {
            setState(() => _isSubmitting = false);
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
              title: 'مزاد سباق (One Loft Race)',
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
                  labels: const ['التفاصيل', 'طيور السباق', 'الإعدادات'],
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
          title: 'معلومات المزاد',
          children: [
            AcFieldLabel('عنوان المزاد'),
            AcTextInput(
              controller: _titleCtrl,
              hint: 'أدخل عنوان المزاد',
              validator: (v) =>
                  v == null || v.isEmpty ? 'هذا الحقل مطلوب' : null,
            ),
            const SizedBox(height: 12),
            AcFieldLabel('الوصف'),
            AcTextInput(
              controller: _descCtrl,
              hint: 'أدخل وصف المزاد',
              maxLines: 3,
              validator: (v) =>
                  v == null || v.isEmpty ? 'هذا الحقل مطلوب' : null,
            ),
          ],
        ),
        const SizedBox(height: 16),
        AcSectionCard(
          title: 'صورة الغلاف',
          children: [
            AcFieldLabel('صورة الغلاف'),
            AcThumbnailPicker(
              onUploaded: (url) => setState(() => _thumbnailUrl = url),
              uploadedUrl: _thumbnailUrl,
            ),
          ],
        ),
        const SizedBox(height: 16),
        AcSectionCard(
          title: 'التوقيت',
          children: [
            AcFieldLabel('وقت البدء'),
            AcDateButton(
              hint: 'اختر وقت البدء',
              onTap: () async {
                final dt = await acPickDateTime(
                  context,
                  _startTime ?? DateTime.now(),
                );
                if (dt != null) setState(() => _startTime = dt);
              },
              value: _startTime != null ? acFmtDt(_startTime!) : null,
            ),
            const SizedBox(height: 12),
            AcFieldLabel('وقت الانتهاء'),
            AcDateButton(
              hint: 'اختر وقت الانتهاء',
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
          title: 'إعدادات المزايدة',
          children: [
            AcFieldLabel('الحد الأدنى للزيادة'),
            AcTextInput(
              controller: _minBidCtrl,
              hint: '1.00',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) {
                if ((double.tryParse(v ?? '') ?? 0) <= 0) {
                  return 'يرجى إدخال قيمة صحيحة';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            AcFieldLabel('الوسوم (اختياري)'),
            AcTextInput(controller: _tagsCtrl, hint: 'مثال: سباق، بطولة'),
          ],
        ),
        const SizedBox(height: 16),
        AcSectionCard(
          title: 'الباقة',
          children: [
            AcPackageSelector(
              selectedId: _selectedPackageId,
              onSelected: (id) => setState(() => _selectedPackageId = id),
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
            const Text(
              'لم تتم إضافة أي طيور سباق بعد',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'مزاد السباق يتطلب طائرين على الأقل',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _addBird,
              icon: const Icon(Icons.add),
              label: const Text('أضف طائر سباق'),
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
              title: 'طائر ${index + 1}',
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => _removeBird(index),
              ),
              children: [
                AcBirdChip(bird: entry.draft),
                const SizedBox(height: 10),
                _RaceHistorySummary(entry: entry),
                const SizedBox(height: 12),
                AcFieldLabel('السعر الابتدائي'),
                AcTextInput(
                  controller: entry.priceCtrl,
                  hint: '0.00',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (v) {
                    if ((double.tryParse(v ?? '') ?? 0) <= 0) {
                      return 'يرجى إدخال سعر صحيح';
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
          label: const Text('أضف طائر سباق'),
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
          title: 'التمديد التلقائي',
          children: [
            AcToggleRow(
              label: 'تمديد تلقائي',
              subtitle: 'تمديد المزاد تلقائياً عند وجود مزايدة قرب الانتهاء',
              value: _autoExtend,
              onChanged: (v) => setState(() => _autoExtend = v),
            ),
            if (_autoExtend) ...[
              const SizedBox(height: 12),
              AcFieldLabel('مدة التمديد (بالدقائق)'),
              AcTextInput(
                controller: _autoExtendCtrl,
                hint: '5',
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (!_autoExtend) return null;
                  final minutes = int.tryParse(v?.trim() ?? '') ?? 0;
                  if (minutes < 3 || minutes > 5) {
                    return 'المهلة يجب أن تكون بين 3 و 5 دقائق';
                  }
                  return null;
                },
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        AcSectionCard(
          title: 'شروط الدفع',
          children: [
            AcToggleRow(
              label: 'مزاد مشروط',
              subtitle: 'تفعيل شروط دفع خاصة للمزاد',
              value: _isConditional,
              onChanged: (v) => setState(() => _isConditional = v),
            ),
            if (_isConditional) ...[
              const SizedBox(height: 12),
              AcDepositTiersSelector(
                selected: _depositTiers,
                onChanged: (tiers) => setState(() => _depositTiers = tiers),
              ),
              const SizedBox(height: 12),
              AcFailurePolicySelector(
                value: _failurePolicy,
                onChanged: (policy) => setState(() => _failurePolicy = policy),
              ),
              const SizedBox(height: 12),
              AcPaymentMethodsSection(
                onChanged: (methods) =>
                    setState(() => _paymentMethods = methods),
              ),
            ] else ...[
              const SizedBox(height: 12),
              const AcFieldLabel('مهلة الدفع بعد الفوز بالأيام (اختياري)'),
              AcTextInput(
                controller: _paymentDeadlineDaysCtrl,
                hint: 'مثال: 3',
                maxLines: 1,
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  if ((int.tryParse(v.trim()) ?? 0) <= 0) {
                    return 'يرجى إدخال عدد أيام صحيح';
                  }
                  return null;
                },
              ),
            ],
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
                'أفضل ترتيب رسمي: #${best.rank} — ${entry.pastResults.length} سباق مسجل',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          )
        else
          const Text(
            'لا يوجد سجل سباقات رسمي لهذا الطائر',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        if (manualCount > 0) ...[
          const SizedBox(height: 4),
          Text(
            'سجل سباقات أدخله البائع: $manualCount',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
        if (classification.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            'التصنيف: $classification',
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
