# FOMP — Frontend Gap Analysis

**Date:** 2026-07-24
**Author role:** Lead Architect · Product Owner · Senior Full-Stack Engineer
**Sources of truth:** `docs/reference/CMS_Project_Reference_Graph.md`, `docs/reference/CMS_Doc06_Screen_Inventory.md` (STORE-001…018), `docs/reference/CMS_Doc04_Roles_Permissions.md`, all `docs/`
**Method:** Reference graph + Screen Inventory read in full; backend controllers enumerated (endpoint-by-endpoint); frontend routes/pages/api layer enumerated; three-way compare (Docs → Backend API → Frontend Screen). No code was modified.

---

## 1. Executive Summary

The **backend is effectively feature-complete for Milestone 1** — 8 services, ~231 business endpoints, all with `@PreAuthorize`, DTOs, pagination, and Flyway migrations. The **frontend implements only 2 of the platform's ~9 functional areas**: Authentication and the Store operations vertical (plus an Admin dashboard). Everything else documented in the reference graph's menu — Kitchen, Canteen, Accounts, and several Store + Admin + Common screens — is either a placeholder route or entirely absent.

**Headline numbers:**
- **Backend endpoints:** ~231 business endpoints across 5 domain services. **All built.**
- **Frontend endpoints consumed:** ~41 (~**18%** of backend). Auth (5), Admin (7), Health (1), Store (~28).
- **Documented screens (Screen Inventory, all modules):** ~55+. **Built: ~16.**
- **Store module (STORE-001…018):** **10 of 18 screens built (56%)** — core operations done; 4 master screens + 4 production screens missing.
- **Kitchen / Canteen / Accounts modules:** **0% frontend** despite 56 / 45 / 17 backend endpoints respectively.

**Bottom line:** The Store operational core is production-quality and complete. The product as a whole is **~30% complete on the frontend**. Four of six personas (Kitchen Manager, Canteen Manager, Account Manager, Resident/User) **cannot use the application at all**.

---

## 2. Functional Coverage % (by module)

| Module | Documented | Backend | Frontend | Coverage |
|--------|-----------|---------|----------|----------|
| Authentication | ✅ | ✅ | ✅ | **100%** |
| Admin Dashboard | ✅ | ✅ | ✅ | **90%** (health widget honest-only; login-activity mock removed) |
| User Management | ✅ | ✅ (7 eps) | ⚠ (CRUD inside dashboard table; no dedicated page, no Roles screen) | **55%** |
| Store | ✅ (18 screens) | ✅ (94 eps) | ⚠ (10/18 screens) | **60%** |
| Kitchen | ✅ | ✅ (56 eps) | ✗ | **0%** |
| Canteen | ✅ | ✅ (45 eps) | ✗ | **0%** |
| Accounts | ✅ | ✅ (17 eps) | ✗ | **0%** |
| Common Components (Profile, Notifications) | ✅ | ⚠ (profile only) | ✗ (placeholders) | **5%** |
| Reports | ✅ | ⚠ (canteen daily reports only) | ✗ | **0%** |
| Settings | ✅ | ✗ (no backend) | ✗ (placeholder) | **0%** |

**Weighted functional coverage (by endpoint count): ~30%.**

## 3. Backend Coverage %: **~100%** (Milestone 1)
All 5 domain services + gateway/discovery/config built. account-service built (Milestone 2 backend done early). Evidence: `find backend -name '*Controller.java'` → 29 controllers; endpoint census below.

## 4. Frontend Coverage % (of backend): **~18%**
41 of ~231 business endpoints have a frontend consumer. Evidence: `frontend/src/api/` contains only `auth.api.ts`, `admin.api.ts`, `health.api.ts`, `store.api.ts` — **no** kitchen/canteen/account/audit/notification/user-profile client.

---

## Backend Endpoint Census (evidence)

