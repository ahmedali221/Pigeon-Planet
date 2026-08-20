# Pedigree OCR/Box-Detection — Known Issues (2026-08-11 investigation)

## Colored-cell fix + non-determinism finding (2026-08-12)

**Fixed:** added `_detect_boxes_from_colored_regions` as a 4th candidate source in
`PedigreeImageBoxDetectionService.detect_boxes` (same fallback gating as the
existing kernel/border-line candidates). Ink-density and border-line detection
both miss colored-fill cells — measured directly: a pastel fill sits at
similar brightness to the white page (defeats ink-density thresholding) and
its edge against the page is too soft for Canny (defeats border-line
detection). The fix detects the fill itself via HSV saturation+value
(`S > 12 and V > 150`), filtered by **rectangularity**
(`contourArea / boundingBoxArea >= 0.92`) to reject decorative color sources
(icons, photos, colored text) that aren't a solid filled rectangle — measured
on real samples: genuine cell fills score 0.97-0.99, every false positive
found (a flag icon, colored byline text) topped out at 0.86. A saturation
cutoff alone could not separate real fills from decorative color (both range
S≈12-130); rectangularity does.

**Validated:** image #1 now consistently detects all 15 real cells (all 3
previously-invisible colored cells included), confirmed stable across
repeated runs. Backup before this change: `_backups/services.py.pre_color_detect_20260812_002459`
(local and remote).

**New finding — pipeline non-determinism, not caused by this fix:** image #3
(previously the one "verified gold-standard exact match," 15/15 boxes) showed
16 boxes/4 generations after this deploy. Isolated by testing with the
color-detection code fully reverted — it **still** gave 16, proving the
change above is not the cause. The original "15/correct" reading for #3
(right after Codex's rewrite) was apparently a one-off; 16/4gens is the
stable result across 5 repeated test runs since. Suspected cause (not yet
confirmed): the CLAHE-retry-on-low-confidence-cell logic mentioned in the
"Full-cycle improvement" section below — worth checking whether that retry
path has any non-deterministic element (timing-dependent confidence
threshold, thread-related floating-point variance). **Practical implication:
any future "test all 20" validation pass should re-run each image at least
2-3 times before trusting a single result**, since at least one image has
demonstrated this instability.

## Deployment (2026-08-12)

The OCR improvements were deployed to `72.61.110.101:8010` and the
`ppw2-gunicorn` service was restarted successfully. The server-side rollback
snapshot is:

- `/opt/ppw_api/apps/pedigrees/_backups/deploy_20260812_000751`

Remote validation passed: Django system check, Python compilation, systemd
unit verification, active Gunicorn workers, authenticated API reachability,
and a real OCR smoke test using fixture #3 (19 raw boxes, 16 kept boxes, all
16 digit-bearing). Tesseract now exposes `eng`, `ara`, `deu`, and `nld`.

## Printed-text OCR follow-up (2026-08-11)

The production image now includes Tesseract's German (`deu`) and Dutch (`nld`)
trained-data in addition to English and Arabic. They can be selected through
the existing `PEDIGREE_OCR_LANGUAGES` environment variable for a
language-specific import. Real-cell comparisons corrected printed words such
as `Bulck`, `Vollschwester`, and `Röper` on fixture #17.

Loading `eng+ara+deu+nld` for every scan was tested and deliberately rejected
as the default: the first 10-fixture regression batch exceeded 120 seconds,
more than twice the safe baseline. The default therefore remains `eng+ara`.
This addition improves targeted printed German/Dutch OCR without increasing
normal request time. It does not make Tesseract a dependable freehand Arabic
reader; fixtures #14 and #19 still require manual transcription or a future
resource-bounded asynchronous handwriting/vision OCR service.

The final safe configuration was rebuilt and rerun against all 20 fixtures:
all 20 retained the expected generation depth and the same kept-box counts.
The regression was intentionally run under four-way concurrency; #9 and #13
each produced one fewer digit-bearing OCR box under that artificial CPU
contention, so production OCR concurrency should remain bounded. Backend tests
passed (17/17), Django's system check passed, and the production entrypoint
passed shell syntax validation.

Text-OCR backups:

- `PPW/apps/pedigrees/_backups/services.py.pre_text_ocr_20260811_233701`
- `PPW/apps/pedigrees/_backups/Dockerfile.pre_text_ocr_20260811_234639`
- `PPW/apps/pedigrees/_backups/settings_base.py.pre_text_ocr_20260811_234639`

## Full-cycle improvement update (2026-08-11)

