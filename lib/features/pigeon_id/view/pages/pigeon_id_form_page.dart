import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/currency/price_field_label.dart';
import '../../../../core/locale/localized_text.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../../shared/widgets/payment_methods_editor.dart';
import '../../model/pigeon_model.dart';
import '../../viewmodel/pigeon_id_bloc.dart';
import '../widgets/pigeon_id_shared_widgets.dart';
import 'pigeon_id_photos_page.dart';

import '../../../../l10n/app_localizations.dart';

class PigeonIdFormPage extends StatefulWidget {
  final PigeonModel? initialPigeon;
  const PigeonIdFormPage({super.key, this.initialPigeon});

  @override
  State<PigeonIdFormPage> createState() => _PigeonIdFormPageState();
}

class _PigeonIdFormPageState extends State<PigeonIdFormPage> {
  final _ringCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _colourCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _approxPriceCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final p = widget.initialPigeon;
    if (p != null) {
      _ringCtrl.text = p.ringNumber;
      _nameCtrl.text = p.name;
      _descCtrl.text = p.description;
      _colourCtrl.text = p.breed;
      _priceCtrl.text = p.price > 0 ? p.price.toStringAsFixed(0) : '';
      _approxPriceCtrl.text = p.approximatePrice != null
          ? p.approximatePrice!.toStringAsFixed(0)
          : '';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<PigeonIdBloc>().add(PigeonIdLoadedForEdit(p));
        }
      });
    }
  }

  @override
  void dispose() {
    _ringCtrl.dispose();
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _colourCtrl.dispose();
    _priceCtrl.dispose();
    _approxPriceCtrl.dispose();
    super.dispose();
  }

  void _next(BuildContext context, PigeonIdState state) {
    if (!state.canProceedToPhotos) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).pigeonFormValidation),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    // Final submit requires a payment method; block here so the user isn't
    // stuck on a disabled button at the review step with no explanation.
    if (nonEmptyPaymentMethods(state.paymentMethods).isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).pleaseSelectAtLeastOnePaymentMethod,
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<PigeonIdBloc>(),
          child: PigeonIdPhotosPage(),
        ),
      ),
    );
  }

  void _openPhotos(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<PigeonIdBloc>(),
          child: const PigeonIdPhotosPage(isEditMode: true),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PigeonIdBloc, PigeonIdState>(
      listenWhen: (prev, curr) =>
          curr.status == PigeonIdStatus.updated ||
          curr.status == PigeonIdStatus.editRequestSubmitted ||
          (curr.status == PigeonIdStatus.error &&
              prev.status == PigeonIdStatus.updating),
      listener: (context, state) {
        if (state.status == PigeonIdStatus.editRequestSubmitted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).birdEditRequestSent),
              backgroundColor: AppColors.success,
            ),
          );
        } else if (state.status == PigeonIdStatus.updated) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).birdDataUpdated),
              backgroundColor: AppColors.success,
            ),
          );
        } else if (state.status == PigeonIdStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.errorMessage ??
                    AppLocalizations.of(context).errorOccurred,
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final isEditMode = state.editingId != null;
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            title: isEditMode
                ? AppLocalizations.of(context).editBird
                : AppLocalizations.of(context).digitalId,
          ),
          body: Column(
            children: [
              if (!isEditMode)
                PigeonStepHeader(
                  current: 1,
                  total: 4,
                  label: AppLocalizations.of(context).pigeonBasicData,
                ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (state.requiresEditApproval) ...[
                        const _EditApprovalNotice(),
                        const SizedBox(height: 16),
                      ],
                      // ── Ring number ──────────────────────────────────
                      PigeonFieldLabel(
                        text: AppLocalizations.of(context).ringNumberRequired,
                      ),
                      const SizedBox(height: 6),
                      PigeonAppInput(
                        controller: _ringCtrl,
                        hint: AppLocalizations.of(context).migratedText166,
                        onChanged: (v) => context.read<PigeonIdBloc>().add(
                          PigeonIdRingNumberChanged(v),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ── Name ─────────────────────────────────────────
                      PigeonFieldLabel(
                        text: AppLocalizations.of(context).displayName,
                      ),
                      const SizedBox(height: 6),
                      PigeonAppInput(
                        controller: _nameCtrl,
                        hint: AppLocalizations.of(context).displayNameHint,
                        onChanged: (v) => context.read<PigeonIdBloc>().add(
                          PigeonIdNameChanged(v),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ── Description ───────────────────────────────────
                      PigeonFieldLabel(
                        text: AppLocalizations.of(context).description,
                      ),
                      const SizedBox(height: 6),
                      PigeonAppInput(
                        controller: _descCtrl,
                        hint: AppLocalizations.of(context).birdDescBriefHint,
                        maxLines: 3,
                        onChanged: (v) => context.read<PigeonIdBloc>().add(
                          PigeonIdDescriptionChanged(v),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ── Gender ───────────────────────────────────────
                      PigeonFieldLabel(
                        text: AppLocalizations.of(context).genderRequired,
                      ),
                      const SizedBox(height: 8),
                      _GenderSelector(
                        selected: state.gender,
                        onChanged: (g) => context.read<PigeonIdBloc>().add(
                          PigeonIdGenderChanged(g),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ── Colour ───────────────────────────────────────
                      PigeonFieldLabel(
                        text: AppLocalizations.of(context).birdColour,
                      ),
                      const SizedBox(height: 6),
                      PigeonAppInput(
                        controller: _colourCtrl,
                        hint: AppLocalizations.of(context).birdColourHint,
                        onChanged: (v) => context.read<PigeonIdBloc>().add(
                          PigeonIdColourChanged(v),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ── Price ────────────────────────────────────────
                      PigeonFieldLabel(
                        text: priceFieldLabel(context),
                      ),
                      const SizedBox(height: 6),
                      PigeonAppInput(
                        controller: _priceCtrl,
                        hint: AppLocalizations.of(context).priceHint,
                        keyboardType: TextInputType.number,
                        onChanged: (v) => context.read<PigeonIdBloc>().add(
                          PigeonIdPriceChanged(v),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ── Approximate price ─────────────────────────────
                      PigeonFieldLabel(
                        text: AppLocalizations.of(
                          context,
                        ).pedigreeApproximatePriceLabel,
                      ),
                      const SizedBox(height: 6),
                      PigeonAppInput(
                        controller: _approxPriceCtrl,
                        hint: AppLocalizations.of(
                          context,
                        ).pedigreeApproximatePriceLabel,
                        keyboardType: TextInputType.number,
                        onChanged: (v) => context.read<PigeonIdBloc>().add(
                          PigeonIdApproximatePriceChanged(v),
                        ),
                      ),

                      // ── List in market ───────────────────────────────
                      // Edit-only: a new bird is always saved unlisted and
                      // goes live only via the explicit "publish" button on
                      // the card page, so the seller always sees that step.
                      if (isEditMode && !state.requiresEditApproval) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppLocalizations.of(context).listInMarket,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      AppLocalizations.of(
                                        context,
                                      ).listInMarketDesc,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: state.isMarketListed,
                                onChanged: (v) => context
                                    .read<PigeonIdBloc>()
                                    .add(PigeonIdMarketListedChanged(v)),
                                activeThumbColor: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ],

                      // ── Photos (edit only) ────────────────────────────
                      // Create mode adds photos in its own step; editing
                      // reuses that page and returns here.
                      if (isEditMode) ...[
                        const SizedBox(height: 16),
                        _EditPhotosTile(
                          photos: state.photoPaths,
                          onTap: () => _openPhotos(context),
                        ),
                      ],

                      // ── Payment methods ───────────────────────────────
                      const SizedBox(height: 16),
                      PigeonFieldLabel(
                        text: localizedText(
                          ar: 'طرق الدفع المتاحة للشراء',
                          en: 'Payment methods for buyers',
                        ),
                      ),
                      const SizedBox(height: 8),
                      PaymentMethodsEditor(
                        value: state.paymentMethods,
                        onChanged: (v) => context.read<PigeonIdBloc>().add(
                          PigeonIdPaymentMethodsChanged(v),
                        ),
                      ),

                      // ── Bird status (edit only) ───────────────────────
                      // Listing/sale state isn't part of an edit request.
                      if (isEditMode && !state.requiresEditApproval) ...[
                        const SizedBox(height: 16),
                        PigeonFieldLabel(
                          text: AppLocalizations.of(context).birdStatus,
                        ),
                        const SizedBox(height: 8),
                        _BirdStatusSelector(
                          selected: state.birdStatus,
                          onChanged: (s) => context.read<PigeonIdBloc>().add(
                            PigeonIdStatusChanged(s),
                          ),
                        ),
                      ],

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),

              isEditMode
                  ? PigeonNextButton(
                      label: state.status == PigeonIdStatus.updating
                          ? AppLocalizations.of(context).saving
                          : state.requiresEditApproval
                              ? AppLocalizations.of(context).sendForReview
                              : AppLocalizations.of(context).saveChanges,
                      enabled:
                          state.isReadyToSubmit &&
                          state.status != PigeonIdStatus.updating,
                      onTap: () =>
                          context.read<PigeonIdBloc>().add(PigeonIdSubmitted()),
                    )
                  : PigeonNextButton(
                      label: AppLocalizations.of(context).nextAddPhotos,
                      enabled: state.canProceedToPhotos,
                      onTap: () => _next(context, state),
                    ),
            ],
          ),
        );
      },
    );
  }
}

// ── Gender selector ──────────────────────────────────────────────────────────

class _GenderSelector extends StatelessWidget {
  final PigeonGender selected;
  final ValueChanged<PigeonGender> onChanged;

  const _GenderSelector({required this.selected, required this.onChanged});

  List<
    ({PigeonGender gender, String label, String emoji, Color color, Color bg})
  >
  _options(AppLocalizations l) => [
    (
      gender: PigeonGender.male,
      label: l.male,
      emoji: '🔵',
      color: AppColors.blue,
      bg: AppColors.blueLight,
    ),
    (
      gender: PigeonGender.female,
      label: l.female,
      emoji: '🔴',
      color: AppColors.red,
      bg: AppColors.redLight,
    ),
    (
      gender: PigeonGender.unspecified,
      label: l.genderUnspecified,
      emoji: '⚪',
      color: AppColors.textSecondary,
      bg: AppColors.pageBackground,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final options = _options(AppLocalizations.of(context));
    return Row(
      children: options.asMap().entries.map((e) {
        final idx = e.key;
        final option = e.value;
        return Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.only(end: idx < 2 ? 8 : 0),
            child: _GenderOption(
              label: option.label,
              emoji: option.emoji,
              isSelected: selected == option.gender,
              selectedColor: option.color,
              selectedBg: option.bg,
              onTap: () => onChanged(option.gender),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _GenderOption extends StatelessWidget {
  final String label;
  final String emoji;
  final bool isSelected;
  final Color selectedColor;
  final Color selectedBg;
  final VoidCallback onTap;

  const _GenderOption({
    required this.label,
    required this.emoji,
    required this.isSelected,
    required this.selectedColor,
    required this.selectedBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? selectedColor : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isSelected ? selectedColor : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Bird status selector (edit mode only) ────────────────────────────────────

class _BirdStatusSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const _BirdStatusSelector({required this.selected, required this.onChanged});

  List<({String value, String label, Color color})> _options(
    AppLocalizations l,
  ) => [
    (value: 'available', label: l.available, color: AppColors.success),
    (value: 'inactive', label: l.inactive, color: AppColors.textSecondary),
    (value: 'sold', label: l.statusSold, color: AppColors.blue),
  ];

  @override
  Widget build(BuildContext context) {
    final options = _options(AppLocalizations.of(context));
    return Row(
      children: options.asMap().entries.map((e) {
        final idx = e.key;
        final option = e.value;
        final isSelected = selected == option.value;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(option.value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsetsDirectional.only(end: idx < 2 ? 8 : 0),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? option.color.withValues(alpha: 0.12)
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? option.color : AppColors.border,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Text(
                option.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? option.color : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _EditApprovalNotice extends StatelessWidget {
  const _EditApprovalNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.verified_user_outlined,
            color: AppColors.primary,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppLocalizations.of(context).birdEditRequiresApprovalNote,
              textAlign: TextAlign.start,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Photos tile (edit mode) ──────────────────────────────────────────────────

class _EditPhotosTile extends StatelessWidget {
  final List<String> photos;
  final VoidCallback onTap;

  const _EditPhotosTile({required this.photos, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            SizedBox(
              height: 48,
              width: 48,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: photos.isEmpty
                    ? Container(
                        color: AppColors.primaryLight,
                        child: const Icon(
                          Icons.photo_library_outlined,
                          color: AppColors.primary,
                        ),
                      )
                    : photos.first.startsWith('http')
                        ? Image.network(photos.first, fit: BoxFit.cover)
                        : Image.file(File(photos.first), fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.editBirdPhotos,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    localizedText(
                      ar: '${photos.length} / ٨ صور',
                      en: '${photos.length} / 8 photos',
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textHint,
            ),
          ],
        ),
      ),
    );
  }
}