| Service | Controllers | Endpoints | Frontend consumers |
|---------|-------------|-----------|--------------------|
| user-service | Auth(6), Admin(7), ServiceHealth(1), User(2) | **16** | Auth 5/6, Admin 7/7, Health 1, **User profile 0/2** |
| store-service | Challan(19), Item(15), Ledger(6), PO(12), Stock(8), Dashboard(1), Location(10), Production(11), Supplier(12) | **94** | ~28 (~30%) |
| kitchen-service | Location(5), Transfer(8), Ledger(5), Production(16), Recipe(12), Stock(10) | **56** | **0** |
| canteen-service | Transfer(7), Consumption(5), Reports(9), Ledger(3), Menu(9), Preparation(8), Stock(4) | **45** | **0** |
| account-service | Bills(9), Payments(6), VendorLedger(2) | **17** | **0** |
| audit-service | (query) | **3** | **0** |
| notification-service | — (Kafka consumer only) | **0 REST** | n/a |

---

## 5. Missing Screens

### 5A. Store module (Screen Inventory STORE-002…018) — **8 numbered screens + Location Master**

| Screen | Doc ID | Backend | Frontend | Complexity |
|--------|--------|---------|----------|-----------|
| Category Master (list + create/edit/delete) | STORE-002 | ✅ ItemController `/categories` (5 eps) | ✗ | **Small** |
| Item Master (list/search + create/edit/soft-delete/reactivate) | STORE-003 | ✅ ItemController `/items` (10 eps) | ✗ (only `getItems` list consumed) | **Medium** |
| Supplier Master (list/search + create/edit/deactivate/rating) | STORE-004 | ✅ SupplierController (12 eps) | ✗ (only `getSuppliers` consumed) | **Medium** |
| Supplier Items / Pricing (link/unlink items to supplier) | STORE-005 | ✅ Supplier `/{id}/items` (3 eps) | ✗ | **Small-Medium** |
| Store Location Master (list + create/edit/deactivate) | (menu/BR) | ✅ StoreLocationController (10 eps) | ✗ (only `getLocations`/`central-store` consumed) | **Medium** |
| BOM Master (list) | STORE-015 | ✅ Production `/boms` GET | ✗ | **Medium** |
| BOM Detail / Create | STORE-016 | ✅ Production `/boms` POST/PUT/DELETE | ✗ | **Medium** |
| Production Order List | STORE-017 | ✅ Production `/orders` GET | ✗ | **Medium** |
| Create Production Order (+ complete/transfer/cancel) | STORE-018 | ✅ Production `/orders` (POST + 3 transitions) | ✗ | **Large** |

### 5B. Kitchen module (KTCHN-*) — **entire module missing**
Backend has Recipe (12), Production (16), Transfer (8), Stock (10), Ledger (5), Location (5). Frontend has **only a placeholder route** `role="Kitchen"`. Required: Kitchen Dashboard, Recipe Master, Production Orders (list/create/detail with batch workflow), Kitchen Transfers, Kitchen Stock, Kitchen Ledger. **Complexity: Large (module).**

### 5C. Canteen module — **entire module missing**
Backend has Menu (9), Preparation (8), Consumption (5), Wastage (part of consumption), DailyReport (9), Transfer (7), Stock (4), Ledger (3). Frontend has placeholders `role="Canteen"`, `role="Request Material"`, `role="Transfer Material"`, `role="Canteen Ledger"`. Required: Canteen Dashboard, Menu Items, Preparation Orders, Consumption/Wastage recording, Daily Reports (submit/approve), Challan Request/Transfer, Canteen Ledger. **Complexity: Large (module).**

### 5D. Accounts module (documented "NOT YET BUILT") — **entire module missing**
Backend built: Bills (9), Payments (6), VendorLedger (2). Frontend: none (no menu entry, no route). Required: Pending Bills, Bill Verification, Payment Approval, Payment History, Vendor Ledger. **Complexity: Medium-Large.**
⚠ **Role gap:** the docs reference `ROLE_ACCOUNT_MANAGER`, but the backend `Role` enum has only ADMIN/STORE_MANAGER/KITCHEN_MANAGER/CANTEEN_MANAGER/USER — **no account-manager role exists**. Accounts access control is undefined end-to-end.