The local production-equivalent Docker run now matches the expected generation
depth on all 20 fixtures (20/20, previously 13/20). This is generation-layout
accuracy, not a claim of perfect character transcription: the fixture set has
no line-by-line OCR ground-truth file, and handwritten Arabic remains outside
Tesseract's reliable recognition range.

Implemented changes:

- every Tesseract call has a configurable hard timeout
  (`PEDIGREE_OCR_TIMEOUT_SECONDS`, default 10 seconds)
- substantial low-confidence cells receive one bounded CLAHE + adaptive
  threshold retry; page fragments do not
- sparse/fused detection fallback is selected by structural quality as well as
  raw count
- OCR anchors require at least three digits and implausibly thin fragments are
  rejected
- anchors are deduplicated before column rescue, with conservative rescue of a
  complete column between sparse anchors
- mobile subject selection ignores small logo/text fragments left of the real
  subject
- a narrow rounded-grid fallback returns the actual subject + two parent
  regions for sparse handwritten scan #14, leaving their text for manual review
- Django pedigree logs and Gunicorn access/error logs now reach the console

Reproducible evaluator: `PPW/scripts/evaluate_pedigree_ocr.py`.

Exact pre-change backups:

- `PPW/apps/pedigrees/_backups/services.py.pre_full_cycle_20260811_220710`
- `PPW/apps/pedigrees/_backups/pedigree_box_mapper.dart.pre_full_cycle_20260811_220710`
- `PPW/apps/pedigrees/_backups/settings_base.py.pre_full_cycle_20260811_221825`
- `PPW/apps/pedigrees/_backups/entrypoint.sh.pre_full_cycle_20260811_221825`

Final local results:

| # | Expected ancestor gens | Final gens | Kept boxes | Time (s) |
|---|---:|---:|---:|---:|
| 1 | 3 | 3 | 11 | 4.528 |
| 2 | 4 | 4 | 32 | 7.448 |
| 3 | 3 | 3 | 15 | 5.134 |
| 4 | 3–4 | 4 | 26 | 8.990 |
| 5 | 3–4 | 3 | 5 | 3.517 |
| 6 | 3 | 3 | 17 | 5.883 |
| 7 | 4 | 4 | 20 | 7.655 |
| 8 | 3 | 3 | 15 | 5.129 |
| 9 | 3 | 3 | 15 | 5.613 |
| 10 | 2 | 2 | 7 | 4.820 |
| 11 | 3 | 3 | 8 | 5.919 |
| 12 | 3 | 3 | 12 | 16.039 |
| 13 | 3 | 3 | 12 | 5.077 |
| 14 | 1 | 1 | 3 structural cells | 4.989 |
| 15 | 4 | 4 | 19 | 8.343 |
| 16 | 3 | 3 | 20 | 5.386 |
| 17 | 4 | 4 | 7 | 3.865 |
| 18 | 3 | 3 | 15 | 3.768 |
| 19 | ~3 | 3 | 17 | 8.832 |
| 20 | 4 | 4 | 23 | 6.913 |

Aggregate fixture runtime rose from 96.697s to 127.848s because more weak cells
are recovered. The slowest individual scan was 16.039s, below Gunicorn's 120s
request timeout. Remaining content-recall risks are most visible on #5, #11,
#14, and #17; the existing review editor can add generations and manually fill
empty cells, so these cases no longer have to fail the workflow completely.

This update was deployed to the VPS on 2026-08-12; see the deployment record
above.

Test images: `docs/testing/pedigrees/1.jpeg` .. `20.jpeg` (20 real scanned pedigree certificates, varied breeders/templates/languages).
Backend: `PPW/apps/pedigrees/services.py` — `PedigreeImageBoxDetectionService` (box detection), `PedigreeBoxOCRService` (per-box OCR), `PedigreeBoxRelevanceFilter` (junk filtering).
Mobile: `pigeon_planet/lib/features/pedigrees/viewmodel/pedigree_box_mapper.dart` — client-side column clustering into generations (`maxGeneration = 5`).
Deployed to: `72.61.110.101:8010` (shared multi-tenant VPS, `ppw2-gunicorn` service). Backups of the pre-session stable file live in `PPW/apps/pedigrees/_backups/` (local) and `/opt/ppw_api/apps/pedigrees/_backups/` (remote).

## Current state (end of session)
13/20 images produce the correct generation count. Full per-image breakdown below. Generation depth is computed **entirely client-side** on mobile (`PedigreeBoxMapper.mapToPositions`/`_clusterColumns`/`_capColumnCount`) by clustering detected box x-positions — the backend never computes or stores a generation-count field itself, it only returns a flat `extracted_boxes` list.

