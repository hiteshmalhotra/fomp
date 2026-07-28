# FOMP / FOMP — Functional Gap Analysis

**Scope:** Business functionality only. Service layer + Controller layer.
**Baseline:** `fomp-prototype` (Thymeleaf clickable prototype) + FOMP_Doc01–Doc16 (SRS FR-001…FR-069, Vision Document business journeys).
**Target:** `fomp/backend` — user, store, kitchen, canteen, notification, audit, account services.
**Excluded by instruction:** React code, HTML/CSS, UI quality, code quality, naming, performance, architecture.

**Date:** 26 July 2026

---

# 1. CANTEEN MODULE

Sources: prototype `CanteenController.java`, SRS §3.6 (FR-041…FR-049), Vision Document "Daily Canteen Operations" and "Material Request → Challan" journeys, Screen Inventory CNTN-001…CNTN-012.

## Planned Features

- Canteen dashboard
- Menu item management (create / view / edit / ingredients)
- Preparation orders (create / start / complete / cancel)
- Canteen stock view (raw, semi-finished, finished goods)
- Consumption recording (counter-wise / meal-type)
- Wastage recording **and wastage register (list/query)**
- Expired finished-goods detection and alerting
- Daily reports (generate / submit / approve / reject)
- **Material Request to Central Store (create / submit / cancel / verify on receipt)**
- Canteen ledger
- Canteen transfers

## Implemented Features

- Menu item management — `MenuController`, `MenuService`
- Preparation orders — `PreparationController`, `PreparationService`
- Canteen stock view — `StockController`, `CanteenStockCacheService`
- Consumption recording — `ConsumptionController`, `ConsumptionService`
- Wastage recording (write path only) — `POST /api/canteen/consumption/wastage`
- Daily reports — `DailyReportController`, `DailyReportService`
- Canteen ledger — `LedgerController`, `CanteenLedgerService`
- Canteen transfers — `CanteenTransferController`, `CanteenTransferService`

## Functional Gaps

### Gap 1
**Feature:** Material Request (Canteen → Central Store)

**Status:** Missing

**Evidence:**
Prototype `CanteenController.java` lines 47–53 expose the full flow:
`GET /canteen/material-requests`, `GET|POST /canteen/material-requests/create`, `GET /canteen/material-requests/{id}`, `POST /{id}/submit`, `POST /{id}/cancel`, `POST /{id}/verify`.
Prototype templates: `canteen/material-requests/list.html`, `create.html`, `view.html`.
FOMP_Doc01 Vision Document, "Material Request → Challan" journey, Step 1: *"Canteen Manager raises material request specifying items and quantities needed — status DRAFT — canteen-service"*.
FOMP_Doc16 §Elderly UX: *"Material Request to Kitchen: reduce to 3 fields max (Item, Quantity, Urgency)"*.

**Implementation:**
No Controller. No Service. No Entity. No Repository. No Flyway table. No API.
Repo-wide search for `materialrequest` / `material_request` across all `.java`, `.sql`, `.yml` in `backend/` returns **zero** files.
`canteen-service` controller package contains only: CanteenLocation, CanteenTransfer, Consumption, DailyReport, Ledger, Menu, Preparation, Stock.

**Impact:**
Canteen Managers cannot raise a demand for stock. The documented DRAFT → SUBMITTED → APPROVED → PACKING → DISPATCHED → RECEIVED → VERIFIED business cycle has no origination point. The replenishment cycle can only be started by the Store Manager creating a Transfer Challan unilaterally, which inverts the intended business control.

**Priority:** High

--------------------------------

### Gap 2
**Feature:** Wastage Register / wastage query

**Status:** Partial

**Evidence:**
Prototype `CanteenController.java` line 33: `GET /canteen/wastage` → `canteen/wastage/list.html` (a listing screen).
Screen Inventory: **CNTN-008 — Wastage Records**.
SRS FR-046: *"The system shall allow recording of food wastage with reason codes, contributing to wastage analysis in daily reports."*