### 5E. Admin / Common screens (placeholder routes)
| Screen | Route | Backend | Gap |
|--------|-------|---------|-----|
| User Management (dedicated) | `/admin/users` | ✅ Admin(7) | ⚠ CRUD exists **inside** the dashboard table; dedicated page is a placeholder |
| Roles & Permissions | `/admin/roles` | ⚠ role-change only (`PATCH /users/{id}/role`); no permission model | ✗ screen missing; **no backend for permission editing** |
| Audit Logs | `/audit` | ✅ audit-service (3 query eps) | ✗ screen missing; no `audit.api.ts` |
| Profile | `/profile` | ✅ `GET/PATCH /api/user/profile` | ✗ screen is placeholder; backend exists |
| Notifications | `/notifications` | ✗ notification-service is **Kafka-consumer only (0 REST)** | ✗ screen missing **and no backend REST to consume** |
| Reports | `/reports` | ⚠ only canteen daily-reports | ✗ no cross-cutting reports backend |
| Settings | `/settings` | ✗ no backend | ✗ pure-frontend, undefined scope |
| Inventory | `/inventory` | ⚠ (per-service stock only) | ✗ no unified inventory backend |

---

## 6. Missing CRUD Operations

| Entity | Create | Read/List | Update | Delete | Frontend today |
|--------|--------|-----------|--------|--------|----------------|
| Item Category | ✅ BE | ✅ BE | ✅ BE | ✅ BE | **List only** (dropdown) |
| Item | ✅ BE | ✅ BE | ✅ BE | ✅ BE (soft) | **List only** (dropdown) |
| Supplier | ✅ BE | ✅ BE | ✅ BE | ✅ BE (deactivate) | **List only** (dropdown) |
| Supplier↔Item link | ✅ BE | ✅ BE | — | ✅ BE | ✗ none |
| Store Location | ✅ BE | ✅ BE | ✅ BE | ✅ BE (deactivate) | **List only** |
| Store BOM | ✅ BE | ✅ BE | ✅ BE | ✅ BE | ✗ none |
| Store Production Order | ✅ BE | ✅ BE | ✅ (complete/transfer/cancel) | — | ✗ none |
| Kitchen Recipe / Production / Transfer | ✅ BE | ✅ BE | ✅ BE | ✅ BE | ✗ none |
| Canteen Menu / Prep / Consumption / DailyReport | ✅ BE | ✅ BE | ✅ BE | ✅ BE | ✗ none |
| Account Bill / Payment | ✅ BE | ✅ BE | ✅ BE | — | ✗ none |
| User Profile | — | ✅ BE | ✅ BE | — | ✗ none |

**Fully wired CRUD in the frontend today:** only **Admin Users** (create/list/role/status/delete) and the **PO/Challan transactional workflows**. All master-data CRUD is read-only (dropdowns).

---

## 7. Missing Navigation

- **Store submenu** lacks entries for: Store Production (BOM Master, Production Orders), Item Master, Category Master, Supplier Master, Store Location Master. `menuConfig.ts` store children currently: Dashboard, Stock View, Day Book, Ledger, Purchase Orders, Transfer Challans.
- **Kitchen** menu = single placeholder; no sub-navigation for recipes/production/transfers/stock/ledger.
- **Canteen** menu = placeholders only.
- **Accounts** section: **entirely absent** from `menuConfig.ts` (documented as a top-level section for Account Mgr).
- **Common:** Profile, Notifications, Audit, Settings, Reports render but as placeholders; no functional nav target.

---

## 8. Missing Components

Reusable components that will be needed and **do not exist yet** (patterns established in `pages/store/_shared` can be extended):
- **Generic master CRUD table** (list + create/edit drawer + delete confirm) — needed by Item/Category/Supplier/Location/Menu/Recipe masters. Currently every table is hand-built.
- **CrudDrawer / FormDrawer** wrapper (RHF + zod) — Create PO/Challan forms are bespoke; a shared form-drawer would DRY them.
- **StatusWorkflowBar** — the challan next-action pattern (`challanWorkflow.ts` + modals) would be reused by kitchen production orders and canteen preparation orders.
- **BOM ingredient editor** (nested line items with ratios) — STORE-016.
- **Report/print layout** component — Day Book/Ledger export currently CSV-only; PDF/print not built.
- **NotificationsPanel / bell dropdown** — header bell routes to a placeholder.
- **Audit log viewer** (filterable timeline table).

