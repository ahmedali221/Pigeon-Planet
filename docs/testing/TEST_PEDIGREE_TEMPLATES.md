# Test Flow — Pedigree Certificate Templates

Manual test steps for the pedigree certificate export feature
(`lib/features/pedigrees/...`). Mobile-only — customer/seller flow, no
dashboard/manager surface involved.

Templates are **not** rendered client-side. `GET /pedigrees/templates/`
proxies a real external FastReport catalog (`pdf_id`/`reportName`/`title`/
`generations`), and every render (preview or final) is a backend call to
that provider — `POST /pedigrees/templates/preview/` (free, blank/sample
data) or `POST /pedigrees/generate/` (subscription-gated, real bird data).

## Setup

- A profile (seller or customer) with at least one bird that has a saved
  pedigree tree with father + mother filled in (2+ generations).
- An active pedigree subscription that entitles the profile to **some but
  not all** templates in the catalog (`pedigreeUnlimited: false`, a
  `selected_template_ids` list covering only part of the catalog) — needed
  to exercise both the real-data and sample-data preview paths in the same
  run.
- A second profile with **no** active pedigree subscription, to exercise
  the fully-locked catalog path.

## Happy path

1. Open a bird's pedigree tree (`My Birds` → a bird → `Pedigree tree` tab).
2. Tap the download icon in the app bar → the export bottom sheet opens with
   generation-depth chips (0–6) and a "View" row.
3. Pick a generation depth → tap the "View" row → the "Choose a certificate
   template" page opens.
4. Every template row loads **collapsed** — just the check/lock icon,
   title, generations subtitle, and a chevron. No preview and no network
   call has fired yet for any row at this point. Confirm:
   - Each row's subtitle correctly states the generations that template
     supports (a single value, a contiguous range, or a comma-separated
     list if the provider's supported depths aren't contiguous).
   - Locked rows additionally show "Requires subscription" under the
     subtitle.
5. Two separate tap targets on each row:
   - Tap the small **chevron button** (circular highlight, opposite side
     from the check/lock icon) → the row expands in place and *only now*
     fetches its preview:
     - Entitled templates show a preview banner reading "Preview with your
       real data at the chosen generations" and the PDF visibly contains
       the selected bird's real ring number/name/ancestors.
     - Locked templates show the lock icon, and a preview banner reading
       "Preview with sample data — not the final certificate" with
       blank/placeholder data.
     - Tap the chevron again → it collapses (the fetched preview stays
       cached in the cubit; re-expanding shows it instantly with no new
       network call). Expanding one row does not affect any other row.
   - Tap **anywhere else on the row** (not the chevron) → proceeds
     immediately, same as tapping a plain list item: entitled → step 6;
     locked → step 9. This works whether or not the row happens to be
     expanded at the time.
6. Tapping an **entitled** row → the tree page shows the certificate review
   bar ("Reviewing '<template>' — tap any bird to edit its data before
   continuing"). Tap a bird card to confirm edits are still possible before
   finalizing; tap Cancel to confirm it dismisses the bar without
   navigating (stays on the tree page, normal mode).
7. Repeat step 6 and tap **Continue** → the full certificate preview page
   opens, calling `/pedigrees/generate/` with the real bird tree and
   showing the rendered PDF full-page (no ambiguous icon-only toolbar —
   just the template title and a single "Download" icon).
8. Tap the **Download** icon → a bottom sheet opens styled like the
   pedigree-scan upload source picker (drag handle, title, icon-tile rows):
   **Download PDF**, **Save as image**, **Share**.
   - **Download PDF**: confirm a success snackbar ("Certificate saved as a
     PDF file") and that the file exists under the app's documents
     directory (`.../pedigree_certificates/pedigree_<name>.pdf`).
   - **Save as image**: confirm the gallery permission prompt (first run),
     then a success snackbar and the PNG appears in the "Pigeon Planet"
     album.
   - **Share**: confirm the native share sheet opens with the PDF attached.
9. Tap a **locked** template row → confirm it opens `My Subscription`
   instead of the review bar.

## Edge cases

- **No active subscription at all**: every expanded row previews with
  sample data and the "Subscribe to generate pedigree certificates" banner
  shows above the list; tapping any row opens `My Subscription`.
- **Unlimited pedigree entitlement**: every expanded row previews with real
  data, no locked rows, no subscription banner.
- **Selected generation deeper than one template supports**: confirm that
  template's preview still renders (clamped down to its nearest supported
  depth) instead of erroring, while other templates use the full selected
  depth.
- **Provider preview/generate failure** (simulate by toggling
  `PEDIGREE_REPORT_BASE_URL` to an unreachable host): expand the affected
  row via its chevron, confirm it shows an inline error + Retry button
  without affecting other rows; tapping Retry re-issues just that row's
  request.
- **Multiple rows expanded at once**: expand two or three different rows'
  chevrons — each independently fetches and shows its own preview;
  collapsing one does not affect the others.
- **RTL / Arabic locale**: switch the app language to Arabic and repeat the
  picker + download sheet — text alignment follows the RTL convention (the
  check/lock icon leads on the right, the chevron trails on the left), and
  the download sheet's tile icon/label order follows the same convention.
- **Back navigation**:
  - From the template picker (nothing selected yet), back returns to the
    export bottom sheet's generation chips.
  - From the tree page while reviewing (a template was just picked), back
    **reopens the template picker** instead of leaving the tree page —
    confirm the picker reappears with the catalog freshly reloaded, and
    that cancelling out of that reopened picker (its own back arrow)
    returns to the tree page still in reviewing mode with the same
    template.
  - From the full certificate preview page, back returns to the tree page
    still in reviewing mode (review bar visible) — press back again there
    to confirm it reopens the picker per the point above, or tap Cancel on
    the review bar to drop out of reviewing entirely.

## Subscription-builder template browsing (separate entry point)

`SubscriptionBuilderPage` → tapping a template while choosing a tier opens
`PedigreeTemplatePreviewPage`, which is intentionally **not** wired through
the picker's real-data logic (no bird is in context yet while building a
subscription) — it always renders the free blank/sample preview via
`POST /pedigrees/templates/preview/`. Confirm this still works standalone:
open the subscription builder, tap a template card, confirm the sample-data
preview loads with a Retry button on failure.

## API sanity check

- `GET /pedigrees/templates/` — unchanged, proxied verbatim. Called once
  when the picker opens; no other calls fire until a row is expanded.
- `POST /pedigrees/templates/preview/` — unchanged; called once per
  **locked** template, the first time its row is expanded (not upfront for
  the whole catalog).
- `POST /pedigrees/generate/` — unchanged payload shape; called once per
  **entitled** template, the first time its row is expanded, plus the
  existing call when the user finalizes on the full preview page.
