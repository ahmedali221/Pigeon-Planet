# Test Flow — Smart QR Loft Addition Request

Manual test steps for §2.2 "الـ QR Code الذكي" of the scope doc: scanning a
bird's existing QR → requesting to add it to your own loft → the current
owner approving/rejecting → ownership moving on approval with the previous
owner preserved.

Mobile-only — customer/seller flow (either role can be the requester or the
current owner). No dashboard/manager surface involved (mirrors
`OwnershipTransfer`, which also has no manager-facing view).

Free re-registration, not a sale: approving costs nothing and does not
touch `apps.payments`.

## Key files

- Backend: `apps/transfers/models.py` (`LoftAdditionRequest`), `services.py`
  (`LoftAdditionRequestService`), `views.py`, `urls.py`.
- Mobile: `lib/features/transfers/` (`loft_addition_request_model.dart`,
  `TransfersRepository` additions, `LoftAdditionRequestsBloc`,
  `loft_addition_requests_page.dart`).
- `lib/features/pigeon_id/view/pages/public_bird_page.dart` — the "Add to
  my loft" button shown on the scanned bird's page.
- `lib/features/home/view/widgets/home_drawer.dart` — new drawer entries:
  "Scan Bird QR" (`BirdQrScannerPage`, previously unreachable from any
  screen) and "Loft Addition Requests".

## Setup

- Two profiles: **Owner** (seller or customer) with at least one bird, and
  **Requester** (the other role or same role, different account) that does
  **not** own that bird.
- Both profiles activated/approved (pending-approval accounts are blocked
  from every business action app-wide, this flow included).

## Happy path

1. As Owner, open the bird's Digital ID card and note its QR/public link
   (or use **Scan Bird QR** from the drawer to scan the printed/displayed
   code directly).
2. As Requester, scan that QR (drawer → **Scan Bird QR**) → lands on the
   bird's public page → tap **"Add bird to my loft"**.
3. Confirm a success snackbar appears and the button changes to a disabled
   **"Request pending"** state (re-opening the same bird's page later also
   shows this pending state, not the original button).
4. As Owner, confirm a push notification arrives ("طلب إضافة طائر إلى
   اللوفت"/buyer name + bird number) — tap it → opens **Loft Addition
   Requests → Incoming** directly to the pending request.
5. Tap **Approve** → request card updates to "Approved" status in place.
6. As Requester, confirm an approval notification arrives; tapping it opens
   **Loft Addition Requests → Sent**, showing the request as "Approved".
7. Confirm the bird now appears in Requester's own bird/loft list, and no
   longer in Owner's list (ownership moved).
8. As Owner (or a manager, if inspecting directly), confirm an
   `OwnershipTransfer` record exists for this bird with
   `transfer_type = qr_claim`, `from_profile = Owner`,
   `to_profile = Requester` — this is how "previous owner kept on record"
   is satisfied.

## Reject path

1. Repeat steps 1–2 above with a fresh bird/requester pair.
2. As Owner, open the incoming request and tap **Reject** → a bottom sheet
   opens for an optional reason; submit with a reason.
3. Confirm the request shows "Rejected" with the reason visible under it.
4. As Requester, confirm a rejection notification (with the reason if
   given) and that the bird still belongs to Owner (unchanged).
5. Confirm Requester can send a **new** request for the same bird
   afterward (a rejected request doesn't permanently block re-requesting).

## Edge cases

- **Requesting your own bird**: scanning and tapping "Add to my loft" on a
  bird you already own → backend rejects with a clear message
  ("أنت مالك هذا الطائر بالفعل"), shown as a red snackbar; button stays
  enabled (no persisted pending state).
- **Duplicate pending request**: tap the button twice (or from two
  sessions) before the first is decided → second attempt is rejected with
  "يوجد بالفعل طلب معلق..."; UI should already show "Request pending" after
  the first success so this mostly guards the backend.
- **Two requesters, one bird**: have Requester A and Requester B both send
  pending requests for the same bird. Owner approves A's request → confirm
  B's request auto-flips to "Rejected" (with an system-generated note) and
  B gets a rejection notification, without Owner taking any action on B's
  request directly.
- **Pending payment request blocks a claim**: if the bird has an unrelated
  pending `PaymentRequest` (market/auction sale in progress), attempting to
  create a loft request for it should fail with a clear error.
- **Non-owner tries to approve/reject**: hitting approve/reject as neither
  the request's owner nor a matching profile → 404 ("لم يتم العثور على هذا
  الطلب"), never a silent success.
- **Inactive/deleted bird's QR**: scanning a QR for a bird that's been
  deactivated → public page itself should already fail to load (existing
  behavior); no loft-request button reachable.
- **RTL / Arabic locale**: switch language and repeat the happy path —
  button label, tab labels ("واردة"/"مرسلة"), and status badges render
  correctly in RTL.

## API sanity checks

- `POST /api/transfers/loft-requests/create/` with `{"bird_public_id": ...}`
  → `201` with the new request (`status: "pending"`).
- `GET /api/transfers/loft-requests/?role=incoming` — Owner sees requests
  where they're the current owner; `?role=sent` — Requester sees their own.
- `POST /api/transfers/loft-requests/<id>/approve/` → `200`, bird owner
  changes, a `qr_claim` `OwnershipTransfer` row is created.
- `POST /api/transfers/loft-requests/<id>/reject/` with
  `{"owner_note": "..."}` → `200`, bird owner unchanged.
- A manager account gets `403` on all of the above (no manager role in this
  flow, by design).