---

## 9. Missing API Integrations (frontend client files to create)

| Needed client | Backend base | Status |
|---------------|--------------|--------|
| `store.api.ts` — add Item/Category/Supplier/Location/Production methods | `/api/store/{items,categories,suppliers,locations,production}` | ⚠ partial (list-only today) |
| `kitchen.api.ts` | `/api/kitchen/**` (56 eps) | ✗ missing |
| `canteen.api.ts` | `/api/canteen/**` (45 eps) | ✗ missing |
| `account.api.ts` | `/api/accounts/**` (17 eps) | ✗ missing |
| `audit.api.ts` | audit-service query (3 eps) | ✗ missing |
| `user.api.ts` (profile) | `/api/user/profile` | ✗ missing |

---

## 10. Missing Validation

Frontend zod schemas exist only for: login, register, reset, create-user, create-PO, create-challan. **Missing** client schemas mirroring backend `@Valid` DTOs for:
- Item (`ItemRequest`: name, itemCode, reorderLevel, maxStockLevel, unit, category) — backend validates; no frontend form.
- Category (`ItemCategoryRequest`).
- Supplier (`SupplierRequest`: name, code, GST, contact, leadTimeDays, minimumOrderValue, rating).
- Store Location (`StoreLocationRequest`: code, type, parent rules — incl. the new **KITCHEN needs parent** rule).
- BOM (`BomRequest` + `BomIngredientRequest` ratios).
- Production Order, Kitchen Recipe/Production, Canteen Menu/Prep/DailyReport, Account Bill/Payment.

Risk: without frontend validation, these forms (once built) would surface raw backend 400s instead of inline field errors.

---

## 11. Missing UX Flows

- **Store Production**: BOM authoring → create production order → complete (consume raw, produce semi-finished) → transfer to stock. Zero UI.
- **Kitchen**: recipe → production order → batch → distribution → transfer to canteen. Zero UI.
- **Canteen**: menu → preparation order → consumption/wastage → daily report submit/approve. Zero UI.
- **Accounts**: PO received (Kafka `po-received`) → bill generated → verify → approve payment → vendor ledger. Zero UI.
- **Profile self-service**: view/edit own profile. Zero UI.
- **Notifications inbox**: no REST backend; email-only today.

---

## 12. Missing Role-Based Access (frontend)

Current `RoleRoute` guards exist for admin/store/kitchen/canteen placeholders. Gaps:
- **No `ROLE_ACCOUNT_MANAGER`** in the type union (`auth.types.ts`) or backend `Role` enum → Accounts module cannot be role-gated as documented.
- **Kitchen/Canteen managers** currently land on placeholder dashboards — no real role-specific home content.
- **Resident/`ROLE_USER`** persona (canteen food ordering per Doc01) has **no screens at all** — routes to `/profile` placeholder.
- `permissions.ts` was deleted in the audit (divergent map); a single source-of-truth permission model is still absent (role→route only).

---

## 13. Production Readiness (frontend scope)

Consistent with `docs/phase1-production-readiness-report.md`:
- Built scope (auth + admin + store) is production-quality: 40 E2E + 51 unit tests green, tokens, a11y, responsive, error/empty/loading states.
- **Not production-complete as a product**: 13 placeholder routes; 4 of 6 personas have no usable UI; no Dockerfile/CI (Milestone 3).
- Store vertical documented deltas remain (days-of-stock, Include-Work-in-Store toggle, per-GRN history, milestone-only challan timeline) — see reference graph "Known deltas".

---

## 14. Recommended Implementation Order

Priority = business value × (backend-ready) ÷ effort. All backends below already exist.

