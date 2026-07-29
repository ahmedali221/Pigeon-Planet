import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../auth/viewmodel/auth_bloc.dart';
import '../../../profile/model/profile_repository.dart';
import '../../model/pedigree_bird_model.dart';
import '../../model/pedigree_birds_repository.dart';
import '../../model/pedigree_reference_data.dart';
import '../../viewmodel/pedigree_birds_bloc.dart';
import '../../viewmodel/pedigree_birds_event.dart';
import '../../viewmodel/pedigree_birds_state.dart';
import '../widgets/pedigree_parent_field.dart';
import '../widgets/pedigree_photo_field.dart';
import '../widgets/pigeon_colour_picker.dart';
import '../widgets/ring_number_field.dart';
import '../../../../l10n/app_localizations.dart';

/// Add / edit a pedigree bird. Uses the shared [PedigreeBirdsBloc] (provided by
/// the list page) so a successful save reloads the list and pops.
class PedigreeBirdFormPage extends StatefulWidget {
  final PedigreeBirdModel? initial;

  const PedigreeBirdFormPage({super.key, this.initial});

  bool get isEdit => initial != null;

  @override
  State<PedigreeBirdFormPage> createState() => _PedigreeBirdFormPageState();
}

class _PedigreeBirdFormPageState extends State<PedigreeBirdFormPage> {
  final _repo = sl<PedigreeBirdsRepository>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _ownerCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _salePriceCtrl;
  late final TextEditingController _buyerNameCtrl;
  late final TextEditingController _buyerPhoneCtrl;
  late final TextEditingController _pointNameCtrl;

  String _ringCode = '';
  String _ringNumber = '';
  String _ringColour = 'red';
  String _colour = 'unknown';
  String _sex = 'unknown';
  String _status = 'stock';
  String? _birthday;
  String? _recordDate;
  int? _fatherId;
  String _fatherLabel = '';
  int? _motherId;
  String _motherLabel = '';
  String? _localPhotoPath;
  String _photoUrl = '';
  bool _submitting = false;

  bool get _isSold => _status == 'sold';
  bool get _isOlr => _status == 'active_olr' || _status == 'lost_olr';

  @override
  void initState() {
    super.initState();
    final b = widget.initial;
    _nameCtrl = TextEditingController(text: b?.name ?? '');
    _ownerCtrl = TextEditingController(text: b?.externalOwnerName ?? '');
    _descCtrl = TextEditingController(text: b?.description ?? '');
    _notesCtrl = TextEditingController(text: b?.notes ?? '');
    _salePriceCtrl = TextEditingController(text: b?.salePrice ?? '');
    _buyerNameCtrl = TextEditingController(text: b?.buyerName ?? '');
    _buyerPhoneCtrl = TextEditingController(text: b?.buyerPhone ?? '');
    _pointNameCtrl = TextEditingController(text: b?.pointName ?? '');
    if (b != null) {
      _ringCode = b.ringCode;
      _ringNumber = b.ringNumber;
      _ringColour = b.ringColour.isEmpty ? 'red' : b.ringColour;
      _colour = b.colour.isEmpty ? 'unknown' : b.colour;
      _sex = b.sex;
      _status = b.status.isEmpty ? 'stock' : b.status;
      _birthday = b.birthday;
      _recordDate = b.recordDate;
      _fatherId = b.father;
      _motherId = b.mother;
      _photoUrl = b.photo;
      _seedParentLabels(b);
    } else {
      _prefillOwnerName();
    }
  }

  // New birds only: default "owner name" to the seller's loft name, falling
  // back to the username when no loft name is set — still a plain editable
  // field, this just saves retyping your own name.
  Future<void> _prefillOwnerName() async {
    final authState = sl<AuthBloc>().state;
    if (authState is! AuthSuccess) return;
    final result = await sl<ProfileRepository>().getProfile(
      authState.user.profileType,
    );
    if (!mounted) return;
    result.fold((_) {}, (profile) {
      final loftName = profile.loftName;
      final fallback = (loftName?.isNotEmpty ?? false)
          ? loftName!
          : (profile.username ?? '');
      if (_ownerCtrl.text.trim().isEmpty && fallback.isNotEmpty) {
        setState(() => _ownerCtrl.text = fallback);
      }
    });
  }