---

## 1. Architecture gaps (fix regardless of detection work)

- **No `LOGGING` config anywhere in Django settings** (`PPW/ppw/settings/*.py`) — every `logger.info(...)` call in the pedigree pipeline is silently dropped; only `logger.warning`/`logger.error` reach the console. There is no log file at all — everything lands on whatever terminal runs `ppw2-gunicorn`/`manage.py runserver`.
- **Gunicorn has no access log configured** — a normal successful request produces zero output. Verified via `journalctl -u ppw2-gunicorn` showing nothing during real upload activity.
- **No timeout on any `pytesseract` call** anywhere in the codebase. This is what turned one slow image into a real incident (see §4) — a pathological image can hang a worker indefinitely instead of failing fast. **Should be fixed unconditionally**, independent of any detection-algorithm decision.

## 2. Box-detection failure categories (cross-cutting, affects multiple images)

Each of these is a distinct mechanism, confirmed with real evidence (not guessed):

1. **Page title/header text detected as its own spurious box** (e.g. "Pedigree", "Stamkaart", "Pigeon:") — lands at some x-position and creates a fake extra generation column. **Fixed** via `PedigreeBoxRelevanceFilter` (digit-content requirement).
2. **Loft logo/branding fragments near the top-left steal the "subject" slot** — mobile's `mapToPositions` always treats the single leftmost box as the subject; if a logo fragment (e.g. OCR'd as `"WA"`) sits further left than the real subject, the real subject gets misclassified as an ancestor, shifting every generation down by one. **Confirmed root cause of image #10's persistent mismatch.** Not fixed — would need either backend filtering of logo-shaped regions or a mobile-side change to how "subject" is chosen (not a pure leftmost-box rule).
3. **Pure ink-noise/connector-line remnants** (empty OCR text, small area) passing the size filter. **Fixed** via the relevance filter.
4. **OCR genuinely returns empty text for some real cells** (low contrast, thin font) — not decorative, just failed recognition. **Partially fixed** via anchor+column-rescue (a digit-less box is kept if it shares a column with a digit-bearing sibling). **Still fails when an entire generation column has zero digit-bearing anchors** — nothing to rescue against.
5. **Subject/cell fragmentation** — a single physical cell (usually the subject, sometimes an ancestor) splits into 2+ separately-detected pieces. Confirmed in images #1, #10, #11. Not fixed. This is the *other* half of issue #2 above (the fragment, not the logo, is what steals the subject slot in some cases).
6. **Box fusion** — adjacent real cells merge into one blob that then exceeds `max_width`/`max_height` in `_is_valid_box` and gets rejected outright, so real cells simply vanish. Confirmed in images #1 and #16. #16 improved via the border-line detection merge (§3); #1 only partially improved.
7. **Dense text with zero pixel gap between lines defeats all ink-density techniques.** Measured directly on image #1: 500+ consecutive ink rows with not a single blank row anywhere in the subject cell. This is a property of *that specific photo* (compression/focus/DPI), not the template — image #3 has *more* text per cell (34 OCR lines vs #1's ~10-15) and works fine. No amount of kernel tuning fixes this without risking over-merging cells on other images (proven — see §4).
8. **Colored-fill cells are invisible to border-line/Hough-line detection.** Confirmed on image #1: all 3 colored cells (blue "BELG-20-6140804", yellow "BELG-08-6031121", pink "BELG-13-6164006") get zero detection from the border-line technique, presumably because a colored fill against the white page doesn't produce as sharp an edge as a black outline does. Ink-density detection handles colored cells fine elsewhere, but for image #1 specifically even ink-density can't get them either (unclear why — not fully root-caused). **Open problem, not fixed.**
9. **Near-duplicate boxes not fully deduplicated** when two detection techniques (ink-density + border-line) find overlapping-but-not-quite-identical regions for the same cell. Confirmed in image #16: multiple near-identical `"M: 6095700/2014"` boxes at slightly different x. Current dedup (`_merge_box_candidates`, 50%-of-smaller-area overlap threshold) doesn't always catch these. Not fixed.
10. **Small empty noise boxes from the border-line technique** — 3 tiny boxes with zero OCR lines clustered together in image #16's output. Unclear if these are genuine blank template cells (real gaps in that certificate) or algorithm artifacts from imperfect wall-line closure. Not investigated further.
11. **Total OCR failure on some images regardless of detection quality** — image #5: every single detected box (any technique) comes back with completely empty OCR text. Likely a contrast/color issue (tan/yellow background) that defeats Tesseract's binarization assumptions, independent of box detection. Not fixed — needs image preprocessing (CLAHE/contrast stretch) tried and never tested this session.
12. **Handwritten/informal templates never detect real content at all** — image #14: only 2 real ancestor boxes exist (`D.V-012`, `D.V-014`, handwritten Arabic) and neither was ever found by any detection pass; only unrelated decorative bio-cards (Reneris/Miss Boucre/Son Walter) got detected, and those are correctly rejected by the relevance filter (no digits). Result: correctly fails rather than reporting wrong data, but the underlying detection gap for handwritten/low-structure certificates is unsolved.

