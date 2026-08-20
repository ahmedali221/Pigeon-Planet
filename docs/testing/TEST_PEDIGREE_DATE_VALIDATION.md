# Test Flow — Pedigree Ancestor Birthday Validation

Manual test steps for the fix to a reported bug: a pedigree bird could be
saved with a birth date (`birthday` / تاريخ الميلاد) older than (or equal
to) its father/mother — or even an earlier ancestor further up the tree —
which is chronologically impossible.

**Backend:** `PedigreeBirdValidator._validate_parents` /
`_ancestor_birthday_conflicts` / `_validate_descendants` /
`_descendant_birthday_conflicts` in
`../PPW/apps/pedigrees/services.py`. Now walks the **full** ancestor chain
(not just direct father/mother) when a bird is created/updated, and also
checks **descendants** when an existing bird's own birthday is edited.
Applies to normal CRUD (`PedigreeBirdViewSet`) and the OCR
certificate-review save path (`PedigreeReviewedBirdService`) — both route
through the same validator.

**Mobile:** `PedigreeBirdFormPage._submit()` in
`lib/features/pedigrees/view/pages/pedigree_bird_form_page.dart` adds an
instant client-side check against the currently-selected father/mother's
birthday (fetched via `_seedParentLabels` on edit, or from the picked bird
on select) before hitting the API — this only covers direct parents; the
full ancestor-chain rule is enforced server-side regardless.

Mobile-only feature surface — customer/seller flow, no dashboard/manager
surface involved (pedigree birds are private, profile-owned records).

## Setup

- A profile (seller or customer) with at least 2 existing pedigree birds
  that have birthdays set, one older than the other (e.g. bird A:
  2020-01-01, bird B: 2022-01-01).

## Happy path

1. Open **Add pedigree bird**, set birthday to a date, pick a father whose
   birthday is earlier → saves normally, no error.
2. Repeat with a mother whose birthday is earlier → saves normally.
3. Build a 2-generation tree (bird → its father → the father's own father)
   where every generation's birthday is strictly increasing going down the
   tree → all saves succeed.

## Edge cases

- **Direct parent, same/later birthday:** add a bird with birthday
  2020-01-01, pick a father with birthday 2021-01-01 (or 2020-01-01,
  exactly equal) → red snackbar
  ("The birth date must be after the selected parent's birth date" /
  Arabic equivalent) fires **before** any network call; save is blocked.
- **Grandparent violation (server-only, no client check):** create bird C
  with birthday 2019-01-01 and no parents. Create bird B with father = C
  and **no birthday of its own**. Create bird A with father = B and
  birthday **2018-01-01** (before grandfather C's 2019-01-01, but B has no
  birthday for the client to compare against, so the client-side check
  can't catch it and the request reaches the API) → confirm the **API
  response** rejects it with "This bird's birthday must be after every
  ancestor's birthday." on the `father` field, surfaced via the standard
  snackbar/error path.
- **Editing an existing parent's birthday later than its child's:** open an
  existing bird that is already someone's father/mother, edit its
  `birthday` to a date **on or after** one of its recorded children's
  birthday → save is rejected with "A descendant of this bird already has
  a birthday on or before this date." on the `birthday` field.
- **Editing a field other than birthday on that same parent:** confirm
  editing e.g. the name/description of a bird that has descendants, without
  touching `birthday`, still saves normally (the descendant check only
  runs when `birthday` actually changes).
- **Clearing a parent:** pick a father/mother, then tap clear (✕) → no
  birthday comparison happens, saves normally regardless of dates.
- **No birthday on either side:** child or parent has no birthday set →
  no chronology check fires (existing behavior, unchanged) — still saves.
- **Cycle + chronology together:** confirm the existing "Parent relationship
  would create a cycle" check still fires independently and doesn't get
  confused with the new birthday checks.
- **RTL / Arabic locale:** switch the app language and repeat the direct
  parent case → the Arabic error message renders correctly.

## API sanity check

- `POST /pedigrees/birds/` and `PATCH /pedigrees/birds/<id>/` with a
  `birthday` that is on/after a linked `father`/`mother`'s (or any further
  ancestor's) `birthday` → `400` with
  `{"father": ["This bird's birthday must be after every ancestor's birthday."]}`
  or the equivalent `mother` key.
- `PATCH /pedigrees/birds/<id>/` changing `birthday` on a bird that already
  has recorded children/descendants with an earlier-or-equal birthday →
  `400` with
  `{"birthday": ["A descendant of this bird already has a birthday on or before this date."]}`.
- OCR review save (`PATCH /pedigrees/documents/<id>/`, the reviewed-nodes
  payload) with an ancestor chain violating chronology → same validation
  error surfaces through the review-save response.
