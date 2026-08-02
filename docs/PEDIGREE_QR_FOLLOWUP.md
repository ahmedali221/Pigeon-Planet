# Pedigree Certificate QR — Deferred Follow-up

## Status

The pedigree certificate's QR code (shown in the `Detailed` and `Modern Badge`
templates' footers) is still a hardcoded placeholder string
(`'PIGEON_PLANET_PEDIGREE_PLACEHOLDER'`), unchanged from before the
multi-template feature. Wiring it to a real, scannable payload was
deliberately scoped out of that work because it requires new backend
infrastructure, not just a frontend change.

## Why it's non-trivial

The Digital ID card feature (`lib/features/pigeon_id/`) already has a working
real QR payload via `PigeonModel.qrPayloadUrl`, backed by:
- `apps/assets/serializer.py` → `BirdSerializer.qr_payload_url`
  (`SerializerMethodField` returning `{PUBLIC_FRONTEND_BASE_URL}/birds/{public_id}`)
- `apps/assets/urls.py` → `birds/public/<uuid:public_id>/` (unauthenticated retrieve)
- `lib/features/pigeon_id/view/pages/public_bird_page.dart` (public landing page)

None of this exists for `PedigreeBird` (`apps/pedigrees/models.py`). It is a
separate, private, profile-owned model from `assets.Bird` — the only
cross-link between the two apps today is `PedigreeDocument.bird` (a FK used
for "attached pedigree documents" on the Digital ID card), not `PedigreeBird`
itself. `PedigreeBird.public_id` already exists and is already serialized by
`PedigreeBirdSerializer`, but there is no `qr_payload_url` field, no
unauthenticated retrieve route, and no public landing page for it.

## What's needed to finish this

1. **Backend** — add a `qr_payload_url` `SerializerMethodField` to
   `PedigreeBirdSerializer` (`PPW/apps/pedigrees/serializers.py`), mirroring
   `BirdSerializer.get_qr_payload_url` (e.g.
   `{PUBLIC_FRONTEND_BASE_URL}/pedigrees/{public_id}`), plus a new
   unauthenticated retrieve route/view for `PedigreeBird` by `public_id`
   (`PPW/apps/pedigrees/urls.py`/`views.py`).
2. **Flutter — public page** — a new public pedigree landing page, mirroring
   `lib/features/pigeon_id/view/pages/public_bird_page.dart`, that resolves
   the scanned URL to a read-only bird view.
3. **Flutter — thread the field through** — `PedigreeBirdModel` already
   parses `public_id` (`lib/features/pedigrees/model/pedigree_bird_model.dart`)
   but it's dropped in `PedigreeTreeCubit._birdToNode`
   (`lib/features/pedigrees/viewmodel/pedigree_tree_cubit.dart`). Add a
   `publicId`/`qrPayloadUrl` field to `PedigreeNode`
   (`lib/features/pedigrees/model/pedigree_tree_model.dart`) and pass it
   through `_birdToNode`.
4. **Certificate footer** — in
   `lib/features/pedigrees/view/widgets/templates/pedigree_certificate_detailed.dart`
   and `pedigree_certificate_modern_badge.dart`, replace the hardcoded
   `QrImageView(data: 'PIGEON_PLANET_PEDIGREE_PLACEHOLDER', ...)` with
   `node.qrPayloadUrl ?? node.ringNumber` (same fallback chain the Digital ID
   card already uses: `qrPayloadUrl ?? ringNumber`).

No extra network round trip is needed once the backend field exists — the
tree's existing `GET /pedigrees/birds/` call already returns `public_id`, the
gap is purely that it isn't surfaced end-to-end yet.
