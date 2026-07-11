import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/auction_bird_draft.dart';
import '../../model/auction_create_payload.dart';
import '../../viewmodel/auctions_bloc.dart';
import '../widgets/auction_create_widgets.dart';
import 'auction_bird_form_page.dart';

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
  Map<String, String> _paymentMethods = {};
  Set<int> _depositTiers = {};
  String? _failurePolicy;
  int? _selectedPackageId;

  final _startingPriceCtrl = TextEditingController();
  final _minBidCtrl = TextEditingController(text: '1.00');
  final _tagsCtrl = TextEditingController();
  final _autoExtendMinutesCtrl = TextEditingController();
  final _paymentDeadlineDaysCtrl = TextEditingController();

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
    _tagsCtrl.dispose();
    _autoExtendMinutesCtrl.dispose();
    _paymentDeadlineDaysCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickBird() async {
    final result = await Navigator.push<AuctionBirdDraft?>(
      context,
      MaterialPageRoute(builder: (_) => const AuctionBirdFormPage()),
    );
    if (result != null) setState(() => _birdDraft = result);
  }

  bool _validateStep1() {
    if (!(_formKey1.currentState?.validate() ?? false)) return false;
    if (_birdDraft == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إضافة الطائر أولاً')),
      );
      return false;
    }
    if ((double.tryParse(_startingPriceCtrl.text.trim()) ?? 0) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال سعر ابتداء صحيح')),
      );
      return false;
    }
    return true;
  }

  bool _validateStep2() {
    if (!(_formKey2.currentState?.validate() ?? false)) return false;
    final now = DateTime.now();
    if (_startTime == null || _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى تحديد وقت البداية والنهاية')),
      );
      return false;
    }
    if (!_startTime!.isAfter(now)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('وقت البداية يجب أن يكون في المستقبل')),
      );
      return false;
    }
    if (!_endTime!.isAfter(_startTime!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('وقت النهاية يجب أن يكون بعد وقت البداية')),
      );
      return false;
    }
    if ((double.tryParse(_minBidCtrl.text.trim()) ?? 0) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال حد أدنى صحيح للمزايدة')),
      );
      return false;
    }
    if (_isConditional) {
      if (_depositTiers.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('يرجى اختيار مدة سداد واحدة على الأقل للعربون')),
        );
        return false;
      }
      if (_failurePolicy == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('يرجى تحديد الإجراء عند عدم دفع العربون')),
        );
        return false;
      }
      if (_paymentMethods.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('يرجى إضافة طريقة دفع واحدة على الأقل')),
        );
        return false;
      }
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

    final ring = draft.ringNumber.isEmpty ? 'bird' : draft.ringNumber;

    final List<String> mediaUrls = [];
    for (final file in draft.localImageFiles) {
      final url = await CloudinaryService.uploadImage(file.path, ring);
      if (url != null) mediaUrls.add(url);
    }
    if (!mounted) return;

    if (mediaUrls.isEmpty) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('فشل رفع الصور، يرجى المحاولة مجدداً')),
      );
      return;
    }

    String? videoUrl;
    if (draft.localVideoPath != null) {
      videoUrl =
          await CloudinaryService.uploadVideo(draft.localVideoPath!, ring);
      if (!mounted) return;
    }

    _waitingForBird = true;
    _auctionsBloc.add(AuctionBirdCreateRequested({
      'name': draft.name,
      'ring_number': draft.ringNumber,
      'gender': draft.gender,
      'colour': draft.colour,
      'breed': draft.breed,
      'notes': draft.notes,
      'media_urls': mediaUrls,
      if (videoUrl != null && videoUrl.isNotEmpty) 'video_url': videoUrl,
    }));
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
          if (_waitingForBird &&
              state.createdBird != null &&
              !state.isCreatingBird) {
            _waitingForBird = false;
            final bird = state.createdBird!;
            _auctionsBloc.add(AuctionCreateRequested(AuctionCreatePayload(
              title: '${_birdDraft!.name} - ${_birdDraft!.ringNumber}',
              description: _birdDraft!.notes,
              auctionType: 'single',
              startTime: _startTime!.toUtc().toIso8601String(),
              endTime: _endTime!.toUtc().toIso8601String(),
              autoExtendEnabled: _autoExtend,
              autoExtendMinutes: _autoExtend
                  ? int.tryParse(_autoExtendMinutesCtrl.text.trim())
                  : null,
              paymentDeadlineDays: !_isConditional &&
                      _paymentDeadlineDaysCtrl.text.trim().isNotEmpty
                  ? int.tryParse(_paymentDeadlineDaysCtrl.text.trim())
                  : null,
              minBidIncrement: _minBidCtrl.text.trim(),
              isConditional: _isConditional,
              paymentMethods: _isConditional ? _paymentMethods : {},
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
                ),
              ],
              sellerPackageId: _selectedPackageId,
              thumbnailUrl: bird.thumbnailUrl ?? '',
            )));
          }
          if (state.birdCreateError != null && _isSubmitting) {
            setState(() {
              _isSubmitting = false;
              _waitingForBird = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(state.birdCreateError!),
              backgroundColor: Colors.red,
            ));
          }
          if (state.createError != null && _isSubmitting) {
            setState(() => _isSubmitting = false);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(state.createError!),
              backgroundColor: Colors.red,
            ));
          }
          if (state.createdAuction != null) {
            showAuctionCreatedModal(context);
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppColors.pageBackground,
            appBar: PPWAppBar(
              title: 'مزاد فردي',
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
                  labels: const ['الطائر', 'الإعدادات'],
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
            title: 'الطائر',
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
                        'تغيير',
                        style: TextStyle(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          AcSectionCard(
            title: 'سعر الابتداء',
            trailing: null,
            children: [
              const AcFieldLabel('سعر الابتداء *'),
              AcTextInput(
                controller: _startingPriceCtrl,
                hint: '0.00',
                maxLines: 1,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'هذا الحقل مطلوب';
                  if ((double.tryParse(v.trim()) ?? 0) <= 0) {
                    return 'يرجى إدخال قيمة صحيحة';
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
            title: 'التوقيت',
            trailing: null,
            children: [
              const AcFieldLabel('وقت البداية'),
              AcDateButton(
                hint: 'اختر وقت البداية',
                value: _startTime != null ? acFmtDt(_startTime!) : null,
                onTap: () async {
                  final picked = await acPickDateTime(
                      context, _startTime ?? DateTime.now());
                  if (picked != null) setState(() => _startTime = picked);
                },
              ),
              const SizedBox(height: 12),
              const AcFieldLabel('وقت النهاية'),
              AcDateButton(
                hint: 'اختر وقت النهاية',
                value: _endTime != null ? acFmtDt(_endTime!) : null,
                onTap: () async {
                  final picked = await acPickDateTime(context,
                      _endTime ?? DateTime.now().add(const Duration(days: 1)));
                  if (picked != null) setState(() => _endTime = picked);
                },
              ),
            ],
          ),
          AcSectionCard(
            title: 'إعدادات المزايدة',
            trailing: null,
            children: [
              const AcFieldLabel('الحد الأدنى للمزايدة'),
              AcTextInput(
                controller: _minBidCtrl,
                hint: '1.00',
                maxLines: 1,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'هذا الحقل مطلوب';
                  if ((double.tryParse(v.trim()) ?? 0) <= 0) {
                    return 'يرجى إدخال قيمة صحيحة';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              const AcFieldLabel('الوسوم (اختياري)'),
              AcTextInput(
                controller: _tagsCtrl,
                hint: 'مثال: نادر، سريع',
                maxLines: 1,
                keyboardType: TextInputType.text,
                validator: null,
              ),
            ],
          ),
          AcSectionCard(
            title: 'التمديد التلقائي',
            trailing: null,
            children: [
              AcToggleRow(
                label: 'تمديد تلقائي',
                subtitle: 'تمديد المزاد عند وجود مزايدة في اللحظات الأخيرة',
                value: _autoExtend,
                onChanged: (v) => setState(() => _autoExtend = v),
              ),
              if (_autoExtend) ...[
                const SizedBox(height: 12),
                const AcFieldLabel('مدة التمديد بالدقائق'),
                AcTextInput(
                  controller: _autoExtendMinutesCtrl,
                  hint: '5',
                  maxLines: 1,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (_autoExtend) {
                      if (v == null || v.trim().isEmpty) {
                        return 'هذا الحقل مطلوب';
                      }
                      final minutes = int.tryParse(v.trim()) ?? 0;
                      if (minutes < 3 || minutes > 5) {
                        return 'المهلة يجب أن تكون بين 3 و 5 دقائق';
                      }
                    }
                    return null;
                  },
                ),
              ],
            ],
          ),
          AcSectionCard(
            title: 'شروط المزاد',
            trailing: null,
            children: [
              AcToggleRow(
                label: 'مزاد مشروط بعربون',
                subtitle:
                    'الفائز يدفع عربوناً خلال 60 دقيقة ثم يسدد الباقي خلال المدة المختارة',
                value: _isConditional,
                onChanged: (v) => setState(() => _isConditional = v),
              ),
              if (_isConditional) ...[
                const SizedBox(height: 12),
                AcDepositTiersSelector(
                  selected: _depositTiers,
                  onChanged: (tiers) =>
                      setState(() => _depositTiers = tiers),
                ),
                const SizedBox(height: 12),
                AcFailurePolicySelector(
                  value: _failurePolicy,
                  onChanged: (policy) =>
                      setState(() => _failurePolicy = policy),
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
          AcSectionCard(
            title: 'الباقة',
            trailing: null,
            children: [
              AcPackageSelector(
                selectedId: _selectedPackageId,
                onSelected: (id) => setState(() => _selectedPackageId = id),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