  Future<void> _seedParentLabels(PedigreeBirdModel b) async {
    Future<String> label(int? id) async {
      if (id == null) return '';
      final res = await _repo.getBird(id);
      return res.fold((_) => '#$id', (bird) => bird.ringNumber);
    }

    final f = await label(b.father);
    final m = await label(b.mother);
    if (!mounted) return;
    setState(() {
      _fatherLabel = f;
      _motherLabel = m;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ownerCtrl.dispose();
    _descCtrl.dispose();
    _notesCtrl.dispose();
    _salePriceCtrl.dispose();
    _buyerNameCtrl.dispose();
    _buyerPhoneCtrl.dispose();
    _pointNameCtrl.dispose();
    super.dispose();
  }

  Future<List<PedigreeBirdModel>> _searchBirds(
    String query, {
    required String sex,
  }) async {
    final res = await _repo.listAllBirds(
      filters: {
        if (query.trim().isNotEmpty) 'search': query.trim(),
        'sex': sex,
        'ordering': '-created',
      },
    );
    return res.fold(
      (_) => <PedigreeBirdModel>[],
      (birds) => birds.where((x) => x.id != widget.initial?.id).toList(),
    );
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    if (_ringNumber.trim().isEmpty) {
      _snack(l.pedigreeEnterRingNumberError);
      return;
    }
    if (_localPhotoPath == null && _photoUrl.isEmpty) {
      _snack(l.pedigreeAddPhotoError);
      return;
    }
    if (_ownerCtrl.text.trim().isEmpty) {
      _snack(l.pedigreeOwnerNameRequiredError);
      return;
    }
    if (_isSold &&
        (_salePriceCtrl.text.trim().isEmpty ||
            _buyerNameCtrl.text.trim().isEmpty ||
            _buyerPhoneCtrl.text.trim().isEmpty)) {
      _snack(l.pedigreeSoldFieldsRequiredError);
      return;
    }
    if (_isOlr && _pointNameCtrl.text.trim().isEmpty) {
      _snack(l.pedigreeOlrPointNameRequiredError);
      return;
    }

    setState(() => _submitting = true);

    var photoUrl = _photoUrl;
    if (_localPhotoPath != null) {
      final uploaded = await CloudinaryService.uploadImage(
        _localPhotoPath!,
        _ringNumber.trim(),
      );
      if (!mounted) return;
      if (uploaded == null) {
        setState(() => _submitting = false);
        _snack(l.pedigreePhotoUploadFailedError);
        return;
      }
      photoUrl = uploaded;
    }

    final payload = <String, dynamic>{
      'ring_number': _ringNumber.trim(),
      'ring_code': _ringCode,
      'ring_colour': _ringColour,
      'name': _nameCtrl.text.trim(),
      'photo': photoUrl,
      'description': _descCtrl.text.trim(),
      'notes': _notesCtrl.text.trim(),
      'record_date': _recordDate,
      'birthday': _birthday,
      'sex': _sex,
      'colour': _colour,
      'status': _status,
      'sale_price': _isSold ? _salePriceCtrl.text.trim() : null,
      'buyer_name': _isSold ? _buyerNameCtrl.text.trim() : '',
      'buyer_phone': _isSold ? _buyerPhoneCtrl.text.trim() : '',
      'point_name': _isOlr ? _pointNameCtrl.text.trim() : '',
      'external_owner_name': _ownerCtrl.text.trim(),
      'father': _fatherId,
      'mother': _motherId,
    };
    if (!mounted) return;
    context.read<PedigreeBirdsBloc>().add(
      PedigreeBirdSaveRequested(id: widget.initial?.id, payload: payload),
    );
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  Future<void> _pickDate(bool isBirthday) async {
    final now = DateTime.now();
    final current = DateTime.tryParse(
      (isBirthday ? _birthday : _recordDate) ?? '',
    );
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(now.year - 40),
      lastDate: now,
    );
    if (picked == null) return;
    final iso = picked.toIso8601String().split('T').first;
    setState(() {
      if (isBirthday) {
        _birthday = iso;
      } else {
        _recordDate = iso;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocListener<PedigreeBirdsBloc, PedigreeBirdsState>(
      listenWhen: (prev, curr) =>
          prev.status == PedigreeBirdsStatus.saving &&
          curr.status != PedigreeBirdsStatus.saving,
      listener: (context, state) {
        if (state.status == PedigreeBirdsStatus.loaded) {
          Navigator.pop(context);
        } else if (state.status == PedigreeBirdsStatus.error) {
          setState(() => _submitting = false);
          _snack(state.errorMessage ?? l.pedigreeSaveFailedError);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: PPWAppBar(
          title: widget.isEdit
              ? l.pedigreeEditBirdTitle
              : l.pedigreeAddBirdTitle,
          showCartAction: false,
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Card(
              children: [
                _Label(l.pedigreeBirdPhotoLabel),
                PedigreePhotoField(
                  localPath: _localPhotoPath,
                  existingUrl: _photoUrl,
                  onPicked: (path) => setState(() => _localPhotoPath = path),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Card(
              children: [
                _Label(l.pedigreeNameLabel),
                _AppTextField(controller: _nameCtrl, hint: l.pedigreeNameHint),
                const SizedBox(height: 14),
                _Label(l.pedigreeRingNumberLabel),
                RingNumberField(
                  initialCode: _ringCode,
                  initialRingNumber: _ringNumber,
                  onChanged: (code, number) {
                    _ringCode = code;
                    _ringNumber = number;
                  },
                ),
                const SizedBox(height: 14),
                _Label(l.pedigreeRingColourLabel),
                _RingColourDropdown(
                  value: _ringColour,
                  onChanged: (v) => setState(() => _ringColour = v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Card(
              children: [
                _Label(l.pedigreeStatusLabel),
                _OptionDropdown(
                  value: _status,
                  options: PedigreeRef.statuses,
                  onChanged: (v) => setState(() => _status = v),
                ),
                if (_isSold) ...[
                  const SizedBox(height: 14),
                  _Label(l.pedigreeSalePriceLabel),
                  _AppTextField(
                    controller: _salePriceCtrl,
                    hint: l.pedigreeSalePriceLabel,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 14),
                  _Label(l.pedigreeBuyerNameLabel),
                  _AppTextField(
                    controller: _buyerNameCtrl,
                    hint: l.pedigreeBuyerNameLabel,
                  ),
                  const SizedBox(height: 14),
                  _Label(l.pedigreeBuyerPhoneLabel),
                  _AppTextField(
                    controller: _buyerPhoneCtrl,
                    hint: l.pedigreeBuyerPhoneHint,
                    keyboardType: TextInputType.phone,
                  ),
                ],
                if (_isOlr) ...[
                  const SizedBox(height: 14),
                  _Label(l.pedigreePointNameLabel),
                  _AppTextField(
                    controller: _pointNameCtrl,
                    hint: l.pedigreePointNameLabel,
                  ),
                ],
                const SizedBox(height: 14),
                _Label(l.pedigreeOwnerLabel),
                _AppTextField(
                  controller: _ownerCtrl,
                  hint: l.pedigreeOwnerHint,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Card(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Label(l.pedigreeBirthdayLabel),
                          _DateField(
                            value: _birthday,
                            onTap: () => _pickDate(true),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Label(l.pedigreeRecordDateLabel),
                          _DateField(
                            value: _recordDate,
                            onTap: () => _pickDate(false),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _Label(l.gender),
                _OptionDropdown(
                  value: _sex,
                  options: PedigreeRef.sexes,
                  onChanged: (v) => setState(() => _sex = v),
                ),
                const SizedBox(height: 14),
                _Label(l.pedigreeColourLabel),
                PigeonColourPicker(
                  value: _colour,
                  onChanged: (v) => setState(() => _colour = v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Card(
              children: [
                PedigreeParentField(
                  label: l.pedigreeFatherLabel,
                  selectedLabel: _fatherLabel,
                  onSearch: (query) => _searchBirds(query, sex: 'male'),
                  onSelected: (b) => setState(() {
                    _fatherId = b.id;
                    _fatherLabel = b.ringNumber;
                  }),
                  onCleared: () => setState(() {
                    _fatherId = null;
                    _fatherLabel = '';
                  }),
                ),
                const SizedBox(height: 14),
                PedigreeParentField(
                  label: l.pedigreeMotherLabel,
                  selectedLabel: _motherLabel,
                  onSearch: (query) => _searchBirds(query, sex: 'female'),
                  onSelected: (b) => setState(() {
                    _motherId = b.id;
                    _motherLabel = b.ringNumber;
                  }),
                  onCleared: () => setState(() {
                    _motherId = null;
                    _motherLabel = '';
                  }),
                ),
                const SizedBox(height: 6),
                Text(
                  l.pedigreeParentInheritHint,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Card(
              children: [
                _Label(l.description),
                _AppTextField(
                  controller: _descCtrl,
                  hint: l.description,
                  maxLines: 3,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Card(
              children: [
                _Label(l.notes),
                _AppTextField(
                  controller: _notesCtrl,
                  hint: l.notes,
                  maxLines: 3,
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _submitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        widget.isEdit
                            ? l.pedigreeSaveChangesButton
                            : l.pedigreeSaveBirdButton,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ── Small building blocks ─────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  final List<Widget> children;
  const _Card({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 6),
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

class _AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;

  const _AppTextField({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      textAlign: TextAlign.start,
      decoration: InputDecoration(
        hintText: hint,
        isDense: true,
        filled: true,
        fillColor: AppColors.inputBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }
}

class _OptionDropdown extends StatelessWidget {
  final String value;
  final List<PedigreeOption> options;
  final ValueChanged<String> onChanged;

  const _OptionDropdown({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = options.any((o) => o.value == value);
    return DropdownButtonFormField<String>(
      initialValue: hasValue ? value : null,
      isExpanded: true,
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppColors.inputBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
      items: [
        for (final o in options)
          DropdownMenuItem(value: o.value, child: Text(o.label)),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}

class _RingColourDropdown extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _RingColourDropdown({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: PedigreeRef.ringColours.any((o) => o.value == value)
          ? value
          : null,
      isExpanded: true,
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppColors.inputBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
      items: [
        for (final o in PedigreeRef.ringColours)
          DropdownMenuItem(
            value: o.value,
            child: Row(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: PedigreeRef.ringColourValue(o.value),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                ),
                const SizedBox(width: 8),
                Text(o.label),
              ],
            ),
          ),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}

class _DateField extends StatelessWidget {
  final String? value;
  final VoidCallback onTap;

  const _DateField({required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasValue = (value ?? '').isNotEmpty;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 48,
        padding: const EdgeInsetsDirectional.only(start: 12, end: 8),
        decoration: BoxDecoration(
          color: AppColors.inputBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                hasValue
                    ? value!
                    : AppLocalizations.of(context).pedigreeChooseDateHint,
                style: TextStyle(
                  fontSize: 13,
                  color: hasValue ? AppColors.textPrimary : AppColors.textHint,
                ),
              ),
            ),
            const Icon(
              Icons.calendar_today_outlined,
              size: 16,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
