/// Which side of the pedigree an ancestor position falls on. In this app's
/// position encoding (`f` = father/male parent, `m` = mother/female parent),
/// the *last* character of a non-root position always identifies whether
/// that ancestor is on the paternal (Cock) or maternal (Hen) line — true by
/// construction, regardless of how deep the position is, so the same rule
/// used for the visible generation-1 boxes in the reference designs extends
/// correctly to generations 2-6 as well.
enum PedigreeAncestorSide { none, male, female }

PedigreeAncestorSide pedigreeAncestorSideOf(String position) {
  if (position.isEmpty) return PedigreeAncestorSide.none;
  return position[position.length - 1] == 'f'
      ? PedigreeAncestorSide.male
      : PedigreeAncestorSide.female;
}
