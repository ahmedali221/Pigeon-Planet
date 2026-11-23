import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../../subscriptions/model/add_on_model.dart';
import '../../../subscriptions/services/addon_access.dart';
import '../../model/pedigree_medication_model.dart';
import '../../viewmodel/pedigree_medications_cubit.dart';
import '../../../../l10n/app_localizations.dart';

// Medication logging is gated behind the `medication_log` subscription
// add-on — checked proactively here so a user without it never reaches the
// add form, instead of filling it out only for the backend to reject it.
// Mirrors PedigreeMedicationSerializer.create's guard. Editing an existing
// record is unaffected — only creation is gated, on mobile and backend alike.
Future<void> _startAddMedication(BuildContext context) async {
  bool hasAccess;
  try {
    hasAccess = await ensureAddonAccess(
      context,
      addOnCode: AddOnCodes.medicationLog,
      bodyAr:
          'سجل الأدوية غير مفعّل في اشتراكك الحالي. '
          'يمكنك طلب هذه الإضافة.',
      bodyEn:
          'The medication log is not included in your current subscription. '
          'You can request this add-on.',
    );
  } catch (_) {
    hasAccess = true;
  }
  if (!context.mounted) return;
  if (!hasAccess) return;
  showMedicationForm(context);
}

/// "ما تم تقديمه من علاج للطائر " — treatment/medication log for the owner's loft as a whole,
/// independent of any single pedigree bird
/// (تاريخ العلاج / نوع العلاج / الجرعة / ملاحظات).
class LoftMedicationsPage extends StatelessWidget {
  const LoftMedicationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PedigreeMedicationsCubit>(
      create: (_) => sl<PedigreeMedicationsCubit>()..load(),
      child: const _LoftMedicationsView(),
    );
  }
}

