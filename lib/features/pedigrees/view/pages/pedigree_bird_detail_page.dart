import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/ppw_app_bar.dart';
import '../../model/pedigree_bird_model.dart';
import '../../model/pedigree_reference_data.dart';
import '../../viewmodel/pedigree_birds_bloc.dart';
import '../../viewmodel/pedigree_birds_event.dart';
import '../../viewmodel/pedigree_birds_state.dart';
import '../../viewmodel/pedigree_tree_cubit.dart';
import 'pedigree_bird_form_page.dart';
import 'pedigree_related_birds_page.dart';
import 'pedigree_tree_page.dart';
import '../../../../l10n/app_localizations.dart';

class PedigreeBirdDetailPage extends StatelessWidget {
  final PedigreeBirdModel bird;

  const PedigreeBirdDetailPage({super.key, required this.bird});

  PedigreeBirdModel _resolve(PedigreeBirdsState state) {
    for (final b in state.birds) {
      if (b.id == bird.id) return b;
    }
    return bird;
  }

  String _parentLabel(PedigreeBirdsState state, int? id) {
    if (id == null) return '—';
    for (final b in state.birds) {
      if (b.id == id) return b.ringNumber;
    }
    return '#$id';
  }

  Future<void> _confirmDelete(BuildContext context, int id) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.pedigreeDeleteBirdTitle),
        content: Text(l.pedigreeDeleteBirdConfirm),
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
    if (ok == true && context.mounted) {
      context.read<PedigreeBirdsBloc>().add(PedigreeBirdDeleteRequested(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BlocConsumer<PedigreeBirdsBloc, PedigreeBirdsState>(
      listenWhen: (prev, curr) =>
          prev.status == PedigreeBirdsStatus.saving &&
          (curr.status == PedigreeBirdsStatus.loaded ||
              curr.status == PedigreeBirdsStatus.error),
      listener: (context, state) {
        if (state.status == PedigreeBirdsStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? l.pedigreeSaveFailedError),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
        // If this bird no longer exists (deleted), leave the page.
        final stillThere = state.birds.any((b) => b.id == bird.id);
        if (!stillThere) Navigator.pop(context);
      },
      builder: (context, state) {
        final b = _resolve(state);
        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          appBar: PPWAppBar(
            title: b.ringNumber,
            showCartAction: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      value: context.read<PedigreeBirdsBloc>(),
                      child: PedigreeBirdFormPage(initial: b),
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, b.id),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _HeaderCard(bird: b),
              const SizedBox(height: 12),
              _InfoCard(
                children: [
                  _InfoRow(l.pedigreeNameLabel, b.name.isEmpty ? '—' : b.name),
                  _InfoRow(l.pedigreeRingNumberLabel, b.ringNumber),
                  _InfoRow(
                    l.pedigreeRingColourLabel,
                    PedigreeRef.label(PedigreeRef.ringColours, b.ringColour),
                  ),
                  _InfoRow(
                    l.pedigreeStatusLabel,
                    PedigreeRef.label(PedigreeRef.statuses, b.status),
                  ),
                  _InfoRow(
                    l.gender,
                    PedigreeRef.label(PedigreeRef.sexes, b.sex),
                  ),
                  _InfoRow(
                    l.pedigreeOwnerLabel,
                    b.externalOwnerName.isEmpty ? '—' : b.externalOwnerName,
                  ),
                  _InfoRow(l.pedigreeBirthdayLabel, b.birthday ?? '—'),
                  _InfoRow(l.pedigreeRecordDateLabel, b.recordDate ?? '—'),
                  _InfoRow(
                    l.pedigreeApproximatePriceLabel,
                    b.approximatePrice ?? '—',
                  ),
                  _InfoRow(
                    l.pedigreeFatherLabel,
                    _parentLabel(state, b.father),
                  ),
                  _InfoRow(
                    l.pedigreeMotherLabel,
                    _parentLabel(state, b.mother),
                  ),
                  if (b.status == 'sold') ...[
                    _InfoRow(l.pedigreeSalePriceLabel, b.salePrice ?? '—'),
                    _InfoRow(
                      l.pedigreeBuyerNameLabel,
                      b.buyerName.isEmpty ? '—' : b.buyerName,
                    ),
                    _InfoRow(
                      l.pedigreeBuyerPhoneLabel,
                      b.buyerPhone.isEmpty ? '—' : b.buyerPhone,
                    ),
                  ],
                  if (b.status == 'active_olr' || b.status == 'lost_olr')
                    _InfoRow(
                      l.pedigreePointNameLabel,
                      b.pointName.isEmpty ? '—' : b.pointName,
                    ),
                  if (b.notes.isNotEmpty) _InfoRow(l.notes, b.notes),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Cross-source data: PedigreeTreeCubit is a separate
                    // singleton from PedigreeBirdsBloc, so force a reload to
                    // pick up any create/edit/delete made through this page.
                    final treeCubit = sl<PedigreeTreeCubit>()..load();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: treeCubit,
                          child: PedigreeTreePage(treeKey: b.ringNumber),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.account_tree_rounded),
                  label: Text(
                    l.pedigreeViewTreeButton,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PedigreeRelatedBirdsPage(
                            subject: b,
                            relation: PedigreeRelation.siblings,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.groups_outlined, size: 18),
                      label: Text(l.pedigreeSiblingsButton),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PedigreeRelatedBirdsPage(
                            subject: b,
                            relation: PedigreeRelation.offspring,
                          ),
                        ),
                      ),
                      icon: const Icon(
                        Icons.family_restroom_outlined,
                        size: 18,
                      ),
                      label: Text(l.pedigreeOffspringButton),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final PedigreeBirdModel bird;
  const _HeaderCard({required this.bird});

  @override
  Widget build(BuildContext context) {
    final colour = PedigreeRef.pigeonColour(bird.colour);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: colour?.colour ?? AppColors.inputBg,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: bird.photo.isNotEmpty
                ? Image.network(
                    bird.photo,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.flutter_dash, color: Colors.white),
                  )
                : const Icon(Icons.flutter_dash, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bird.ringNumber,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (bird.name.isNotEmpty)
                  Text(
                    bird.name,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                if (bird.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    bird.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.start,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
