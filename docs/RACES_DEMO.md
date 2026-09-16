# Races Module — Implementation Notes

## Overview

The Races tab supports two race types (Club, OLR), each with an inline filter form (no bottom sheet) that searches the global race-results endpoint. Race details can be exported as a PNG screenshot or a proper multi-page PDF results table, both saved to device storage or shared.

---

## Race Types

| Type | Arabic | Description |
|---|---|---|
| `RaceType.club` | سباقات الأندية | Club-level races — country/club/points/distance per result, one release point, birds fly from different lofts |
| `RaceType.olr` | سباقات OLR | One-Loft Race — one loft, one fixed distance (`Race.plannedDistanceKm`); results carry point/station/season/time-difference/bird-counts instead |

The active type is stored in `RacesState.raceType`, set by `RacesTypeChanged` on tab switch (`_onTabChanged` in `races_page.dart`). Switching tabs resets all filter fields.

---

## UI Structure

```
RacesPage
└── TabBarView
    ├── _ClubFilterTab   — inline filter form + result list (no separate "browse" list)
    └── _OlrFilterTab    — inline filter form + result list
```

Both tabs share `_FilterScrollLayout`: a filter card on top, then a `CustomScrollView` of matching results below (loading/error/empty/initial states handled per `RacesState.status`).

---

## Filter Fields — both scope to `race_type` server-side

Every search from either tab always sends `race_type=CLUB` / `race_type=OLR` (derived from `RacesState.raceType` inside `RacesBloc._onFilterSearch`/`_onResultSearchLoadMore` — not something the UI has to set), so a broad/empty search on one tab can never surface the other type's results. Backend: `RaceResultFilter.race_type` (`apps/races/filters.py`), mapped to `race__race_type`.

### Club tab
| Field | Arabic | Backend param |
|---|---|---|
| Rank | المركز | `rank` |
| Country | الدولة | `country` (autocomplete) |
| Club name | اسم النادي | `club_name` (autocomplete) |
| Competitor name | اسم المتسابق | `competitor_name` |
| Season | الموسم | `season_year` (year picker) |
| Station | المحطة | `station_name` (autocomplete, race-level) |
| Bird ring number | رقم الطير | `bird_ring_number` |

### OLR tab
| Field | Arabic | Backend param |
|---|---|---|
| Rank | المركز | `rank` |
| Point name | اسم النقطة | `point_name` (autocomplete) |
| Station name (per-result) | اسم المحطة | `result_station_name` (autocomplete) |
| Competitor / hobbyist name | اسم المتسابق | `competitor_name` |
| Season (race-level) | الموسم | `season_year` (year picker) |
| Season (per-result) | السيزون | `result_season` (autocomplete) |
| Bird ring number | رقم الطير | `bird_ring_number` |

`station_name`/`participating_birds_count` on `RaceResult` are shared fields usable by both race types (a real CLUB export can bundle several stations/legs in one upload, same as OLR already could) — see `apps/races/serializers.py` `OLR_ONLY_FIELDS`.

**Filter options dropdowns** come from `GET /api/races/filter-options/`, loaded once via `RacesFilterOptionsRequested` when the page mounts.

**Dead code (not wired to any widget, left as-is):** `RacesFilterChanged`/`_onFilterChanged` (calls `getRaces()` on `/api/races/`), `RacesSearchChanged`/`RaceResultSearchChanged` (plain top-search-bar events). Only `RacesTypeChanged` and `RacesFilterSearchRequested` are ever dispatched from the UI today.

---

## Export — Image and PDF

On the Race Detail page (three FABs): **PDF** (leftmost), **share as image**, **save as image**.

### Export as Image
- The whole detail body is wrapped in a `RepaintBoundary` keyed to `_repaintKey`.
- Captured at `pixelRatio: 3.0` via `RepaintBoundaryExporter`.
- Save → `[getApplicationDocumentsDirectory()]/pigeon_races/race_{id}_{timestamp}.png`
- Share → temp dir + `share_plus`.

### Export as PDF (results table, not a screenshot)
- `RaceResultsPdfBuilder.build(race, results, generatedAt)` (`lib/features/races/model/race_results_pdf_builder.dart`) builds a landscape, paginated `pw.MultiPage` table via `package:pdf` — header block (title/station/total birds/competitors/distance/weather/notes) + a results table with CLUB or OLR columns depending on `race.raceType`.
- Uses the app's own `Mada` font (`assets/fonts/Mada-VariableFont_wght.ttf`, loaded via `rootBundle`) so Arabic text renders — the `pdf` package's built-in fonts don't cover Arabic glyphs.
- Labels/direction follow `LocaleService.isArabic` via `localizedText(ar:, en:)` — no `BuildContext` involved, safe across the async gap.
- Results shown on screen are paginated; the PDF always fetches **every** page first (`_fetchAllResults()` in `race_detail_page.dart`, loops `RacesRepository.getRaceResults` until `hasMore == false`) so the document is never partial regardless of how much the user has scrolled/loaded.
- Save/share bottom sheet reuses the new generic `FileBytesExporter` (`lib/core/utils/file_bytes_exporter.dart` — same save/share plumbing as `RepaintBoundaryExporter`, generalized to any extension/mime type).
- Save → `[getApplicationDocumentsDirectory()]/pigeon_races_pdf/race_{id}_{timestamp}.pdf`

---

## Files touched by the filter-scoping + PDF work

| File | Change |
|---|---|
| `PPW/apps/races/filters.py` | `RaceResultFilter.race_type` |
| `lib/features/races/model/datasources/races_remote_datasource.dart` / `real_races_remote_datasource.dart` | `raceType` param on `searchResults` |
| `lib/features/races/model/races_repository.dart` / `races_repository_impl.dart` | `raceType` param threaded through |
| `lib/features/races/viewmodel/races_bloc.dart` | `_onFilterSearch`/`_onResultSearchLoadMore` pass `race_type` from `state.raceType` |
| `lib/features/races/view/pages/races_page.dart` | added the missing `resultSeason` (OLR per-result season) filter control |
| `lib/features/races/model/race_results_pdf_builder.dart` | new — builds the PDF |
| `lib/core/utils/file_bytes_exporter.dart` | new — generic save/share for arbitrary bytes |
| `lib/features/races/view/pages/race_detail_page.dart` | PDF FAB + save/share bottom sheet |
| `test/race_results_pdf_builder_test.dart` | new — asserts a valid, non-empty PDF for CLUB, OLR, and zero-result races |