## 3. What's currently deployed (in order, see `PedigreeImageBoxDetectionService.detect_boxes`)

1. Tight ink-density kernel `(3,3)` close — the default path, used for ~18/20 images with zero issues.
2. **Only if that finds <6 boxes** (`MIN_BOXES_BEFORE_FALLBACK`): try a wider ink-density kernel `(9,5)`, try border-line/Hough detection (`_detect_boxes_from_border_lines`), merge all candidates via `_merge_box_candidates` (overlap-based dedup, prefers larger box), keep whichever combination has the most boxes.
3. `PedigreeBoxRelevanceFilter.filter_boxes` — post-OCR, drops any box with no digit anywhere in its OCR lines, unless it shares a column (x-position + similar height) with a digit-bearing "anchor" box.

This fallback tier **only ever executes for images #1 and #16** (the only two whose primary pass found <6 boxes) — every other image's code path and behavior is byte-for-byte unchanged from the original implementation, confirmed empirically (identical box counts across every retest).

## 4. Techniques tried and definitively ruled out — don't retry these without a new angle

1. **Stripping long thin connector lines** via directional morphological opening (subtract long horizontal/vertical strokes from the mask before contour detection). Catastrophically destroyed real content — a real box's own border is just as "long and straight" as a connector line, so this erased box borders wholesale (image #20 went from 23 valid boxes to **0**). Tested locally only, never deployed.
2. **`RETR_TREE` instead of `RETR_EXTERNAL`** (to see contours nested inside an enclosing shape). Did not fix image #1 at all (stayed at 3 boxes) — proved the "giant contour" theory wrong (see below). Mostly just returned duplicate nested contours (a cell's outer border + its inner text as two separate shapes) for other images, requiring a dedup pass that, once added, erased most of the apparent gains anyway. Tested locally only, never deployed.
3. **Grid-wall reconstruction** (extract long lines as "walls", find enclosed regions via `connectedComponents` on the complement). Returned **0 cells** for image #1 — this template's dividing lines are incomplete (some boundaries are drawn as explicit lines, others only implied by whitespace/connector brackets), so the wall mask isn't topologically closed and the interior stays one big connected blob that fails the size filter. Tested locally only, never deployed.
4. **Full-page Tesseract layout analysis** (`pytesseract.image_to_data` with `block_num` grouping). This is the one real production incident of the session: caused a backlog of concurrent `tesseract` subprocesses, a gunicorn worker got **SIGKILL'd for OOM**, and 4 other images' requests timed out with 504s mid-test on the live shared server. **Reverted immediately**; server confirmed healthy afterward (memory, all other tenants' containers unaffected). The technique itself did find real content for image #1 (31 boxes, better structure) — the problem was resource cost on a synchronous request path, not the concept. Revisit only as an async/Celery background job with an explicit image-downscale + timeout, never inline.

### Red herring, worth remembering
Early in the investigation, image #1's raw `cv2.findContours` output included one contour with `boundingRect` = the *entire image* (992×1280, 100%). This looked like a solid border frame swallowing all content. **Disproven**: `cv2.contourArea` of that same contour was only 2.1% of the image — it was a thin (1-3px) shadow/vignette line hugging all four photo edges, with a bounding box inflated by touching all 4 corners, not real content. Confirmed via `connectedComponentsWithStats`, which showed no component anywhere near that size. Don't re-chase the "border frame" theory.

## 5. Bugs fixed during implementation (not CV limitations, just mistakes — for reference)

1. First relevance-filter version required **every** kept box to contain a digit, no exceptions — wrongly rejected real cells whose OCR failed for unrelated reasons (contrast/font), causing real regressions on images #12, #13, #15, #19. Fixed by adding the anchor+rescue mechanism (§2.4).
2. Fallback-tier gating checked the **already-updated** box count (after tier 2 ran) instead of the original tier-1 count, so tier 3 silently never triggered for image #1 on the first deploy despite being built for exactly that case. Fixed by restructuring to always attempt every fallback tier once the *original* tight-kernel pass was insufficient, then pick the best result.
3. `cv2.HoughLinesP` output shape differs between the local Windows OpenCV build (4.13) and the remote Linux server's build — `lines[:, 0]` iteration worked locally but crashed on the server with `cannot unpack non-iterable numpy.int32 object`. Fixed with `lines.reshape(-1, 4)`, which is shape-agnostic.

## 6. Per-image final status

| # | Real ancestor gens | Real total cells | Detected gens | Detected boxes | Status |
|---|---|---|---|---|---|
| 1 | 3 | 15 | 4 | 16 | Wrong count, but improved content (2 whole multi-line cells recovered); 3 colored cells + some fragments still missing (§2.7, §2.8) |
| 2 | 4 | ~31 | 4 | 31 | Match, solid |
| 3 | 3 | 15 | 3 | 15 | Match, verified exact/solid |
| 4 | 3–4 (ambiguous, multi-page sheet) | ~15-31 | 4 | 28 | Acceptable |
| 5 | ~3-4 | ~10-12 | FAILED | 0 | OCR total contrast failure (§2.11) |
| 6 | 3 | 15 | 3 | 17 | Match, close |
| 7 | 4 | ~31 | 4 | 21 | Match but only ~68% of real cells captured |
| 8 | 3 | 15 | 3 | 14 | Match, close |
| 9 | 3 | 15 | 3 | 15 | Match, verified exact/solid |
| 10 | 2 | 7 | 4 | 9 | Wrong — subject-fragmentation bug (§2.2/§2.5) |
| 11 | 3 | 15 | 3 | 9 | Match but only ~60% of real cells captured |
| 12 | 3 | 15 | 3 | 29 | Match but over-counted (possible duplicates, §2.9-style issue) |
| 13 | 3 | 15 | 2 | 6 | Wrong — incomplete rescue |
| 14 | 1 (sparse handwritten) | 3 | FAILED | 0 | Real cells never detected at all (§2.12) |
| 15 | 4 | ~31 | 3 | 12 | Wrong — detection ceiling, same family as #1 |
| 16 | 3 | 15 | 3 | 23 | Match, improved this session; some near-dupes/noise remain (§2.9, §2.10) |
| 17 | 4 | ~31 | 4 | 9 | Match but only ~29% of real cells captured |
| 18 | 3 | 15 | 3 | 15 | Match, verified exact/solid |
| 19 | ~3 (messy handwritten) | ~15 | 2 | 14 | Wrong — incomplete OCR/rescue |
| 20 | 4 | ~31 | 4 | 23 | Match but only ~74% of real cells captured |

## 7. Open items / not yet investigated

- **Mobile: manual "add a missing card" capability.** Investigated whether the review editor (`lib/features/pedigrees/`) already lets a user manually add a brand-new box/cell (not just reposition an existing detected one) when the backend misses real content — this would be a robust, backend-independent safety net for every issue in §2. A background research agent was launched for this but its findings were never retrieved/reported before the session moved on — **follow up on this first**, it may be the highest-value remaining item since it's orthogonal to all the CV work above and can't be broken by future backend changes.
- **CLAHE/contrast enhancement preprocessing** before adaptive thresholding — proposed as a fix for image #5's total OCR failure, never implemented or tested.
- **Downscaling the image before ink-density detection** — proposed as a cheap, fast-to-test idea (counter-intuitively, blur from downscaling can merge sparse text lines while still preserving bigger inter-cell gaps). Never tested — went straight to border-line detection instead per direct request.
- **Color-aware fill-region detection** for image #1's 3 undetected colored cells — the concrete next step identified for §2.8, never built.
- **Async/Celery-safe version of Tesseract layout analysis** — the "do it properly" version of the approach that caused the OOM incident (§4.4): downscale + explicit timeout + background job instead of inline. Not attempted.
- **Mobile-side subject-detection logic** (`mapToPositions` always taking the single leftmost box as subject) — root cause of #2/#5/#10's shifted-generation bug. A more robust rule (e.g., detect if the two leftmost boxes are suspiciously close together and likely the same fragmented cell) could fix multiple images at once but wasn't attempted since it's mobile-side, not backend.
- **Image #12's over-count (29 boxes vs 15 real)** and **#16's near-duplicates** were noticed but not root-caused in detail — worth a dedicated box-dump inspection like the ones done for #1/#3/#5/#15/#19.
