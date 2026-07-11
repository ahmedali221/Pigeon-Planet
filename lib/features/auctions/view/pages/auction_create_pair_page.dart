import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/auction_bird_draft.dart';
import '../../model/auction_create_payload.dart';
import '../../viewmodel/auctions_bloc.dart';
import '../widgets/auction_create_widgets.dart';
import 'auction_bird_form_page.dart';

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
  final TextEditingController _paymentDeadlineDaysCtrl =
      TextEditingController();

  bool _autoExtend = false;
  bool _isConditional = false;
  Map<String, String> _paymentMethods = {};
  Set<int> _depositTiers = {};
  String? _failurePolicy;
  int? _selectedPackageId;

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
    _paymentDeadlineDaysCtrl.dispose();
    super.dispose();
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  bool _validateStep3() {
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
    if (_startTime == null) {
      _showError('يرجى تحديد وقت البدء');
      return false;
    }
    if (_endTime == null) {
      _showError('يرجى تحديد وقت الانتهاء');
      return false;
    }
    if (!_endTime!.isAfter(_startTime!)) {
      _showError('يجب أن يكون وقت الانتهاء بعد وقت البدء');
      return false;
    }
    final minBid = double.tryParse(_minBidCtrl.text.trim()) ?? 0;
    if (minBid <= 0) {
      _showError('يرجى إدخال الحد الأدنى للزيادة');
      return false;
    }
    return true;
  }

  bool _validateStep4() {
    final price = double.tryParse(_startingPriceCtrl.text.trim()) ?? 0;
    if (price <= 0) {
      _showError('يرجى إدخال السعر الابتدائي للزوج');
      return false;
    }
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
    if (_step == 1) {
      if (_bird1 == null) {
        _showError('يرجى إضافة الطائر الأول');
        return;
      }
    } else if (_step == 2) {
      if (_bird2 == null) {
        _showError('يرجى إضافة الطائر الثاني');
        return;
      }
      if (_bird1!.ringNumber.trim() == _bird2!.ringNumber.trim()) {
        _showError('لا يمكن اختيار نفس الطائر (نفس رقم الحلقة) مرتين');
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

    // Upload bird 1 media
    final ring1 = _bird1!.ringNumber.isEmpty ? 'bird1' : _bird1!.ringNumber;
    final urls1 = <String>[];
    for (final f in _bird1!.localImageFiles) {
      final url = await CloudinaryService.uploadImage(f.path, ring1);
      if (url != null) urls1.add(url);
    }
    if (!mounted) return;
    if (urls1.isEmpty) {
      setState(() => _isSubmitting = false);
      _showError('فشل رفع صور الطائر الأول، يرجى المحاولة مجدداً');
      return;
    }
    _bird1UploadedUrls = urls1;
    if (_bird1!.localVideoPath != null) {
      _bird1UploadedVideoUrl = await CloudinaryService.uploadVideo(
        _bird1!.localVideoPath!,
        ring1,
      );
      if (!mounted) return;
    }

    // Upload bird 2 media
    final ring2 = _bird2!.ringNumber.isEmpty ? 'bird2' : _bird2!.ringNumber;
    final urls2 = <String>[];
    for (final f in _bird2!.localImageFiles) {
      final url = await CloudinaryService.uploadImage(f.path, ring2);
      if (url != null) urls2.add(url);
    }
    if (!mounted) return;
    if (urls2.isEmpty) {
      setState(() => _isSubmitting = false);
      _showError('فشل رفع صور الطائر الثاني، يرجى المحاولة مجدداً');
      return;
    }
    _bird2UploadedUrls = urls2;
    if (_bird2!.localVideoPath != null) {
      _bird2UploadedVideoUrl = await CloudinaryService.uploadVideo(
        _bird2!.localVideoPath!,
        ring2,
      );
      if (!mounted) return;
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
        'media_urls': _bird1UploadedUrls,
        if (_bird1UploadedVideoUrl != null &&
            _bird1UploadedVideoUrl!.isNotEmpty)
          'video_url': _bird1UploadedVideoUrl,
      }),
    );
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
        'media_urls': _bird2UploadedUrls,
        if (_bird2UploadedVideoUrl != null &&
            _bird2UploadedVideoUrl!.isNotEmpty)
          'video_url': _bird2UploadedVideoUrl,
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
      items: [
        AuctionItemInput(
          birdId: _createdBirdIds[0],
          pairedBirdId: _createdBirdIds[1],
          startingPrice: _startingPriceCtrl.text.trim(),
        ),
      ],
      sellerPackageId: _selectedPackageId,
      thumbnailUrl: _thumbnailUrl,
    );
    _auctionsBloc.add(AuctionCreateRequested(payload));
  }

  Future<void> _pickBird1() async {
    final result = await Navigator.push<AuctionBirdDraft?>(
      context,
      MaterialPageRoute(builder: (_) => const AuctionBirdFormPage()),
    );
    if (result != null) setState(() => _bird1 = result);
  }

  Future<void> _pickBird2() async {
    final result = await Navigator.push<AuctionBirdDraft?>(
      context,
      MaterialPageRoute(builder: (_) => const AuctionBirdFormPage()),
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
            const Text(
              'أضف الطائر الأول للزوج',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _pickBird1,
              icon: const Icon(Icons.add),
              label: const Text('أضف الطائر الأول'),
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
              title: 'الطائر الأول',
              children: [
                AcBirdChip(bird: _bird1!),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _pickBird1,
                  icon: const Icon(Icons.swap_horiz),
                  label: const Text('تغيير'),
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
            const Text(
              'أضف الطائر الثاني للزوج',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _pickBird2,
              icon: const Icon(Icons.add),
              label: const Text('أضف الطائر الثاني'),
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
              title: 'الطائر الثاني',
              children: [
                AcBirdChip(bird: _bird2!),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _pickBird2,
                  icon: const Icon(Icons.swap_horiz),
                  label: const Text('تغيير'),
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
                final val = double.tryParse(v ?? '');
                if (val == null || val <= 0) return 'يرجى إدخال قيمة صحيحة';
                return null;
              },
            ),
            const SizedBox(height: 12),
            AcFieldLabel('الوسوم (اختياري)'),
            AcTextInput(controller: _tagsCtrl, hint: 'مثال: نادر، مميز'),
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

  Widget _buildStep4() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AcSectionCard(
          title: 'السعر',
          children: [
            AcFieldLabel('السعر الابتدائي للزوج'),
            AcTextInput(
              controller: _startingPriceCtrl,
              hint: '0.00',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (v) {
                final val = double.tryParse(v ?? '');
                if (val == null || val <= 0) return 'يرجى إدخال سعر صحيح';
                return null;
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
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
          final isLoading = _isSubmitting || state.isCreating;
          return Scaffold(
            appBar: PPWAppBar(
              title: 'مزاد زوجي',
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
                  labels: const [
                    'الطائر الأول',
                    'الطائر الثاني',
                    'التفاصيل',
                    'الأسعار',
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