**Implementation:**
Write path exists: `ConsumptionController.recordWastage()` → `ConsumptionService.recordWastage()` (line 86), persisting `WastageRecord`.
Read path absent. `ConsumptionController` exposes GETs only for consumption (`/location/{id}`, `/location/{id}/date/{date}`, `/location/{id}/date-range`). There is no `GET .../wastage` endpoint.
`WastageRecordRepository` declares `findByCanteenLocationId(...)` and a date-range aggregate query — **neither is called by any service method**.

**Impact:**
Wastage can be recorded but never retrieved or reviewed. Wastage analysis and trend reporting are not possible outside the aggregated daily report.

**Priority:** Medium

--------------------------------

### Gap 3
**Feature:** Expired finished-goods detection and alert

**Status:** Partial

**Evidence:**
Vision Document, Daily Canteen Operations, Step 6: *"System detects expired finished goods (shelf life exceeded) → canteen-service → Alert: expired items flagged"*.
SRS FR-044: *"The system shall track finished goods stock with daily counter reset and shelf life management. **Expired items are flagged automatically.**"*

**Implementation:**
Data model supports it: `MenuItem.shelfLifeHours`, `FinishedGoodsStock.expiresAt`, `FinishedGoodsStockResponse.expired`.
`FinishedGoodsStockRepository.findExpiredStock()` and `SemiFinishedStockRepository.findExpiredStock(...)` exist but are **never invoked** — no service or controller references them.
`canteen-service` `StockController` exposes `/finished/location/{id}` and `/finished/available/{id}` — no `/finished/expired`.
By contrast `kitchen-service` `StockController` **does** expose `/semi/expired` and `/semi/expiring-soon`. The capability was built for kitchen and omitted for canteen.

**Impact:**
Expired food is not surfaced to the Canteen Manager. No alert is raised. Expired stock remains counted as available for serving. Food-safety exposure in an elderly-care setting.

**Priority:** High

--------------------------------

### Gap 4
**Feature:** Canteen Dashboard aggregation

**Status:** Missing

**Evidence:**
Prototype `CanteenController.dashboard()` → `canteen/index.html`.
Screen Inventory **CNTN-001 — Canteen Dashboard**.

**Implementation:**
No dashboard controller or service in `canteen-service`. Only `store-service` has `StoreDashboardController` / `StoreDashboardService`.