class _LoftMedicationsView extends StatelessWidget {
  const _LoftMedicationsView();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: PPWAppBar(
        title: l.pedigreeMedicationsTitle,
        showCartAction: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _startAddMedication(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(l.pedigreeAddButton),
      ),
      body: BlocBuilder<PedigreeMedicationsCubit, PedigreeMedicationsState>(
        builder: (context, state) {
          if (state.status == PedigreeMedicationsStatus.loading &&
              state.medications.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == PedigreeMedicationsStatus.error &&
              state.medications.isEmpty) {
            return Center(
              child: Text(
                state.errorMessage ?? l.errorOccurred,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            );
          }
          if (state.medications.isEmpty) {
            return _EmptyMedicationsState(
              message: l.pedigreeNoMedicationsMessage,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: state.medications.length,
            itemBuilder: (context, index) {
              final medication = state.medications[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _MedicationCard(medication: medication),
              );
            },
          );
        },
      ),
    );
  }
}

class _EmptyMedicationsState extends StatelessWidget {
  final String message;
  const _EmptyMedicationsState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.medication_outlined,
            size: 48,
            color: AppColors.textHint,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _MedicationCard extends StatelessWidget {
  final PedigreeMedicationModel medication;
  const _MedicationCard({required this.medication});

  Future<void> _confirmDelete(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      // Pop with the dialog's own context: the Loft tab runs in a nested
      // shell navigator while showDialog uses the root one, so popping with
      // the page context closed the medications page instead of the dialog
      // and the delete never ran.
      builder: (dialogContext) => AlertDialog(
        title: Text(l.pedigreeDeleteMedicationTitle),
        content: Text(l.pedigreeDeleteMedicationConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final cubit = context.read<PedigreeMedicationsCubit>();
    final succeeded = await cubit.delete(medication.id);
    if (succeeded || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(cubit.state.errorMessage ?? l.errorOccurred)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => showMedicationDetail(context, medication),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.medication_outlined,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medication.treatmentType.isEmpty
                          ? '—'
                          : medication.treatmentType,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l.pedigreeMedicationSummary(
                        medication.treatmentDate ?? '—',
                        medication.dosage.isEmpty ? '—' : medication.dosage,
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if ((medication.notes ?? '').isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        medication.notes!,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textHint,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.edit_outlined, size: 18),
                onPressed: () =>
                    showMedicationForm(context, initial: medication),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: AppColors.error,
                ),
                onPressed: () => _confirmDelete(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet showing the full, untruncated details of one medication
/// record — reachable by tapping anywhere on its list tile.
Future<void> showMedicationDetail(
  BuildContext context,
  PedigreeMedicationModel medication,
) async {
  final l = AppLocalizations.of(context);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          20 + MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.medication_outlined,
                    size: 22,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    medication.treatmentType.isEmpty
                        ? '—'
                        : medication.treatmentType,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _DetailRow(
              label: l.pedigreeTreatmentDateLabel,
              value: medication.treatmentDate ?? '—',
            ),
            const SizedBox(height: 14),
            _DetailRow(
              label: l.pedigreeDosageLabel,
              value: medication.dosage.isEmpty ? '—' : medication.dosage,
            ),
            const SizedBox(height: 14),
            _DetailRow(
              label: l.pedigreeMedicationNotesLabel,
              value: (medication.notes ?? '').isEmpty ? '—' : medication.notes!,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      showMedicationForm(context, initial: medication);
                    },
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(l.edit),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      minimumSize: const Size.fromHeight(46),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: Text(l.close),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      minimumSize: const Size.fromHeight(46),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
        ),
      ],
    );
  }
}

/// Add/edit bottom sheet for a single loft medication record.
Future<void> showMedicationForm(
  BuildContext context, {
  PedigreeMedicationModel? initial,
}) async {
  final l = AppLocalizations.of(context);
  final cubit = context.read<PedigreeMedicationsCubit>();
  final typeCtrl = TextEditingController(text: initial?.treatmentType ?? '');
  final dosageCtrl = TextEditingController(text: initial?.dosage ?? '');
  final notesCtrl = TextEditingController(text: initial?.notes ?? '');
  String? treatmentDate = initial?.treatmentDate;
  bool isSaving = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
        ),
        child: StatefulBuilder(
          builder: (sheetContext, setState) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    initial == null
                        ? l.pedigreeAddMedicationTitle
                        : l.pedigreeEditMedicationTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l.pedigreeTreatmentDateLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: sheetContext,
                        initialDate:
                            DateTime.tryParse(treatmentDate ?? '') ?? now,
                        firstDate: DateTime(now.year - 20),
                        lastDate: now,
                      );
                      if (picked != null) {
                        setState(() {
                          treatmentDate = picked
                              .toIso8601String()
                              .split('T')
                              .first;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined, size: 16),
                          const SizedBox(width: 8),
                          Text(treatmentDate ?? l.pedigreeChooseDateHint),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l.pedigreeTreatmentTypeLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: typeCtrl,
                    decoration: InputDecoration(
                      hintText: l.pedigreeTreatmentTypeHint,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l.pedigreeDosageLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: dosageCtrl,
                    decoration: InputDecoration(
                      hintText: l.pedigreeDosageHint,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l.pedigreeMedicationNotesLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: notesCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: l.pedigreeMedicationNotesLabel,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: isSaving
                          ? null
                          : () async {
                              setState(() => isSaving = true);
                              final succeeded = await cubit.save(
                                id: initial?.id,
                                payload: {
                                  'treatment_date': treatmentDate,
                                  'treatment_type': typeCtrl.text.trim(),
                                  'dosage': dosageCtrl.text.trim(),
                                  'notes': notesCtrl.text.trim(),
                                },
                              );
                              if (!sheetContext.mounted) return;
                              if (succeeded) {
                                Navigator.pop(sheetContext);
                                return;
                              }
                              setState(() => isSaving = false);
                              ScaffoldMessenger.of(sheetContext).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    cubit.state.errorMessage ?? l.errorOccurred,
                                  ),
                                ),
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(l.save),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}
