import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/locale/localized_text.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/services/cloudinary_service.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../auth/viewmodel/auth_bloc.dart';
import '../../../profile/model/profile_repository.dart';
import '../../../subscriptions/services/addon_access.dart';
import '../../model/pedigree_bird_model.dart';
import '../../model/pedigree_birds_repository.dart';
import '../../model/pedigree_birthday_chain_validator.dart';
import '../../model/pedigree_reference_data.dart';
import '../../viewmodel/pedigree_birds_bloc.dart';
import '../../viewmodel/pedigree_birds_event.dart';
import '../../viewmodel/pedigree_birds_state.dart';
import '../../viewmodel/pedigree_tree_cubit.dart';
import '../widgets/pedigree_form_fields.dart';
import '../widgets/pedigree_parent_field.dart';
import '../widgets/pedigree_clean_text_button.dart';
import '../widgets/pedigree_photo_field.dart';
import '../widgets/pigeon_colour_picker.dart';
import '../widgets/ring_number_field.dart';
import 'pedigree_tree_page.dart';
import '../../../../l10n/app_localizations.dart';

/// Add / edit a pedigree bird.
///
/// Normal usage (bird list flow) dispatches through the shared
/// [PedigreeBirdsBloc] (provided by the list page) so a successful save
/// reloads the list and pops.
///
/// Standalone usage — pass [onSaved] — bypasses the bloc entirely: the page
/// calls the repository directly, awaits [onSaved] with the saved bird (for a
/// caller-side side effect, e.g. wiring a pedigree-tree ancestor FK), then
/// pops itself with the saved bird as the route result. This lets other
/// features (the parent picker, the pedigree tree) reuse this exact full form
/// — same fields, same photo upload — instead of a shortened one-off form.
class PedigreeBirdFormPage extends StatefulWidget {
  final PedigreeBirdModel? initial;

  /// Only applied when creating (ignored once [initial] is set). Also locks
  /// the sex field, since callers that pass this rely on it being correct
  /// (e.g. a pedigree-tree ancestor slot's position implies its sex).
  final String? initialSex;
  final Future<void> Function(PedigreeBirdModel bird)? onSaved;

  /// Overrides the default "Add/Edit bird" app-bar title. Used by ancestor
  /// registration flows to say exactly whose father/mother this form is for,
  /// so the user doesn't mistake it for starting a brand-new bird over.
  final String? titleOverride;

  /// Hides this form's own Father/Mother pickers. Used when this form is
  /// already registering one ancestor slot (father/mother/grandparent) — the
  /// nested pickers otherwise look like the same "register parents" prompt
  /// firing again and bury the fact that the ORIGINAL bird still has an
  /// unregistered slot waiting back on the tree.
  final bool hideParentSection;

  const PedigreeBirdFormPage({
    super.key,
    this.initial,
    this.initialSex,
    this.onSaved,
    this.titleOverride,
    this.hideParentSection = false,
  });

  bool get isEdit => initial != null;

  @override
  State<PedigreeBirdFormPage> createState() => _PedigreeBirdFormPageState();
}

class _PedigreeBirdFormPageState extends State<PedigreeBirdFormPage> {
  final _repo = sl<PedigreeBirdsRepository>();
  late final _birthdayChain = PedigreeBirthdayChainValidator(_repo);

  late final TextEditingController _nameCtrl;
  late final TextEditingController _ownerCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _salePriceCtrl;
  late final TextEditingController _approximatePriceCtrl;
  late final TextEditingController _buyerNameCtrl;
  late final TextEditingController _buyerPhoneCtrl;
  late final TextEditingController _pointNameCtrl;