| # | Gap | Priority | Effort | Rationale |
|---|-----|----------|--------|-----------|
| 1 | **Store Masters** — Category (002), Item (003), Supplier (004/005), Location Master | **Critical** | Medium (bundle) | Store vertical is unusable for real data entry without them — POs/Challans/Stock all depend on items/suppliers/locations that currently can only be created via API/DB. Highest ratio. |
| 2 | **Store Production** — BOM Master/Detail (015/016), Production Orders (017/018) | High | Large | Completes the Store module (18/18); feeds Day Book production columns already rendered. |
| 3 | **Profile** (`/profile`) | High | Small | Backend ready; every logged-in user hits it; trivial. |
| 4 | **Admin: User Management dedicated page + Roles screen** | Medium | Small-Medium | Extract existing dashboard CRUD into `/admin/users`; Roles screen is mostly role-change (backend-limited). |
| 5 | **Accounts module** (Bills, Verification, Payments, Vendor Ledger) | High | Medium-Large | Backend fully built; unblocks Account Manager persona. **Blocker:** add `ROLE_ACCOUNT_MANAGER` first (backend enum + frontend union). |
| 6 | **Canteen module** | High | Large | 45 endpoints; unblocks Canteen Manager + resident-adjacent flows. |
| 7 | **Kitchen module** | High | Large | 56 endpoints; unblocks Kitchen Manager. |
| 8 | **Audit Logs viewer** (`/audit`) | Medium | Medium | audit-service query endpoints exist; admin oversight. |
| 9 | **Notifications** | Low | Medium | **Backend gap first** — notification-service exposes no REST; needs a read API before a UI. |
| 10 | **Settings / Reports / Inventory** | Low | Varies | Scope undefined / no dedicated backend; defer until product defines them. |

---

## Detailed File Impact — Gap #1 (Store Masters, highest priority)

*Illustrative for the top gap; the same shape repeats per master. Nothing here is built yet — this is the change set a future approved phase would create/modify.*

**Create:**
- `frontend/src/pages/store/masters/categories/{CategoryMasterPage.tsx, index.tsx, hooks/useCategories.ts, validation/category.schema.ts}`
- `frontend/src/pages/store/masters/items/{ItemMasterPage.tsx, index.tsx, components/ItemFormDrawer.tsx, hooks/useItems.ts, validation/item.schema.ts, types}`
- `frontend/src/pages/store/masters/suppliers/{SupplierMasterPage.tsx, index.tsx, components/SupplierFormDrawer.tsx, components/SupplierItemsDrawer.tsx, hooks/useSuppliers.ts, validation/supplier.schema.ts}`
- `frontend/src/pages/store/masters/locations/{StoreLocationPage.tsx, index.tsx, components/LocationFormDrawer.tsx, hooks/useStoreLocationsCrud.ts, validation/location.schema.ts}`
- (optional shared) `frontend/src/components/common/CrudTable/*`

**Modify:**
- `frontend/src/api/store.api.ts` — add `createCategory/updateCategory/deleteCategory`, `createItem/updateItem/deleteItem/reactivateItem/searchItems`, `createSupplier/updateSupplier/deactivateSupplier/updateRating/linkSupplierItems`, `createLocation/updateLocation/deactivateLocation`.
- `frontend/src/types/store.types.ts` — add `Item`, `ItemRequest`, `SupplierDetail`, `SupplierRequest`, `StoreLocationRequest`, request/response types.
- `frontend/src/router/paths.ts` — add `storeItems`, `storeCategories`, `storeSuppliers`, `storeLocations` (+ create/detail helpers).
- `frontend/src/router/lazyPages.tsx` + `router/index.tsx` — lazy imports + `RoleRoute` entries (ADMIN, STORE_MANAGER).
- `frontend/src/layouts/sidebar/menuConfig.ts` — add store submenu entries.
- `frontend/src/layouts/components/AppBreadcrumb.tsx` — label map entries.
- `frontend/e2e/store-masters.spec.ts` — new E2E coverage.

**Complexity:** Category = Small; Item/Supplier/Location = Medium each; bundle = **Medium-Large**.

---

## Final Note & Approval Gate

**Nothing was built or modified in this analysis.**

The single most valuable next step is **Gap #1 (Store Masters)** — it is fully backed by existing APIs, unblocks real data entry for the already-shipped Store vertical, and is the reason the running demo shows empty tables. Everything else is additive module work.

**Awaiting your explicit approval before implementing any screen, component, route, API client, or page.** On approval, I will implement **one module at a time, highest priority first (Gap #1 Store Masters)**, following the established S1–S4 pattern (backend gap-check → build → build/lint/test/E2E green → commit → push).
