# Test Flow — Pedigree Tree Inline Card Editing

Manual test steps for inline ring/name/description editing on pedigree tree
cards (`PedigreeInlineEditableTreeCard`,
`lib/features/pedigrees/view/widgets/pedigree_tree_inline_card.dart`).
Mobile-only — customer/seller flow, no dashboard/manager surface involved.

This replaces the old behavior where tapping **any** filled tree card
navigated straight to the full add/edit bird form. It's wired once into
`PedigreeTreePage`'s `_TreeBody`, so it applies on every page that renders
that shared page: `My Birds` → bird → `Pedigree tree`, a bird's detail page,
the post-OCR-scan-review tree, and the pre-print certificate review step.
Read-only trees (viewing another profile's bird) are unaffected — they still
render the plain, non-interactive card.

## Setup

- A profile (seller or customer) with at least one bird that has a saved
  pedigree tree with father + mother filled in (2+ generations).
- Reach the tree from at least two different entry points to confirm the
  behavior is shared, not duplicated per-page: `My Birds` → a bird → tab, and
  a bird's detail page's pedigree section.

## Happy path

1. Open a bird's pedigree tree. Tap the **ring number** on any filled card
   → it turns into a text field in place, keyboard opens, existing value
   pre-filled.
2. Change the ring number and press the keyboard's "next" action (or tap
   elsewhere on the card, not outside it) → the ring commits (a brief
   spinner shows next to the expand icon while saving) and the field
   auto-advances into the **name** field, already focused.
3. Type a name, tap outside the card → the name commits and the field
   closes back to plain text showing the new value.
4. Tap the **description** area → it becomes a multiline field; type a
   longer note that wraps to 2–3 lines, tap outside → commits, card grows
   to fit the new text.
5. Confirm the small **expand icon** (top-right of the card header) still
   opens the full add/edit bird form (photo, sex, status, sale/OLR fields)
   for anything not editable inline; saving there also refreshes the card.
6. Tap an **empty ("+") slot** → confirm it still opens the full add-bird
   form (sex pre-set from the slot's position) rather than any inline
   field — there's no bird yet to edit in place.

## Edge cases

- **Failed save** (turn off network mid-edit, or enter a ring number that
  duplicates another of your birds): the field reverts to its previous
  value and a red snackbar shows the backend's error message; the card
  stays interactive.
- **Rapid ring → name → description edits on the same card**: confirm each
  commits independently (no lost edits, no fields silently reverting) even
  while the previous field's save is still in flight — the auto-advance
  from ring to name does not wait for the ring's save to finish.
- **Editing while another card's save is in flight**: unaffected — saves
  are per-card, keyed by `birdId`.
- **Editing during the certificate-review step**: from the export flow,
  pick a template, then tap a card's name/description on the tree page
  (the "Reviewing '<template>' — tap any bird to edit" bar is showing) —
  confirm the edit commits and `Continue` proceeds with the updated data.
- **RTL / Arabic locale**: switch the app language and repeat — hint text
  and placeholder text ("+ إضافة اسم" / "+ إضافة وصف") render correctly,
  fields still edit left-to-right where appropriate (ring number).
- **Read-only view** (viewing another profile's bird's tree): confirm cards
  are not tappable at all — no inline fields, no navigation.

## API sanity check

- `PATCH /pedigrees/birds/<id>/` — now called once per committed field
  (`ring_number`, `name`, or `description`) instead of the old flow's one
  bulk `PATCH` from the full form. Confirm the backend's existing ring
  uniqueness/parent-cycle validation still triggers correctly and surfaces
  through the snackbar.
