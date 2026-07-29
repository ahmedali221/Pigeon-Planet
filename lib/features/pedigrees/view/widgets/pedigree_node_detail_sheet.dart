import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../model/pedigree_tree_model.dart';
import '../../viewmodel/pedigree_tree_cubit.dart';
import 'pedigree_node_form.dart';
import 'package:pigeon_planet/l10n/app_localizations.dart';
import 'package:pigeon_planet/core/locale/localized_text.dart';

void showPedigreeNodeDetail({
  required BuildContext context,
  required PedigreeNode node,
  required bool isReadOnly,
  required PedigreeTreeCubit cubit,
  required String treeKey,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _PedigreeNodeDetailSheet(
      node: node,
      isReadOnly: isReadOnly,
      cubit: cubit,
      treeKey: treeKey,
    ),
  );
}

class _PedigreeNodeDetailSheet extends StatelessWidget {
  final PedigreeNode node;
  final bool isReadOnly;
  final PedigreeTreeCubit cubit;
  final String treeKey;

  const _PedigreeNodeDetailSheet({
    required this.node,
    required this.isReadOnly,
    required this.cubit,
    required this.treeKey,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle bar
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                children: [
                  _GenCircle(gen: node.generation),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          PedigreeNode.positionLabel(node.position),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          PedigreeNode.generationName(node.generation),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isReadOnly)
                    IconButton(
                      onPressed: () => _openEdit(context),
                      icon: const Icon(
                        Icons.edit_rounded,
                        color: AppColors.primary,
                      ),
                      tooltip: l.edit,
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Content
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.all(20),
                children: [
                  if (node.photo?.trim().isNotEmpty == true) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        node.photo!,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                  _InfoRow(
                    icon: Icons.tag_rounded,
                    label: l.rqmAldbla,
                    value: node.ringNumber,
                    valueColor: AppColors.primary,
                    valueBold: true,
                  ),
                  if (node.name != null)
                    _InfoRow(
                      icon: Icons.pets_rounded,
                      label: l.pedigreeNameLabel,
                      value: node.name!,
                    ),
                  if (node.owner != null)
                    _InfoRow(
                      icon: Icons.person_rounded,
                      label: l.pedigreeOwnerLabel,
                      value: node.owner!,
                    ),
                  if (node.breed != null)
                    _InfoRow(
                      icon: Icons.category_rounded,
                      label: l.description,
                      value: node.breed!,
                    ),
                  if (node.notes?.trim().isNotEmpty == true)
                    _InfoRow(
                      icon: Icons.notes_rounded,
                      label: l.notes,
                      value: node.notes!.trim(),
                    ),
                  if (node.gender != null)
                    _InfoRow(
                      icon: node.gender == 'male'
                          ? Icons.male_rounded
                          : Icons.female_rounded,
                      label: l.gender,
                      value: node.gender == 'male' ? l.male : l.female,
                      valueColor: node.gender == 'male'
                          ? AppColors.blue
                          : AppColors.purple,
                    ),
                  if (node.raceResults.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      l.racingType12,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final result in node.raceResults)
                      Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.emoji_events_rounded,
                              size: 16,
                              color: AppColors.orange,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              result,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                  if (!isReadOnly) ...[
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () => _openEdit(context),
                        icon: const Icon(Icons.edit_rounded, size: 18),
                        label: Text(
                          l.migratedText151,
                          style: TextStyle(fontWeight: FontWeight.bold),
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
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openEdit(BuildContext context) async {
    final updated = await showModalBottomSheet<PedigreeNode>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditSheet(node: node, cubit: cubit, treeKey: treeKey),
    );
    if (updated != null && context.mounted) {
      Navigator.pop(context);
    }
  }
}

class _EditSheet extends StatefulWidget {
  final PedigreeNode node;
  final PedigreeTreeCubit cubit;
  final String treeKey;

  const _EditSheet({
    required this.node,
    required this.cubit,
    required this.treeKey,
  });

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late PedigreeNode? _draft;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _draft = widget.node;
  }

  Future<void> _save() async {
    final draft = _draft;
    if (draft == null || draft.ringNumber.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).migratedText152),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    await widget.cubit.upsertNode(widget.treeKey, draft);
    if (!mounted) return;

    if (widget.cubit.state.status == PedigreeTreeStatus.error) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.cubit.state.errorMessage ??
                AppLocalizations.of(context).save11,
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    Navigator.pop(context, draft);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l.migratedText153,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l.save),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.all(20),
                children: [
                  PedigreeNodeForm(
                    position: widget.node.position,
                    initialValue: widget.node,
                    ringRequired: true,
                    onChanged: (node) => _draft = node,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool valueBold;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.valueBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: valueBold ? FontWeight.bold : FontWeight.w500,
                    color: valueColor ?? AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GenCircle extends StatelessWidget {
  final int gen;
  const _GenCircle({required this.gen});

  @override
  Widget build(BuildContext context) {
    final color = switch (gen) {
      0 => AppColors.primary,
      1 => AppColors.blue,
      2 => AppColors.purple,
      3 => AppColors.orange,
      _ => AppColors.textSecondary,
    };
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          gen == 0 ? '🕊️' : localizedText(ar: 'ج$gen', en: 'C$gen'),
          style: TextStyle(
            fontSize: gen == 0 ? 22 : 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}
