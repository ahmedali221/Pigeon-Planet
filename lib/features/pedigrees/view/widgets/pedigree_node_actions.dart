import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/locale/localized_text.dart';
import '../../model/pedigree_bird_model.dart';
import '../../model/pedigree_birds_repository.dart';
import '../../model/pedigree_tree_model.dart';
import '../../viewmodel/pedigree_tree_cubit.dart';
import '../pages/pedigree_bird_form_page.dart';

/// Opens the full add/edit bird form for a pedigree-tree ancestor slot —
/// shared by the tree canvas and the loft bird detail page's ancestor list.
///
/// A filled slot opens its real, full [PedigreeBirdModel] in edit mode. An
/// empty slot opens the form in create mode (sex pre-set and locked from the
/// slot's position) and, once saved, wires the new bird's id into the
/// immediate child bird's father/mother FK before refreshing the tree.
Future<void> openPedigreeTreeNode({
  required BuildContext context,
  required String treeKey,
  required String position,
  required PedigreeNode? node,
  required PedigreeTreeCubit cubit,
  required bool isReadOnly,
}) async {
  if (isReadOnly) return;
  final repo = sl<PedigreeBirdsRepository>();

  if (node != null) {
    if (node.birdId == null) return;
    final result = await repo.getBird(node.birdId!);
    if (!context.mounted) return;
    result.fold(
      (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure.message),
          backgroundColor: AppColors.error,
        ),
      ),
      (bird) => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              PedigreeBirdFormPage(initial: bird, onSaved: (_) => cubit.load()),
        ),
      ),
    );
    return;
  }

  final sexHint = position.endsWith('f')
      ? 'male'
      : position.endsWith('m')
      ? 'female'
      : null;

  final childPosition = position.substring(0, position.length - 1);
  final childRing = cubit.state.trees[treeKey]?.nodes[childPosition]?.ringNumber;
  final slotLabel = PedigreeNode.positionLabel(position);
  final title = (childRing != null && childRing.isNotEmpty)
      ? localizedText(
          ar: 'تسجيل $slotLabel — $childRing',
          en: 'Register $slotLabel — $childRing',
        )
      : localizedText(
          ar: 'تسجيل $slotLabel',
          en: 'Register $slotLabel',
        );

  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => PedigreeBirdFormPage(
        initialSex: sexHint,
        titleOverride: title,
        hideParentSection: true,
        onSaved: (created) async {
          final childBirdId =
              cubit.state.trees[treeKey]?.nodes[childPosition]?.birdId;
          if (childBirdId != null) {
            final field = position.endsWith('f') ? 'father' : 'mother';
            final linkResult = await repo.updateBird(childBirdId, {
              field: created.id,
            });
            linkResult.fold((f) => throw Exception(f.message), (_) {});
          }
          await cubit.load();
        },
      ),
    ),
  );
}
