# Test Flow — Points Prizes (PP Coins catalog replacement, 2026-09-10)

Manual test steps for the new admin-configurable PP Coins prize catalog that
replaces the old (always-empty, cashback-included) "الجوائز" redeem tab.
Covers backend, dashboard, and mobile changes made in the same session.
Deliberately a fully separate system from the Lucky Wheel — no shared code
or data, by explicit request.

## Key files

- Backend: `PPW/apps/loyalty/models.py` (`PointsPrize`, `PointsPrizeGrant`),
  `PPW/apps/loyalty/services.py` (`PointsPrizeService`), `PPW/apps/loyalty/views.py`
  + `urls.py` (`/loyalty/points-prizes/...`, `/loyalty/admin/points-prizes/...`),
  `PPW/apps/promotions/models.py` (removed `point_cost` + the old redeemable/redeem
  flow entirely).
- Dashboard: `pigeon-admin/src/features/loyalty/pages/PointsPrizesPage.tsx`,
  `pigeon-admin/src/features/loyalty/services/loyalty.service.ts`, sidebar entry
  in `AdminLayout.tsx`.
- Mobile: `lib/features/home/view/widgets/points_prize_catalog_section.dart`
  (new), `lib/features/home/model/datasources/points_remote_datasource.dart`
  (`PointsPrizeModel`, `fetchRedeemablePrizes`/`redeemPrize`), wired into both
  `points_system_modal.dart` (bottom sheet) and `points_info_page.dart` (full
  page) — `redeemable_offers_section.dart` was deleted.

---

## 1. Dashboard — configure a prize (all 4 types)

**Setup:** manager account with the `loyalty.points_prizes.*` permissions
(granted by default to a full-permission manager).

**Steps:**
1. Open **Loyalty → Points Prizes** in the sidebar (new "🏅 Points Prizes"
   entry, right under Welcome Prizes).
2. **Badge type:** create a prize with type "Badge", pick an eligible badge
   for a chosen audience (customer/seller/both) — confirm picking a badge
   *not* eligible for the chosen audience is rejected with a clear error.
3. **Discount type:** create a prize referencing an existing `manager_grant`
   discount offer (create one first in **Promotions** if none exist, trigger
   type "Manager Grant" — note the old "Point Cost" field is gone from that
   form now).
4. **Free scan / Free upload types:** create one of each — confirm no reward
   picker appears (just an info note), matching the credit-prize pattern.
5. Set an inventory cap (e.g. `quantity_total = 2`) on one prize; leave
   another unlimited (blank) — confirm the table shows `0/2` and `∞`
   respectively.
6. Edit a prize's point cost and toggle it inactive — confirm the table
   updates.
7. Delete a prize — confirm it disappears from the table.

## 2. Mobile — customer/seller only see prizes targeted at them

**Setup:** at least one prize targeted `customer`, one `seller`, one `both`,
all active.

**Steps:**
1. As a **customer**, open the PP Coins bottom sheet (home screen coin icon)
   → "الجوائز" section → confirm only the `customer` and `both` prizes
   appear, each with an icon, description, and a "what you get" explainer
   line specific to its type.
2. As a **seller**, open the same bottom sheet → confirm the `seller` and
   `both` prizes appear (this is new — sellers previously never saw this
   section at all, hard-gated off).
3. With zero prizes targeted at a role, confirm the empty state reads "لا
   توجد جوائز متاحة للاستبدال بالنقاط حالياً" rather than a blank section.
4. Repeat from the full-page version: **Home → Points icon → "عرض التفاصيل"**
   (`PointsInfoPage`) — same catalog should appear there too.

## 3. Mobile — redeem flow per type

**Setup:** a customer with enough PP Coins points for at least one prize of
each type.

**Steps:**
1. Tap **Redeem** on a badge prize → confirm dialog shows the point cost →
   confirm → success dialog shows the prize name + "ستُضاف شارة جديدة..."
   hint + new balance. Confirm the badge now appears under "شاراتي" in the
   same modal.
2. Redeem a discount prize → confirm a new voucher appears under **My
   Promotions/Grants** and is usable at checkout like any other discount
   grant.
3. Redeem a free-scan prize → confirm the next OCR pedigree scan does **not**
   consume a subscription quota slot (credit is used first).
4. Redeem a free-upload prize → confirm the next manual bird-add does **not**
   consume a subscription quota slot.
5. Try to redeem a prize costing more points than the balance → confirm the
   **Redeem** button is disabled/greyed (never reaches the confirm dialog).
6. Redeem the last unit of a limited-inventory prize (`quantity_total`
   reached) → confirm it disappears from the catalog for everyone afterward.

## 4. Dashboard — instant grant to a specific user

**Steps:**
1. On the Prizes table, click **Grant** on any prize row → opens a modal with
   a live customer/seller search picker (same UX as the Lucky Wheel's grant
   picker) plus an optional internal note.
2. Search and select a user, submit → confirm success and the prize's
   inventory count decrements (if capped).
3. As that user on mobile, confirm the reward actually landed (badge
   awarded / voucher granted / credit added) **without any points being
   deducted** from their balance.
4. Check the **Grant History** table below — confirm a new row appears with
   source badge "Manager Grant" (not "Redeemed"), 0 points spent, and the
   granting manager's username.
5. Redeem the same prize normally as a different user with points → confirm
   that row shows source "Redeemed" with the real point cost.

## 5. Regression checks

- Cashback is fully gone from any points-redeem flow (old cashback-offer
  redeem endpoints removed) — confirm the standalone cashback balance/earn/
  adjustment features elsewhere in the app (checkout auto-redemption, cashback
  balance page, dashboard cashback adjustments) are all unaffected.
- Promotions dashboard: creating a `manager_grant` discount offer no longer
  shows a "Point Cost" field — confirm offer creation/activation/deactivation
  still works normally otherwise.
- Backend: `pytest tests/loyalty tests/lucky_wheel tests/promotions` — all
  green (170 passed as of this session, including 10 new
  `tests/loyalty/test_points_prizes.py` cases and the full
  `tests/users/test_manager_permissions.py` suite for the new permission
  codes).
- `flutter analyze` on `pigeon_planet/` — no new issues.
- `npx tsc --noEmit` && `npm run build` on `pigeon-admin/` — no new type
  errors, production build succeeds.
- Lucky Wheel itself untouched end-to-end (spin, admin prize CRUD, grant
  spins) — this session made zero edits to `apps/lucky_wheel/` or its mobile/
  dashboard code, by design.
