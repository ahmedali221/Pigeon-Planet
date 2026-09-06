# Test Flow — Loft Module Audit Fixes (2026-09-02)

Manual test steps for the fixes made after a full mobile/backend/dashboard
audit of the "Loft" area (My Birds tab + pedigree birds/medications/
templates/subscriptions/loft-addition-requests). Covers mobile (customer &
seller), backend, and dashboard changes made in the same session.

## Key files

- Backend: `apps/insights/services.py` (loft-overview stat), `apps/pedigrees/views.py`
  (manager-mutation notifications), `apps/subscriptions/services.py`
  (`update_selected_templates` notification), `apps/notifications/models.py`
  (new `NotificationType` values).
- Mobile: `lib/features/pedigrees/` (`loft_medications_page.dart`,
  `pedigree_medications_cubit.dart`, `loft_drawer.dart`,
  `loft_overview_stats_bar.dart`, `my_birds_page.dart`,
  `pedigree_bird_form_page.dart`), `lib/features/subscriptions/services/addon_access.dart`,
  `lib/core/widgets/addon_required_dialog.dart`, `lib/features/notifications/`.
- Dashboard: `pigeon-admin/src/features/pedigrees/components/PedigreeTreeModal.tsx`.

---

## 1. Loft-overview "subscribers" stat is now usage-based

**Setup:** a customer with an active `Subscription` who has never held a
legacy `PedigreeSellerPackage` row, and has added at least one pedigree bird
or uploaded one AI-scan document.

**Steps:**
1. Open the loft tab (`My Birds`) as any customer or seller.
2. Confirm the top stats bar ("subscribers" / "total birds") now counts
   this customer (previously it would have been excluded since it read
   from the legacy package table).
3. As a different customer, hold an active subscription but never add a
   bird or scan a document — confirm they are **not** counted.

**API sanity check:** `GET /api/insights/loft/overview/` and
`GET /api/insights/seller/home/` both return the same two figures, now
computed from `PedigreeBird`/`PedigreeDocument` ownership, not
`PedigreeSellerPackage`.

## 2. Medication log no longer fails silently

**Steps:**
1. Open **Loft drawer → Medication Log**, add a medication with valid data
   → confirm the sheet closes and the new entry appears (unchanged happy
   path, now via an awaited save).
2. Force a failure (e.g. turn off network briefly, or revoke the
   `medication_log` add-on mid-session) and try to save/edit/delete an
   entry that already has data loaded in the list.
3. Confirm the sheet now shows a loading spinner on the Save button, then
   **stays open** and shows a red snackbar with the real error — it no
   longer silently closes as if it worked.
4. Repeat for **delete** (swipe/menu delete on an existing entry that then
   fails) — confirm a snackbar now appears instead of nothing.

## 3. Loft Addition Requests reachable from the Loft drawer

**Steps:**
1. Open **Loft drawer** (hamburger icon on the My Birds page).
2. Confirm a new **"طلبات إضافة طائر إلى اللوفت" / "Loft Addition
   Requests"** tile appears (between Medication Log and Profile) and opens
   `LoftAdditionRequestsPage` (Incoming/Sent tabs) directly.
3. Confirm it's still also reachable from the Home tab's drawer as before
   (unchanged, not removed).

## 4. Loft stats bar shows a real error state

**Steps:**
1. Simulate a failed `/insights/loft/overview/` call on first load (e.g. no
   network on a fresh app start).
2. Confirm the stats bar shows an error icon + "—" + a tappable "Retry"
   label instead of "0 / 0".
3. Tap it → confirms it retries the load; once it succeeds, the real
   numbers appear.
4. Confirm a normal successful load with genuinely zero data still shows
   plain "0" (not the error state) — no regression for the real-zero case.

## 5. Add/Edit Bird form validates the full ancestor + descendant chain

**Setup:** a 3+ generation pedigree (grandparent → parent → subject) all
owned by the same profile.

**Steps:**
1. Add a new bird whose birthday is *after* its direct parent but *before*
   (or same day as) a grandparent → confirm the form now blocks this
   client-side with "يجب أن يكون تاريخ الميلاد بعد تاريخ ميلاد كل الأجداد
   المسجلين" instead of only catching direct-parent conflicts.
2. Edit an existing ancestor's birthday to a date *after* an
   already-recorded child's birthday → confirm the form blocks this with
   "لا يمكن تعديل تاريخ الميلاد إلى تاريخ لاحق لتاريخ ميلاد أحد الأبناء
   المسجلين بالفعل" (this direction previously had no client-side check at
   all).