**Impact:**
No single aggregated operational view (today's preparation, served, wasted, low stock) for the Canteen Manager. Consumers must fan out across 6+ endpoints and aggregate client-side.

**Priority:** Medium

--------------------------------

## Canteen — Extra / Divergent Implementation

| Item | Note |
|---|---|
| `CanteenTransferController` (`/api/canteen/transfers`) | Present in backend. Not present in the prototype's canteen navigation. Per FOMP_Doc05 §Canteen Journey, this is the substitute used for "request additional material from kitchen". It is a **transfer document, not a request document** — it has no approval-by-store step and no urgency/priority flag, both of which FOMP_Doc05 flags as gaps. |
| Wastage stored under `/api/canteen/consumption/wastage` | Wastage is modelled as a sub-resource of consumption rather than a first-class register as in the prototype and Screen Inventory. Implemented differently. |

---

# 2. STORE MODULE

Sources: prototype `StoreController.java`, SRS §3.4 (FR-015…FR-032, FR-064…FR-069), Screen Inventory STORE-001…STORE-014 (+4 production screens).

## Planned Features

- Item categories, Item master, Item price history, Store locations
- Suppliers + supplier-item association **with negotiated unit price**
- Purchase Order lifecycle + auto-suggest + GRN
- Transfer Challan full 8-status lifecycle
- Stock view, stock adjustment, low-stock alerts
- Stock Ledger + **Ledger export (CSV / PDF)**
- Day Book
- Store Production: BOM master + production orders + transfer
- **Days-of-Stock (7-day rolling average)**
- **Consolidated Stock toggle ("Include Work-in-Store")**
- **Material Request inbox from Canteen (approve / reject / pack / dispatch)**

## Implemented Features

- Categories & Items — `ItemController`, `ItemService`
- Suppliers — `SupplierController`, `SupplierService`
- Store locations — `StoreLocationController`, `StoreLocationService`
- PO lifecycle incl. `POST /api/store/po/auto-suggest`, `/{id}/receive` (GRN) — `PurchaseOrderController`, `PurchaseOrderService`
- Challan full lifecycle: submit → approve → pack → dispatch → acknowledge → receive → verify → close, plus dispute/cancel, `/overdue`, `/shortage` — `ChallanController`, `ChallanService`
- Stock + `PUT /api/store/stock/adjust` + `/low-stock/{locationId}` — `StockController`, `StockService`
- Ledger + `GET /api/store/ledger/daybook` — `LedgerController`, `LedgerService`
- Store Production BOM + orders + transfer — `StoreProductionController`, `StoreProductionService`
- Dashboard summary — `StoreDashboardController`

## Functional Gaps

### Gap 5
**Feature:** Material Request inbox (Store side of the request workflow)

**Status:** Missing

**Evidence:**
Prototype `StoreController.java` lines 72–77:
`GET /store/material-requests`, `GET /store/material-requests/{id}`, `POST /{id}/approve`, `POST /{id}/reject`, `POST /{id}/pack`, `POST /{id}/dispatch`.
Prototype templates `store/material-requests/list.html`, `view.html`.
Vision Document journey Steps 2–5: *"Submits request to Central Store (SUBMITTED, visible as Unpacked) → Store Manager reviews request, approves quantities (may adjust) (APPROVED) → Packs approved items (PACKING, visible as Packed) → Dispatches (DISPATCHED)"*.

**Implementation:**
No Controller. No Service. No API. Zero repo hits (see Gap 1 evidence).
`ChallanController` implements approve/pack/dispatch **against a challan the Store Manager himself created**; it does not consume an inbound canteen request. The "Unpacked / Packed" request queue described in the Vision Document does not exist as a queryable concept.

**Impact:**
Store Manager has no demand queue. Approval-with-quantity-adjustment against a canteen ask is not possible. Demand-vs-supply variance cannot be measured.

**Priority:** High

--------------------------------

### Gap 6
**Feature:** Ledger export (CSV / PDF)

**Status:** Missing

**Evidence:**
SRS **FR-032**: *"The system shall allow export of ledger data as CSV or PDF for audit and reporting purposes."*
Screen Inventory ADMIN-002 also lists an "Export button".

**Implementation:**
Repo-wide search for `csv`, `export`, `pdf` across `store-service`, `canteen-service`, `kitchen-service` `.java` files returns **zero** matches. No export endpoint, no producer/writer, no content-type handling.

**Impact:**
Ledger data cannot be extracted for external audit or statutory reporting. Auditors must be given database access.

**Priority:** Medium

--------------------------------

### Gap 7
**Feature:** Days-of-Stock (7-day rolling consumption average)

**Status:** Missing

**Evidence:**
SRS **FR-064**: *"The system shall compute a 7-day rolling average daily consumption per item and display Days_Left = Current_Qty / Avg_7Day_Consumption on Store Dashboard and Stock View. Recalculated daily."*

**Implementation:**
No implementation. Search for `daysLeft`, `days_left`, `daysOfStock`, `rollingAvg`, `avg7`, `sevenDay` across the entire backend returns **zero** matches.
`StoreDashboardService` and `StockService` compute no consumption-rate metric. No scheduled recalculation job exists.

**Impact:**
Reorder decisions are driven only by a static reorder level, not by actual burn rate. The stated forward-looking stockout prevention is absent.

**Priority:** Medium

--------------------------------

### Gap 8
**Feature:** Consolidated Stock toggle — "Include Work-in-Store"

**Status:** Missing

**Evidence:**
SRS **FR-069**: *"The system shall provide a toggle 'Include Work-in-Store' on Stock View: OFF shows raw stock in hand only (default); ON shows consolidated stock = raw stock in hand + locked quantity (untransferred semi-finished stock × BOM ratio for that raw item)."*
Depends on FR-067's "untransferred" flag.

**Implementation:**
Search for `includeWorkInStore`, `consolidat`, `untransferred`, `lockedQty`, `locked_qty` across all `.java` and `.sql` returns **zero** matches.
`StoreProductionOrder` and the store Flyway migration carry no untransferred/locked-quantity flag. `StockController.getStockByLocation` accepts no such parameter.

**Impact:**
Raw material consumed into semi-finished store production disappears from the stock view until transferred. Physical-vs-system reconciliation will show unexplained shortfalls. FR-067 and FR-068 are implemented; the reporting half (FR-069) that makes them reconcilable is not.

**Priority:** Medium

--------------------------------

### Gap 9
**Feature:** Supplier item negotiated unit price

**Status:** Partial

**Evidence:**
SRS **FR-020**: *"The system shall support associating items with specific suppliers **including negotiated unit price**."*
Screen Inventory **STORE-005 — Supplier Items (Pricing)**.

**Implementation:**
Association exists — `SupplierController` `PUT /{id}/items`, `POST /{id}/items/{itemId}`, `DELETE /{id}/items/{itemId}`.
Price does not. Flyway `V1__init_store_service.sql` lines 118–122 define `supplier_items` as a bare join table:
```
CREATE TABLE supplier_items (
    supplier_id BIGINT NOT NULL REFERENCES suppliers (id) ON DELETE CASCADE,
    item_id     BIGINT NOT NULL REFERENCES items (id)     ON DELETE CASCADE,
    PRIMARY KEY (supplier_id, item_id)
);
```
No `unit_price` / `negotiated_price` column. `Supplier.java` maps it as a plain `@ManyToMany`. No price field on the association.

**Impact:**
Supplier price comparison at PO creation is impossible. Unit price must be re-keyed manually on every PO line item, with no reference rate and no contract-price variance check.

**Priority:** Medium

--------------------------------

# 3. KITCHEN MODULE

Sources: prototype `KitchenController.java`, SRS §3.5 (FR-033…FR-040), Screen Inventory KTCHN-001…KTCHN-010.

## Planned Features

- Kitchen dashboard
- Recipe item master (create / edit / **delete**)
- Recipe management
- Production orders (create / start / complete / cancel) + production logging
- Batch distribution to canteens (dispatch / receive)
- Kitchen transfers
- Raw & semi-finished stock, wastage
- Kitchen ledger

## Implemented Features

- Recipe items + recipes (incl. `adjust-ingredient`, `deactivate`, `search`) — `RecipeController`, `RecipeService`
- Production orders + logging — `ProductionController`, `ProductionService`
- Batches: create / dispatch / receive / cancel / expired — `ProductionBatchService`
- Kitchen transfers — `KitchenTransferController`, `KitchenTransferService`
- Stock raw/semi + `PUT /raw/wastage`, `PUT /semi/wastage`, `/semi/expired`, `/semi/expiring-soon`, `/raw/low-stock` — `StockController`
- Kitchen ledger incl. `/consumption`, `/wastage` views — `LedgerController`, `KitchenLedgerService`
- Kitchen locations + routes — `KitchenLocationController`

## Functional Gaps

### Gap 10
**Feature:** Kitchen Dashboard aggregation

**Status:** Missing

**Evidence:** Prototype `KitchenController.dashboard()` → `kitchen/dashboard`. Screen Inventory **KTCHN-001 — Kitchen Dashboard**.

**Implementation:** No dashboard controller/service in `kitchen-service`.

**Impact:** Same as Gap 4 — no aggregated operational view for the Kitchen Manager.

**Priority:** Medium

--------------------------------

### Gap 11
**Feature:** Recipe Item deletion

**Status:** Missing

**Evidence:** Prototype `KitchenController.java` lines 20–21: `GET /kitchen/recipe-items/{id}/delete` and `POST /kitchen/recipe-items/{id}/delete`, with a `delete-confirm` step.

**Implementation:** `RecipeController` has `POST /items`, `PUT /items/{id}`, `GET /items`, `GET /items/{id}`. No delete or deactivate for recipe items. (`deactivate` exists for **recipes**, not for **recipe items**.)

**Impact:** Obsolete or mis-keyed recipe items cannot be retired. Master data accumulates permanently and pollutes selection lists.

**Priority:** Low

--------------------------------

**Note:** Kitchen is the most complete module. Wastage, expiry and ledger-consumption views that are missing on the canteen side are all present here — the capability exists in the codebase but was not carried across to `canteen-service`.

---

# 4. ACCOUNT MODULE

Sources: SRS §3.9 (FR-059…FR-063), Vision Document "Purchase-to-Payment" and "Bill Verification" journeys.
Note: FOMP_Doc06 marks ACCT as "planned"; `backend/CLAUDE.md` still lists account-service as "Not built" — it is in fact built. That documentation itself is stale.

## Planned Features

- Auto-create supplier bill on `po-received` event
- Bill verification via **automated 3-way match (Bill vs PO vs GRN) with 2% tolerance and auto-verify**
- Dispute handling
- Payment approval
- **Payment scheduling (SCHEDULED status)** and **payment recording (PAID)**
- Vendor ledger
- `payment-completed` Kafka event

## Implemented Features

- `BillService.createBillFromPO(POReceivedEvent)` — auto-creation ✔
- Bill verify / approve / dispute / cancel — `BillController`, `BillService`
- Payment create / approve / reject — `PaymentController`, `PaymentService`
- Vendor ledger + balance — `VendorLedgerController`, `VendorLedgerService`
- `payment-completed` published — `AccountEventProducer` line 34

## Functional Gaps

### Gap 12
**Feature:** Automated 3-way match (Bill vs PO vs GRN)

**Status:** Missing

**Evidence:**
SRS **FR-060**: *"Account Managers shall be able to verify supplier bills against PO and GRN records."*
Vision Document, Bill Verification journey, Steps 3–4:
*"3 | System | Three-way match: Bill amount vs PO amount vs Given qty | Auto-check | Tolerance: 2% or manual review"*
*"4a | System | Match passes: bill auto-verified | VERIFIED | All amounts within tolerance"*
*"4b | System | Match fails: bill flagged for manual review | DISPUTED | Discrepancy details shown"*

**Implementation:**
`BillService.verifyBill(Long id, String verifiedBy)` (line 107) performs a status-eligibility check and then sets `BillStatus.VERIFIED` with an actor and timestamp. It reads no PO record, no GRN quantity, and computes no variance. No tolerance constant exists. No auto-verify path. No discrepancy detail is produced for `disputeBill` — the dispute reason is supplied manually by the caller.

**Impact:**
Verification is a manual rubber stamp. Over-billing, quantity mismatch and price variance are not detected by the system. The primary financial control described in the Vision Document is not enforced.

**Priority:** High

--------------------------------

### Gap 13
**Feature:** Payment scheduling and payment settlement status

**Status:** Partial

**Evidence:**
Vision Document, Bill Verification journey, Steps 6–7:
*"6 | Account Manager | Schedules payment | **SCHEDULED** | Payment date set"*
*"7 | Account Manager | Records payment: mode, reference number, date | **PAID** | Vendor ledger updated"*
SRS FR-061: *"record payment against a verified bill, updating the vendor ledger."*

**Implementation:**
`PaymentStatus` enum contains only `PENDING`, `APPROVED`, `REJECTED`. There is no `SCHEDULED` and no `PAID`.
`PaymentService` exposes `createPayment`, `approvePayment`, `rejectPayment` — there is no `schedulePayment` and no settlement/mark-as-paid operation.
(`PaymentMode` — CASH/CHEQUE/BANK_TRANSFER/NEFT/RTGS/UPI — and `BillStatus.PAID`/`PARTIALLY_PAID` do exist, so the intent is partially modelled on the bill side only.)

**Impact:**
Payments cannot be scheduled to a future date, and a payment record has no terminal settled state. Cash-flow planning is unsupported; approved-but-unpaid cannot be distinguished from paid at the payment-record level.

**Priority:** Medium

--------------------------------

# 5. NOTIFICATION MODULE

Sources: prototype `NotificationController.java`, SRS §3.7 (FR-050…FR-055), FR-063.

## Planned Features

- Email on: `otp-generated`, `stock-low`, `po-sent`, `po-received`, `challan-dispatched`, `challan-received`
- Notification on `payment-completed` (FR-063)
- **Notification log listing**
- **Notification detail view**
- **Retry failed notification**
- **Notification statistics**

## Implemented Features

- All six FR-050…FR-055 Kafka listeners present in `NotificationConsumer` (`stock-low`, `challan-dispatched`, `challan-received`, `po-sent`, `po-received`, `otp-generated`)
- `EmailService` delivery
- `NotificationLog` persisted to MongoDB via `NotificationLogRepository`

## Functional Gaps

### Gap 14
**Feature:** Notification query API (list / detail / statistics)

**Status:** Missing

**Evidence:**
Prototype `NotificationController.java`: `GET /notifications`, `GET /notifications/{id}`, `GET /notifications/stats`.
Prototype templates `notifications/list.html`, `view.html`, `stats.html`.

**Implementation:**
`notification-service` contains **no controller at all**. Full file list of `notification-service/src/main/java`: `NotificationServiceApplication`, `config/KafkaConfig`, `entity/NotificationLog`, `kafka/consumer/NotificationConsumer`, 4 event POJOs, `repository/NotificationLogRepository`, `service/EmailService`.

**Impact:**
Notification history is written to MongoDB and is completely unreadable through the application. Admins cannot confirm whether an alert was sent, to whom, or whether delivery failed. The data is captured and then stranded.

**Priority:** High

--------------------------------

### Gap 15
**Feature:** Retry failed notification

**Status:** Missing

**Evidence:** Prototype `NotificationController.retry()` — `GET /notifications/{id}/retry`.

**Implementation:** No retry endpoint, no retry service method. Kafka-level `DefaultErrorHandler` + DLT provides automatic transport retry, but there is no operator-triggered resend of a specific failed notification.

**Impact:** A failed email (bad SMTP, transient outage) cannot be re-sent by an administrator. It must be re-triggered by re-running the originating business transaction, which is often impossible.

**Priority:** Medium

--------------------------------

### Gap 16
**Feature:** Payment-completed notification

**Status:** Missing

**Evidence:**
SRS **FR-063**: *"On payment completion, the system shall publish a payment-completed event to Kafka **for notification and audit processing**."*
Vision Document, Purchase-to-Payment, Step 14: *"Publishes PAYMENT_COMPLETED event → Audit trail + notification"*.

**Implementation:**
Producer side works — `AccountEventProducer` publishes to `payment-completed`.
Consumer side absent — `NotificationConsumer` has six `@KafkaListener` methods; none subscribes to `payment-completed`.

**Impact:**
Event is published to a topic with no notification consumer. No party is informed of payment completion.

**Priority:** Medium

--------------------------------

# 6. AUDIT MODULE

Sources: SRS §3.8 (FR-056…FR-058), prototype `DashboardController.audit()` and `UserController.userAudit()`.

## Planned Features

- Consume business events from **all** services, persist immutable log (FR-056)
- 90-day TTL auto-purge (FR-057)
- **Query by user, action type, entity, and date range** (FR-058)
- Per-user audit trail

## Implemented Features

- `AuditKafkaConsumer` single multi-topic listener, `AuditLogService`, MongoDB `AuditLog`
- TTL configured
- `GET /api/audit`, `GET /api/audit/{id}`, `GET /api/audit/stats`

## Functional Gaps

### Gap 17
**Feature:** Audit query by action type and entity

**Status:** Partial

**Evidence:** SRS **FR-058**: *"Admins shall be able to query the audit log by **user, action type, entity**, and date range."*

**Implementation:**
`AuditController.getAuditLogs` accepts `serviceName`, `kafkaTopic`, `actor`, `correlationId`, `from`, `to`, `page`, `size`, `sort`.
`actor` covers "user"; `from`/`to` cover "date range". There is **no `action` / `actionType` parameter** and **no `entityType` / `entityId` parameter**. `kafkaTopic` is a technical proxy for action, not a business action type.

**Impact:**
"Show me everything that happened to Purchase Order PO-1042" cannot be answered. Entity-centric audit trail — the normal investigative question — is unsupported. The prototype's per-user audit screen (`/users/{id}/audit`) is only approximable via a free-text `actor` match.

**Priority:** Medium

--------------------------------

### Gap 18
**Feature:** Audit coverage of business events

**Status:** Partial — audit graph is broken at both ends

**Evidence:** SRS FR-056: *"consume business events from **all services**"*.

**Implementation:**
`AuditKafkaConsumer` subscribes to 12 topics. Cross-checking against every topic actually published anywhere in the backend:

*Consumed but never published by any producer (dead subscriptions — these business events are never audited because they are never emitted):*
- `challan-approved`
- `daily-report`
- `items-produced`
- `items-prepared`

*Published but not subscribed by audit (real events that escape the audit log):*
- `payment-completed` (published by `AccountEventProducer`)
- `store-production-completed` (published by `store-service`)

**Impact:**
Challan approval, daily report submission/approval, kitchen production completion and canteen preparation completion generate **no audit record** — four of the most control-sensitive business actions in the system. Separately, every payment completion and store production completion is invisible to the audit trail. FR-056 is not met.

**Priority:** High

--------------------------------

# 7. USER / AUTH MODULE

## Planned Features

FR-001…FR-014: register, login, logout/blacklist, forgot password + OTP, reset password, list users, user count, user detail, create user, change role, toggle status, soft delete, service health, view profile, update profile. Plus prototype per-user audit trail.

## Implemented Features

All of FR-001 through FR-014 are implemented — `AuthController`, `AdminController`, `UserController`, `ServiceHealthController`, `AuthService`, `AdminService`, backed by `JwtService`, `OtpService`, `TokenBlacklistService`, `RateLimiterService` in `common-security`.

## Functional Gaps

### Gap 19
**Feature:** Per-user audit trail

**Status:** Partial

**Evidence:** Prototype `UserController.userAudit()` — `GET /users/{id}/audit` → `users/audit.html`.

**Implementation:**
No user-scoped audit endpoint. Only the generic `GET /api/audit?actor=...` free-text filter. There is no `userId` filter and no join between `user-service` identities and audit `actor` values.

**Impact:**
"What has this user done" requires an exact-string actor guess and cannot be reliably scoped to a user ID.

**Priority:** Low

--------------------------------

**No unrequested backend functionality was found in user/auth.** All endpoints trace to a documented FR.

---

# 8. SUMMARY

## By module

| Module | Planned | Implemented | Missing | Partial |
|---|---|---|---|---|
| Canteen | 11 | 7 | 2 | 2 |
| Store | 14 | 9 | 4 | 1 |
| Kitchen | 8 | 6 | 2 | 0 |
| Account | 7 | 5 | 1 | 1 |
| Notification | 10 | 7 | 3 | 0 |
| Audit | 4 | 2 | 0 | 2 |
| User / Auth | 15 | 14 | 0 | 1 |
| **Total** | **69** | **50** | **12** | **7** |

## Gaps by priority

| Priority | Count | Gaps |
|---|---|---|
| High | 5 | 1 (Canteen Material Request), 3 (Expired goods alert), 5 (Store Material Request inbox), 12 (3-way match), 14 (Notification query API), 18 (Audit coverage) |
| Medium | 11 | 2, 4, 6, 7, 8, 9, 10, 13, 15, 16, 17 |
| Low | 2 | 11 (Recipe item delete), 19 (Per-user audit trail) |

## The single largest gap

**The Material Request workflow does not exist in any form.**

It is documented end-to-end in FOMP_Doc01 as a 10-step, two-service business cycle; it is fully clicked through in the prototype on **both** the canteen side (6 routes) and the store side (6 routes); and it is referenced in FOMP_Doc05 and FOMP_Doc16. In the implementation there is **no entity, no table, no repository, no service and no controller** — a repo-wide search returns zero hits.

The Transfer Challan implementation is complete and high quality, but it is the *fulfilment* half of the cycle only. It presumes the Store Manager already knows what the canteen needs. The *demand* half — raise, submit, approve-with-adjustment, and the resulting demand-vs-supply variance — is absent.

## Secondary theme

Several capabilities were built in `kitchen-service` and not carried across to `canteen-service` despite identical requirements: expired-stock endpoints, ledger consumption/wastage views. Closing Gaps 2 and 3 is largely a matter of porting existing kitchen patterns.

## Documentation accuracy note

`backend/CLAUDE.md` lists `account-service` as "Not built" and FOMP_Doc06 marks the ACCT module as "planned". Both are stale — account-service is implemented with bills, payments and vendor ledger. This does not affect the functional gap count but should be corrected so that planning is not made against a false baseline.
