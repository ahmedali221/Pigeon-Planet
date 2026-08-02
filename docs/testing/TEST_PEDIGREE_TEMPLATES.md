# Test Flow — Pedigree Certificate Templates

Manual test steps for the multi-template pedigree certificate export feature
(`lib/features/pedigrees/...`). Mobile-only — customer/seller flow, no
dashboard/manager surface involved.

## Setup

- A profile (seller or customer) with at least one bird that has a saved
  pedigree tree with father + mother filled in (2+ generations), and ideally
  one paternal grandparent so a 3-generation export can be tested.
- A second bird with **no** ancestors saved at all (generation 0 only), to
  exercise the empty-placeholder-card path.
- One bird with a photo URL, one without, to exercise the photo/circle-photo
  placeholder paths.

## Happy path

1. Open a bird's pedigree tree (`My Birds` → a bird → `Pedigree tree` tab).
2. Tap the download icon in the app bar → the export bottom sheet opens with
   generation-depth chips (0–6) and a "View" row.
3. Pick a generation depth (e.g. the deepest one filled in) → tap "View".
4. **New:** the "Choose a certificate template" page opens, showing all 5
   templates (Detailed, Classic Frame, Modern Badge, Maroon Ledger, Origin
   Ledger) as a 2-column grid with a mockup thumbnail + name + description.
5. Tap **Detailed** → the certificate preview opens showing the original
   design (photo box, owner/loft contact block, colorable grid, QR
   placeholder footer). Confirm the "Tap a card's title (✏️) to change its
   color" banner is visible and tapping a card header opens the color picker.
6. Go back → repeat step 3–4 → tap **Classic Frame** → preview shows the
   gold-bordered page, sharp shadowed cards, and right-angle connector lines
   from the self card to the father/mother cards (and from those to their
   own parents, if a deeper generation was selected). Confirm the recolor
   banner is **not** shown and tapping a card header does nothing.
7. Repeat for **Modern Badge** → rounded card, circular photo, light-blue
   self-card header, yellow ancestor headers each showing ♂ (father-side) or
   ♀ (mother-side), a "PIGEON LOFT"/loft-name badge and QR box in the footer.
8. Repeat for **Maroon Ledger** → maroon-bordered, light-gray-filled rounded
   cards, "C" (father-side) / "H" (mother-side) labels on every ancestor
   card, underlined title.
9. Repeat for **Origin Ledger** → thin gray sharp cards, a subtitle line
   under the title showing the owner's country/city (hidden if empty), "C"/"H"
   labels, small square photo box.
10. From any template's preview, tap **Image** → confirm the filename dialog
    → confirm the native share sheet opens with a PNG.
11. Tap **PDF** → confirm the filename dialog → confirm the native share
    sheet opens with a single-page A4 PDF that visually matches the preview.

## Edge cases

- **No ancestors saved** (generation-0-only bird): every template should
  still render its ancestor-generation cards as empty/blank placeholders in
  the same shape as a filled card — not a hole in the grid.
- **No photo URL**: Detailed/Modern Badge/Origin Ledger should show their
  respective placeholder icon (square/circle/square) instead of erroring.
- **Deep tree (generation 5 or 6 selected)**: confirm the compact >4-generation
  layout still renders without overflow/exceptions in all 5 templates, and
  that Classic Frame's connector lines still connect every parent→children
  pair at every rendered depth, not just gen 0→1.
- **RTL / Arabic locale**: switch the app language to Arabic and repeat the
  picker + each template's preview — card body text (name, facts) renders
  RTL-aligned per the existing convention; template chrome (borders, header
  bars) is unaffected by direction.
- **Back navigation**: from the template picker, back button returns to the
  export bottom sheet's generation chips without any residual navigation
  stack issues; from the certificate preview, back returns to the picker.

## API sanity check (no backend changes in this feature)

- `GET /pedigrees/birds/` — unchanged; confirm no new fields were expected or
  required for the templates to render (all 5 templates work purely off data
  already fetched by `PedigreeTreeCubit`).