3. Confirm a normal, chronologically-valid edit still saves without any
   extra delay/spinner being surprising (the check is fast for shallow
   trees).

## 6. Proactive bird-quota upsell

**Setup:** a subscription with `remaining_bird_quota = 0` (not unlimited).

**Steps:**
1. Tap **"+ Add bird"** on the My Birds page.
2. Confirm a dialog appears *before* the form opens ("لا يوجد رصيد كافٍ
   لإضافة طائر" / "ترقية الباقة" button → `SubscriptionBuilderPage`) instead
   of letting the user fill out the whole form first.
3. With no subscription at all, confirm the dialog instead offers
   "اشترك الآن" and routes to the same builder page.
4. From the post-save "Add another bird?" sheet, exhaust the quota with the
   just-saved bird and choose "Add another bird" → confirm the same upsell
   dialog appears again instead of opening a form that will fail.
5. With quota available (or an unlimited tier), confirm the form opens
   immediately with no dialog.

## 7. Dead orphaned screens removed

No user-facing test — `customer_pedigrees_tab.dart`/`seller_pedigrees_tab.dart`
were deleted (zero references anywhere). Confirm the app still builds and
the Loft tab (`MyBirdsPage`) is unaffected for both roles.

## 8. Manager pedigree-bird mutations now notify the owner (dashboard → mobile)

**Setup:** a manager account in pigeon-admin, and a customer/seller with at
least one pedigree bird.

**Steps:**
1. In the dashboard's **Pedigrees → Birds** tab, edit a customer's bird
   (e.g. change its name) and save.
2. As that customer, confirm a new notification arrives ("عدّل أحد
   المشرفين بيانات أحد طيورك") — tapping it opens the Loft tab.
3. In the dashboard, delete one of a seller's birds.
4. As that seller, confirm a "حذف أحد المشرفين طائرًا من لوفتك" notification
   arrives.
5. Use **Bulk Import** to add several birds to one customer's profile in
   one file → confirm the customer gets **one** notification mentioning the
   count, not one per bird.
6. As a customer/seller, create/edit/delete **your own** bird from the
   mobile app → confirm **no** manager-action notification is sent (self
   actions stay silent, as before).

## 9. Template access-change notifications

**Steps:**
1. In the dashboard's **Pedigrees → Templates** tab, open a template's
   assignment editor and add a profile that didn't have access before →
   save.
2. As that profile, confirm a "أتاح لك أحد المشرفين قالب شهادة جديد"
   notification arrives, tapping it opens **My Subscription**.
3. Remove a profile that previously had access → confirm they get a
   "ألغى أحد المشرفين وصولك إلى قالب شهادة" notification.
4. Save the same assignment set unchanged → confirm **no** notification is
   sent to anyone (no-op change).
5. In **Subscriptions → Subscription Requests**, change an active
   subscription's selected templates → confirm the owner gets a
   "غيّر أحد المشرفين قوالب شهادات اشتراكك" notification (previously this
   mutation sent nothing at all).

## 10. Dashboard Pedigree tree now shows live data, not just the last certificate

**Steps:**
1. In the dashboard's **Pedigrees → Birds** tab, open the pedigree/tree
   view for a bird that has never had a certificate generated.
2. Confirm the modal opens on a **"Live Ancestor Tree"** tab by default,
   showing the subject plus any linked father/mother/grandparent rows
   (generation-labeled), instead of an immediate "no certificate" message.
3. Switch to the **"Last Generated Certificate"** tab → confirms the old
   PDF-replay behavior is still available unchanged.
4. Edit the bird's father/mother link (or a parent's own birthday/name) in
   the dashboard or mobile, reopen the modal → confirm the Live tab reflects
   the change immediately, while the Certificate tab still shows the old
   (stale) PDF until a new one is generated from the mobile app.
5. Open the tree for a bird with no father/mother set at all → confirm the
   Live tab shows a clear "no ancestors recorded" empty state rather than a
   blank area.

---

## Regression checks

- Full backend suite: `python manage.py test` / `pytest` — should match the
  pre-existing baseline (20 known-unrelated failures in
  `tests/assets/test_product_assets.py` and
  `tests/pedigrees/test_pedigree_provider_diagnostics.py`, everything else
  green including the new
  `tests/pedigrees/test_pedigree_manager_action_notifications.py`).
- `flutter analyze` on `pigeon_planet/` — no new issues.
- `npx tsc --noEmit` on `pigeon-admin/` — no new type errors.
