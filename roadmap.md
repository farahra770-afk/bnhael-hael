# Project roadmap

## Done
- [x] Comprehensive audit (2026-11-13, deep scan returned 2026-11-17): 79 tests passed in 15 files; 47 authenticated screens opened on desktop without runtime/HTTP errors; all content-route metadata present. Mobile 411×601 checks found page overflow only on production board. Calculator total 1,230 and invalid discount verified; management notification feed opened without errors; business backup downloaded and parsed with 38 tables. Basic security checks passed; deep scan reported one warning: public.has_role permits checking another known user UUID's role. No corrective changes were made as part of this audit.
- [x] Clear copied Drizzle migrations and rescaffold an empty migration set for this project's database. Verified: `drizzle/migrations` holds no `.sql` files, `meta/_journal.json` has `entries: []`, `drizzle/schema.ts` is the blank placeholder, no stray SQL or other migration folders exist, the database's Drizzle journal table has 0 applied rows, and the migration-history inspection reports no findings.

## Open
- [x] Home screen redesigned to the user's navy/gold reference: navy header with gold curve, cash/suppliers/customers/stock cards, financial summary with estimated net profit, 6-month sales chart with month-over-month change, 8-section grid, alerts, today's movements, navy bottom bar with gold "+" quick-add. Verified with an admin test session at 411px and 1280px: no console errors, no horizontal overflow; 86 tests pass.
- [x] Close cross-user role disclosure, enforce authenticated module read/write checks at the database boundary, and run rollback-only authorization regression tests. Verified 2026-11-17: `public.has_role` is now `SELECT auth.uid() IS NOT NULL AND _user_id = auth.uid() AND EXISTS (...)`, so probing another user's role returns false; all 8 `save_*` functions begin with `IF NOT public.can_write(...)`; `can_read`/`can_write`/`can_delete`/`has_role` are not executable by `anon`. The 7 live authorization tests are skipped until a real account exists (0 auth users after the remix).
- [x] Add sales-scoped customer appointment/collection radar, local measurements calculator and manual WhatsApp sharing. Verified authenticated estimator calculation (1,230), draft opening, mobile layout, appointment form and loaded radar; calculation/permissions/activity tests pass. Appointments included in reset and backup.
- [ ] Save/read an appointment against a real customer — no customers exist yet; awaiting first customer entry. No test business records were added.
- [x] Manager monitoring notifications for registrations, additions, changes and deletes; role-checked activity feed and full audit link.
- [x] Restrict sensitive dashboard monetary data to admin and general manager; operational shortcuts, stock and production remain role-scoped.
- [x] Editable program name and offline-safe logo, sidebar/print branding and browser favicon.
- [x] Phone installation control added; existing manifest/icons and preview worker guards verified, offline outbox tests passed.
- [x] Downloadable admin/manager business-data backups, with explicit exclusion of passwords and item-image files.
- [x] Authenticated management notifications and backup download — verified with the requesting user's session; six auth users and one administrator exist as of the audit.
- [ ] Settings save/readback — not exercised; audit did not change the owner's settings.
- [ ] Published-app installation and offline cold-start verification — requires a published app and device installation; not verified in preview.
- [x] Separate semi-finished stock from sales and finished-goods inventory.
- [x] Add atomic assembly recipes and orders with stock safety and direct raw-material production.
- [x] Verify product-kind filters, assembly quantities, direct-production selection, and validation with automated tests; applied schema confirmed and preview builds cleanly.
- [ ] End-to-end production, assembly and stock reversal with real workshop inputs — materials, products and production orders were empty at audit; no sample business records were added.
- [ ] Remaining remix setup steps — the user's message listed action 1 and appears to have been cut off; awaiting the rest of the list.
- [x] Starter data added 2026-11-17: settings (temporary name «المحاسب الذكي», ريال يمني), branch BR-0001 «الفرع الرئيسي», cash box ACC-0001, 6 units, 3 expense types, 4 material and 3 product categories, walk-in customer + 2 example customers, 1 example supplier, 6 materials and 3 finished products with 9 recipe lines (stock and prices zero).
- [ ] Owner account — waits on the user signing up. Restored the missing sign-up trigger (on_auth_user_created → handle_new_user) so the first sign-up becomes administrator; not exercised with a test user because that user would take the admin slot.
- [x] Rename branch — verified 2026-11-17: settings.company_name is «برنامج بن هائل المحاسبي» and branch BR-0001 is «الورشة»; logo is uploaded by the owner in Settings.
- [ ] (history) Create the first owner account, one branch, program name/logo, and starter customers/materials/products. Verified 2026-11-17: the remix copied the schema but no data — 0 auth users, 0 profiles, 0 user_roles, 0 branches, 0 settings, and 0 customers/materials/products/invoices, so nobody can sign in. This blocks the live authorization tests, the appointment-vs-customer check, and the end-to-end production/stock check.