  String _ringCode = '';
  String _ringNumber = '';
  String _ringColour = 'red';
  String _colour = 'unknown';
  String _sex = 'unknown';
  String _status = 'ancestor';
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
    _approximatePriceCtrl = TextEditingController(
      text: b?.approximatePrice ?? '',
    );
    _buyerNameCtrl = TextEditingController(text: b?.buyerName ?? '');
    _buyerPhoneCtrl = TextEditingController(text: b?.buyerPhone ?? '');
    _pointNameCtrl = TextEditingController(text: b?.pointName ?? '');
    if (b != null) {
      _ringCode = b.ringCode;
      _ringNumber = b.ringNumber;
      _ringColour = b.ringColour.isEmpty ? 'red' : b.ringColour;
      _colour = b.colour.isEmpty ? 'unknown' : b.colour;
      _sex = b.sex;
      _status = PedigreeRef.statuses.any((o) => o.value == b.status)
          ? b.status
          : 'ancestor';
      _birthday = b.birthday;
      _recordDate = b.recordDate;
      _fatherId = b.father;
      _motherId = b.mother;
      _photoUrl = b.photo;
      _seedParentLabels(b);
    } else {
      if (widget.initialSex != null) _sex = widget.initialSex!;
      // A bird the seller adds from the loft starts as Stock. Only forms that
      // register a pedigree-chain ancestor (father/mother slot or parent
      // picker) keep the Bird Ancestor default.
      final registersAncestor =
          widget.initialSex != null || widget.onSaved != null;
      _status = registersAncestor ? 'ancestor' : 'stock';
      _prefillOwnerName();
    }
  }

  bool get _sexLocked => !widget.isEdit && widget.initialSex != null;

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
    Future<PedigreeBirdModel?> fetch(int? id) async {
      if (id == null) return null;
      final res = await _repo.getBird(id);
      return res.fold((_) => null, (bird) => bird);
    }

    final f = await fetch(b.father);
    final m = await fetch(b.mother);
    if (!mounted) return;
    setState(() {
      _fatherLabel = f?.ringNumber ?? (b.father != null ? '#${b.father}' : '');
      _motherLabel = m?.ringNumber ?? (b.mother != null ? '#${b.mother}' : '');
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ownerCtrl.dispose();
    _descCtrl.dispose();
    _notesCtrl.dispose();
    _salePriceCtrl.dispose();
    _approximatePriceCtrl.dispose();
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

  // Walks the FULL ancestor chain (not just the two direct parents) and,
  // when editing an existing bird, the full descendant chain too — mirrors
  // the backend's recursive `_ancestor_birthday_conflicts`/
  // `_validate_descendants` (PedigreeBirdValidator, services.py). The old
  // direct-parent-only check missed grandparent+ violations and never
  // checked the reverse (editing an ancestor's birthday later than an
  // already-recorded child's) direction at all. Returns a user-facing
  // message on conflict, `null` when clear.
  Future<String?> _findBirthdayChainConflict() async {
    final l = AppLocalizations.of(context);
    final birthday = _birthday;
    if (birthday == null) return null;

    final ancestorBirthdays = await _birthdayChain.collectAncestorBirthdays(
      _fatherId,
      _motherId,
    );
    if (PedigreeBirthdayChainValidator.ancestorBirthdayConflicts(
      birthday,
      ancestorBirthdays,
    )) {
      return l.pedigreeAncestorBirthdayInvalidError;
    }

    if (widget.isEdit) {
      final descendantBirthdays = await _birthdayChain
          .collectDescendantBirthdays(widget.initial!.id);
      if (PedigreeBirthdayChainValidator.descendantBirthdayConflicts(
        birthday,
        descendantBirthdays,
      )) {
        return l.pedigreeDescendantBirthdayInvalidError;
      }
    }
    return null;
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    if (_ringNumber.trim().isEmpty) {
      _snack(l.pedigreeEnterRingNumberError);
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

    if (_birthday != null) {
      final conflict = await _findBirthdayChainConflict();
      if (conflict != null) {
        if (!mounted) return;
        setState(() => _submitting = false);
        _snack(conflict);
        return;
      }
    }
    if (!mounted) return;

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
      'approximate_price': _approximatePriceCtrl.text.trim().isEmpty
          ? null
          : _approximatePriceCtrl.text.trim(),
      'buyer_name': _isSold ? _buyerNameCtrl.text.trim() : '',
      'buyer_phone': _isSold ? _buyerPhoneCtrl.text.trim() : '',
      'point_name': _isOlr ? _pointNameCtrl.text.trim() : '',
      'external_owner_name': _ownerCtrl.text.trim(),
      'father': _fatherId,
      'mother': _motherId,
    };
    if (!mounted) return;

    if (widget.onSaved != null) {
      await _submitStandalone(payload);
      return;
    }

    context.read<PedigreeBirdsBloc>().add(
      PedigreeBirdSaveRequested(id: widget.initial?.id, payload: payload),
    );
  }

  // Standalone mode (parent picker / pedigree tree): no shared bloc/list
  // context is available here, so save directly through the repository and
  // hand the result to the caller instead of relying on a BlocListener pop.
  Future<void> _submitStandalone(Map<String, dynamic> payload) async {
    final result = widget.isEdit
        ? await _repo.updateBird(widget.initial!.id, payload)
        : await _repo.createBird(payload);
    if (!mounted) return;

    final bird = result.fold<PedigreeBirdModel?>((failure) {
      setState(() => _submitting = false);
      _snack(failure.message);
      return null;
    }, (b) => b);
    if (bird == null) return;

    try {
      await widget.onSaved!(bird);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      _snack(e.toString());
      return;
    }
    if (!mounted) return;
    Navigator.pop(context, bird);
  }

  // Only reached right after a genuine "add" (not edit) via the shared
  // PedigreeBirdsBloc — see the BlocListener above. Lets the user pick what
  // to do next instead of always landing back on the bird list.
  Future<void> _showPostSaveChoices(PedigreeBirdModel bird) async {
    final bloc = context.read<PedigreeBirdsBloc>();
    final action = await showModalBottomSheet<_PostSaveAction>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const _PostSaveChoiceSheet(),
    );
    if (!mounted) return;
    switch (action) {
      case _PostSaveAction.addAnother:
        // The bird just saved consumed one quota slot — re-check before
        // opening a fresh form instead of letting the user fill it out only
        // to hit a backend rejection if that was the last one.
        final hasQuota = await ensureBirdQuotaAccess(context);
        if (!mounted || !hasQuota) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: bloc,
              child: const PedigreeBirdFormPage(),
            ),
          ),
        );
      case _PostSaveAction.viewPedigree:
        final treeCubit = sl<PedigreeTreeCubit>()..load();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: treeCubit,
              child: PedigreeTreePage(treeKey: bird.ringNumber),
            ),
          ),
        );
      case _PostSaveAction.goHome:
        context.go(AppRoutes.home);
      case null:
        Navigator.pop(context);
    }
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
    final scaffold = _buildScaffold(l);
    // Standalone mode has no PedigreeBirdsBloc provider above it (and no list
    // to refresh) — _submitStandalone() already handles saving/popping.
    if (widget.onSaved != null) return scaffold;
    return BlocListener<PedigreeBirdsBloc, PedigreeBirdsState>(
      listenWhen: (prev, curr) =>
          prev.status == PedigreeBirdsStatus.saving &&
          curr.status != PedigreeBirdsStatus.saving,
      listener: (context, state) {
        if (state.status == PedigreeBirdsStatus.loaded) {
          // Only the true "add" entry point (My Birds list) reaches here in
          // create mode — editing an existing bird just pops as before.
          final saved = state.lastSavedBird;
          if (!widget.isEdit && saved != null) {
            _showPostSaveChoices(saved);
          } else {
            Navigator.pop(context);
          }
        } else if (state.status == PedigreeBirdsStatus.error) {
          setState(() => _submitting = false);
          _snack(state.errorMessage ?? l.pedigreeSaveFailedError);
        }
      },
      child: scaffold,
    );
  }

  Widget _buildScaffold(AppLocalizations l) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title:
            widget.titleOverride ??
            (widget.isEdit ? l.pedigreeEditBirdTitle : l.pedigreeAddBirdTitle),
        showCartAction: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PedigreeFormCard(
            children: [
              PedigreeFieldLabel(l.pedigreeBirdPhotoLabel),
              PedigreePhotoField(
                localPath: _localPhotoPath,
                existingUrl: _photoUrl,
                onPicked: (path) => setState(() => _localPhotoPath = path),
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
          const SizedBox(height: 12),
          PedigreeFormCard(
            children: [
              PedigreeFieldLabel(l.pedigreeNameLabel),
              PedigreeAppTextField(
                controller: _nameCtrl,
                hint: l.pedigreeNameHint,
              ),
              const SizedBox(height: 14),
              PedigreeFieldLabel(l.pedigreeRingNumberLabel),
              RingNumberField(
                initialCode: _ringCode,
                initialRingNumber: _ringNumber,
                onChanged: (code, number) {
                  _ringCode = code;
                  _ringNumber = number;
                },
              ),
              const SizedBox(height: 14),
              PedigreeFieldLabel(l.pedigreeRingColourLabel),
              PedigreeRingColourDropdown(
                value: _ringColour,
                onChanged: (v) => setState(() => _ringColour = v),
              ),
            ],
          ),
          const SizedBox(height: 12),
          PedigreeFormCard(
            children: [
              PedigreeFieldLabel(l.pedigreeStatusLabel),
              _OptionDropdown(
                value: _status,
                options: PedigreeRef.statuses,
                onChanged: (v) => setState(() => _status = v),
              ),
              const SizedBox(height: 14),
              PedigreeFieldLabel(l.pedigreeApproximatePriceLabel),
              PedigreeAppTextField(
                controller: _approximatePriceCtrl,
                hint: l.pedigreeApproximatePriceLabel,
                keyboardType: TextInputType.number,
              ),
              if (_isSold) ...[
                const SizedBox(height: 14),
                PedigreeFieldLabel(l.pedigreeSalePriceLabel),
                PedigreeAppTextField(
                  controller: _salePriceCtrl,
                  hint: l.pedigreeSalePriceLabel,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 14),
                PedigreeFieldLabel(l.pedigreeBuyerNameLabel),
                PedigreeAppTextField(
                  controller: _buyerNameCtrl,
                  hint: l.pedigreeBuyerNameLabel,
                ),
                const SizedBox(height: 14),
                PedigreeFieldLabel(l.pedigreeBuyerPhoneLabel),
                PedigreeAppTextField(
                  controller: _buyerPhoneCtrl,
                  hint: l.pedigreeBuyerPhoneHint,
                  keyboardType: TextInputType.phone,
                ),
              ],
              if (_isOlr) ...[
                const SizedBox(height: 14),
                PedigreeFieldLabel(l.pedigreePointNameLabel),
                PedigreeAppTextField(
                  controller: _pointNameCtrl,
                  hint: l.pedigreePointNameLabel,
                ),
              ],
              const SizedBox(height: 14),
              PedigreeFieldLabel(l.pedigreeOwnerLabel),
              PedigreeAppTextField(
                controller: _ownerCtrl,
                hint: l.pedigreeOwnerHint,
              ),
            ],
          ),
          const SizedBox(height: 12),
          PedigreeFormCard(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PedigreeFieldLabel(l.pedigreeBirthdayLabel),
                        PedigreeFormDateField(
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
                        PedigreeFieldLabel(l.pedigreeRecordDateLabel),
                        PedigreeFormDateField(
                          value: _recordDate,
                          onTap: () => _pickDate(false),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              PedigreeFieldLabel(l.pedigreeGenderLabel),
              if (_sexLocked)
                _LockedSexField(sex: _sex)
              else
                _OptionDropdown(
                  value: _sex,
                  options: PedigreeRef.sexes,
                  onChanged: (v) => setState(() => _sex = v),
                ),
              const SizedBox(height: 14),
              PedigreeFieldLabel(l.pedigreeColourLabel),
              PigeonColourPicker(
                value: _colour,
                onChanged: (v) => setState(() => _colour = v),
              ),
            ],
          ),
          if (!widget.hideParentSection) ...[
            const SizedBox(height: 12),
            PedigreeFormCard(
              children: [
                PedigreeParentField(
                  label: l.pedigreeFatherLabel,
                  sex: 'male',
                  selectedId: _fatherId,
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
                  sex: 'female',
                  selectedId: _motherId,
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
          ],
          const SizedBox(height: 12),
          PedigreeFormCard(
            children: [
              PedigreeFieldLabel(l.description),
              PedigreeAppTextField(
                controller: _descCtrl,
                hint: l.description,
                maxLines: 3,
              ),
              PedigreeCleanTextButton(controller: _descCtrl),
            ],
          ),
          const SizedBox(height: 12),
          PedigreeFormCard(
            children: [
              PedigreeFieldLabel(l.notes),
              PedigreeAppTextField(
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
    );
  }
}

// ── Post-save "what next?" chooser ────────────────────────────────────────────

enum _PostSaveAction { addAnother, viewPedigree, goHome }

class _PostSaveChoiceSheet extends StatelessWidget {
  const _PostSaveChoiceSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            localizedText(
              ar: 'تم إضافة الطائر بنجاح',
              en: 'Bird added successfully',
            ),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          _PostSaveOptionTile(
            icon: Icons.add_circle_outline_rounded,
            iconColor: AppColors.primary,
            title: localizedText(ar: 'إضافة طائر آخر', en: 'Add another bird'),
            subtitle: localizedText(
              ar: 'فتح نموذج جديد لإضافة طائر آخر',
              en: 'Open a fresh form to add one more',
            ),
            onTap: () => Navigator.pop(context, _PostSaveAction.addAnother),
          ),
          const SizedBox(height: 12),
          _PostSaveOptionTile(
            icon: Icons.account_tree_outlined,
            iconColor: AppColors.blue,
            title: localizedText(ar: 'عرض شجرة النسب', en: 'View its pedigree'),
            subtitle: localizedText(
              ar: 'عرض شجرة النسب الخاصة بهذا الطائر',
              en: "See this bird's pedigree tree",
            ),
            onTap: () => Navigator.pop(context, _PostSaveAction.viewPedigree),
          ),
          const SizedBox(height: 12),
          _PostSaveOptionTile(
            icon: Icons.home_outlined,
            iconColor: AppColors.purple,
            title: localizedText(
              ar: 'الذهاب للصفحة الرئيسية',
              en: 'Go to main page',
            ),
            subtitle: localizedText(
              ar: 'الرجوع إلى الصفحة الرئيسية للتطبيق',
              en: "Return to the app's home screen",
            ),
            onTap: () => Navigator.pop(context, _PostSaveAction.goHome),
          ),
        ],
      ),
    );
  }
}

class _PostSaveOptionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PostSaveOptionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.pageBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_left_rounded, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}

// ── Small building blocks ─────────────────────────────────────────────────────

// Read-only sex indicator for tree-ancestor slots: the position ('f'/'m'
// suffix) already implies the sex, so it isn't left editable here.
class _LockedSexField extends StatelessWidget {
  final String sex;
  const _LockedSexField({required this.sex});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsetsDirectional.only(start: 12, end: 12),
      alignment: AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
        color: AppColors.inputBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(
            sex == 'male' ? Icons.male_rounded : Icons.female_rounded,
            size: 18,
            color: sex == 'male' ? AppColors.blue : AppColors.purple,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              PedigreeRef.label(PedigreeRef.sexes, sex),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const Icon(Icons.lock_outline, size: 16, color: AppColors.textHint),
        ],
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