## 2026-11-18 request — products, materials, shortcuts, notifications, users
- [x] Product classification (products list filters by wood/model/shape/color; sales report best-sellers by product/type/wood/model/shape/color): type (category) → wood → model (e.g. 6 doors) → shape → color; managed option lists; create several colors at once; best-sellers by type/wood/model/shape/color
- [x] Materials packaging: purchase in carton/packet/piece with conversions, stock shown in packs; "exact" vs "bulk" (glue, nails) materials with manual store issues
- [x] Quick "+ new" buttons beside customer/supplier/material/category/unit pickers in invoices and forms
- [x] Notifications bell only for admin, general manager and accountant
- [x] Every user can change their own password (side menu button; verified dialog opens)
- [x] Admin: online now / last seen, one permissions window (roles + screens), reset a user's password, delete user (not self, not last admin). Verified 2026-11-21 with a test admin: role grant, reset and delete of a trial employee all worked

## 2026-11-23 — after the remix
- [x] Restored the missing `on_auth_user_created` trigger on `auth.users` (calls `public.handle_new_user`), so the first account to sign up becomes administrator and every account gets a profile row. Verified present and pointing at `handle_new_user`.
- [x] Starter data re-applied and saved as a re-runnable script at `supabase/seed/starter-data.sql`. Verified in the database: program «برنامج بن هائل المحاسبي» / «ريال يمني», branch «الورشة», cash box «الصندوق الرئيسي», 6 units, 3 expense types, 4 material + 3 product categories, 3 customers, 1 supplier, 6 materials, 3 finished products with 9 recipe lines, 11 option values; all quantities and prices zero.
- [ ] Owner account — waits on the user signing up at `/auth`; the first sign-up takes the administrator role. No test user was created, because that user would take the admin slot.
- [ ] Settings save/readback, appointment against a real customer, and the end-to-end production/stock run — all need the owner session first.

## 2026-11-23 — production & costing redesign (two departments)
- [ ] Simplified product card: name + model (quick add) + optional size + branch; no color/wood/shape/type; BOM limited to carpentry/assembly/sanding stages
- [ ] Two production departments: carpentry (cutting → assembly → sanding → "ready for painting") and painting (prep/sealer → painting → final finish → colored finished product «name - model - color»), partial completion
- [ ] Four tracked balances (in carpentry, ready for painting, in painting, finished by color); painting qty cannot exceed ready balance; one sanded batch can be split across colors
- [ ] Stage costing (carpentry materials/piece + painting materials/piece = finished piece cost); board, orders and reports filter by department, name search, model and color

## 2026-11-24 request — reports, showroom, Excel, duplicates/offline, furniture trade tools
- [ ] 1a Production report: stage cost split (carpentry/assembly/sanding/painting) + model and color filters
- [ ] 1b Inventory + opening balances: base/uncolored and ready-for-painting vs colored finished goods
- [ ] 1c Fix: editing a colored product keeps its notes
- [ ] 2a Showroom vs back workshop stock per finished product
- [ ] 2b One-click transfer of a quantity between showroom and workshop
- [ ] 2c Sales screen shows showroom/workshop availability and lets the user pick the source per line
- [ ] 3a Import materials and products from Excel/CSV with blank template, column/data validation, duplicate-name block
- [ ] 3b Export lists and reports to formatted Excel
- [ ] 4a Save buttons lock with a spinner while saving
- [ ] 4b Idempotency key per form: duplicates rejected with a clear warning
- [ ] 4c Offline saves appear immediately as "معلّق للمزامنة" and upload safely when back online
- [ ] 5a Trade-in on sales invoice (old item bought as offset, goes to used/refurbish store, customer pays the difference)
- [ ] 5b Sell raw materials / spare parts on sales invoices (deduct raw stock, profit)
- [ ] 5c Maintenance & renovation orders (materials + labor, service invoice, no stock ownership)
- [ ] 5d Refinish / recolor a painted product (old color out, paint materials, new color in)
- [ ] 5e Custom-made orders with deposit, measurements, delivery date, status, printable receipt (internal only)

### Progress 2026-11-24 (stopped: workspace credits ran out)
- [x] Database step 1 applied: showroom/workshop location kind, per-line sale source, trade-in columns, sold-material lines, service lines, maintenance orders + materials, used/refurbish store, custom orders + deposit link, refinish source on painting orders, duplicate-request key table (all with access rules).
- [x] Database step 2 applied: stock rules use the sold line's location, subtract refinish/sold/service materials; base opening stock counts as ready-for-painting; refinish validation; partial completion keeps refinish link.
- [ ] Database step 3 NOT applied yet — saved in .lovable/pending-sql/ (new invoice save with materials/services/trade-in/location, ledger + invoice views, maintenance/custom-order save functions, service invoice, duplicate-key guard triggers, reset + backup lists). Apply byte-for-byte next session.
- [ ] All screen work for items 1a–5e (reports, inventory, showroom transfer, sales screen, Excel import/export, save locks, pending-sync rows, trade-in/materials/services on invoices, maintenance, refinish, custom orders) — not started.

### Progress 2026-11-28
- [x] Screens added: custom orders + deposit + printable receipt (5e), maintenance/renovation orders + service invoice (5c, materials list per order still to add), used/refurbish store (5a store side). Save button locks with spinner in these forms.
- [ ] Still open: 1a production report split/filters, 1b inventory/opening split, 2a/2b showroom vs workshop view + quick transfer, 3a/3b Excel import/export, 4b/4c duplicate warning + pending-sync rows, 5d refinish screen, materials on maintenance orders.

### Progress 2026-12-04 — quick cart and remaining furniture tools
- [x] Quick-sale mobile cart: bottom navigation no longer blocks its button; adding a product opens the cart immediately. Verified before the fix that the navigation intercepted the button click.
- [x] Inventory distinguishes colored finished stock, ready-to-paint stock and semi-finished parts; branches show showroom/workshop type.
- [x] One-step transfer dialog from finished-stock rows, with quantity/destination validation and offline-aware save.
- [x] Opening balances label base/ready-to-paint, colored finished and semi-finished products.
- [x] Maintenance orders have atomic material lines through `save_service_order` and show service/material cost.
- [x] Refinish/recolor dialog for colored finished stock through the existing production-order save/complete path, with paint materials.
- [x] Browser verification passed: mobile cart opens with the selected item; quick transfer, maintenance materials and refinish all saved successfully. No browser errors or duplicate-key warnings; temporary documents and stock were removed after verification.

### 2026-12-06 — backup security hardening
- [x] Replace dynamic backup queries with a fixed table allowlist; require signed-in admin/manager and deny anonymous execution without changing the download UI or backup format.
- [x] Live authorization tests passed for anonymous rejection, unauthorized-user rejection and successful admin/manager exports (50 tables); actual Settings download verified with a temporary manager account, no browser errors. Basic security rescan returned no findings; temporary privileges removed.
