# FOMP App — Complete Project Reference Graph
## Last Updated: July 2026 (Canteen vertical built — FE screens + CanteenLocationController; Store masters + Store Production UI built; Kitchen vertical complete. See Sections 4, 6, 13)

---

## 1. SYSTEM ARCHITECTURE

```
┌─────────────────────────────────────────────────────────────────────┐
│                        FRONTEND (React 18 + TS)                     │
│                    localhost:3000 / localhost:5173                   │
└──────────────────────────────┬──────────────────────────────────────┘
                               │ HTTP (CORS handled here)
┌──────────────────────────────▼──────────────────────────────────────┐
│                    API-GATEWAY (port 8080)                           │
│           Spring Cloud Gateway (WebFlux / Reactive)                 │
│    Routes: /api/auth/** /api/user/** /api/admin/** → USER-SERVICE   │
│            /api/store/** → STORE-SERVICE                            │
│            /api/kitchen/** → KITCHEN-SERVICE                        │
│            /api/canteen/** → CANTEEN-SERVICE                        │
│            /api/accounts/** → ACCOUNT-SERVICE (built, :8087)        │
│    CORS: gateway-level only (services have CORS disabled)           │
│    No Spring Security — pure router                                 │
│    No GatewayConfig.java — routes in application.yml only           │
└──────────────────────────────┬──────────────────────────────────────┘
                               │
        ┌──────────────────────┼──────────────────────┐
        ▼                      ▼                      ▼
┌──────────────┐  ┌───────────────────┐  ┌──────────────────┐
│ EUREKA       │  │ CONFIG-SERVER     │  │ COMMON-SECURITY  │
│ port 8761    │  │ port 8888         │  │ (JAR library)    │
│ Service      │  │ Native backend    │  │ Not a service    │
│ Discovery    │  │ classpath:/config │  │ No port          │
│              │  │ Profiles: native  │  │ No Eureka reg    │
└──────────────┘  └───────────────────┘  └──────────────────┘
```

### Service Registry

| Service | Port | Database | DB Name | Framework |
|---------|------|----------|---------|-----------|
| service-discovery | 8761 | None | — | Spring Cloud Netflix Eureka |
| config-server | 8888 | None | — | Spring Cloud Config (native) |
| api-gateway | 8080 | None | — | Spring Cloud Gateway (WebFlux) |
| user-service | 8081 | PostgreSQL | userdb | Spring Boot 3.3.6 + JPA |
| store-service | 8082 | PostgreSQL | storedb | Spring Boot 3.3.6 + JPA |
| notification-service | 8083 | MongoDB | notificationdb | Spring Boot 3.3.6 + Mongo |
| kitchen-service | 8084 | PostgreSQL | kitchendb | Spring Boot 3.3.6 + JPA |
| canteen-service | 8085 | PostgreSQL | canteendb | Spring Boot 3.3.6 + JPA |
| audit-service | 8086 | MongoDB | auditdb | Spring Boot 3.3.6 + Mongo |
| account-service | 8087 | PostgreSQL | accountdb | Spring Boot 3.3.6 + JPA |

### Technology Stack

| Layer | Technology | Version |
|-------|-----------|---------|
| Language | Java | 17 |
| Framework | Spring Boot | 3.3.6 |
| Cloud | Spring Cloud | 2023.0.3 |
| Frontend | React + TypeScript + Ant Design | 18 + 5.x |
| SQL DB | PostgreSQL | 16 (Docker) |
| NoSQL DB | MongoDB | 7.0 (Docker) |
| Cache | Redis | 7.2 (Docker) |
| Messaging | Apache Kafka | Confluent 7.6.0 (Docker) |
| Migration | Flyway | via Spring Boot |
| API Docs | SpringDoc OpenAPI | 2.3.0 |
| Container | Docker Desktop | Local dev |

---

## 2. COMMON-SECURITY MODULE

### Package Structure
```
common-security/src/main/java/org/ctn/security/
├── config/
│   ├── RedisConfig.java          — Redis beans (StringRedisTemplate, RedisTemplate)
│   └── SecurityConfig.java       — SecurityFilterChain, CORS disabled, Swagger permitAll
├── dto/
│   └── ApiResponse.java          — Shared response wrapper {success, data, message, timestamp}
├── exception/
│   └── GlobalExceptionHandler.java — Shared @RestControllerAdvice for all services
├── filter/
│   └── CorrelationIdFilter.java  — X-Correlation-ID header + MDC logging
└── service/
    ├── JwtAuthenticationFilter.java — OncePerRequestFilter, JWT validation
    ├── JwtService.java            — Token generation, claim extraction
    ├── JwtUserDetailsService.java  — Default UserDetailsService (no DB)
    ├── OtpService.java            — Redis-backed OTP generation/validation
    ├── RateLimiterService.java    — Redis Lua script rate limiting
    ├── SecurityAutoConfiguration.java — @AutoConfiguration, @ComponentScan
    └── TokenBlacklistService.java — JWT blacklist via Redis
```

### Key Decisions
- SecurityConfig has `.cors(AbstractHttpConfigurer::disable)` — CORS only at gateway
- JwtAuthenticationFilter sets principal as `UserDetails` object (not String)
- JwtUserDetailsService registered via `@ConditionalOnMissingBean` — user-service overrides with its own
- GlobalExceptionHandler handles: Validation, BadCredentials, AccessDenied, IllegalArgument, IllegalState, DataIntegrity, catch-all
- ApiResponse used by ALL services — store/kitchen/canteen should migrate from local copies

### What's NOT in common-security
- No `spring.application.name` (was causing Eureka registration — FIXED)
- No `@EnableDiscoveryClient` (was in SecurityAutoConfiguration — REMOVED)
- No `application.properties` or `application.yml`
- No `spring-boot-maven-plugin` in pom.xml
- No Eureka dependency (scope: provided in pom)

---

## 3. USER-SERVICE

### Package Structure
```
user-service/src/main/java/org/ctn/user/
├── config/
│   ├── UserSecurityConfig.java   — AuthenticationProvider, AuthManager, PasswordEncoder
│   └── RestTemplateConfig.java   — RestTemplate bean for health aggregation
├── controller/
│   ├── AuthController.java       — /api/auth/** (register, login, logout, forgot, reset)
│   ├── AdminController.java      — /api/admin/** (users CRUD, counts)
│   ├── ServiceHealthController.java — /api/admin/services/health (aggregated)
│   └── UserController.java       — /api/user/profile (get/update own profile)
├── dto/
│   ├── AuthRequest.java          — login request
│   ├── AuthResponse.java         — login/register response (token, user info)
│   ├── RegisterRequest.java      — registration request
│   ├── ForgotPasswordRequest.java — validated email DTO
│   ├── ResetPasswordRequest.java — email + OTP + newPassword DTO
│   ├── UserResponse.java         — user list/detail DTO (never exposes password)
│   ├── CreateUserRequest.java    — admin create user DTO
│   └── ChangeRoleRequest.java    — admin change role DTO
├── entity/
│   ├── User.java                 — @Table("users"), implements UserDetails
│   └── Role.java                 — enum: ROLE_ADMIN, ROLE_STORE_MANAGER, etc.
├── exception/
│   ├── TooManyRequestsException.java — 429 with retryAfterSeconds
│   └── UserExceptionHandler.java — @Order(1), handles TooManyRequestsException only
├── kafka/
│   ├── event/OtpEvent.java       — OTP Kafka event
│   └── producer/OtpEventProducer.java — publishes to "otp-generated" topic
├── repository/
│   └── UserRepository.java       — paginated queries, search, filter by role/status
└── service/
    ├── AuthService.java          — login (sets lastLoginAt), register, logout, forgot, reset
    └── AdminService.java         — user CRUD, counts, role change, status toggle
```

### API Endpoints

| Method | Path | Auth | Purpose |
|--------|------|------|---------|
| POST | /api/auth/register | Public | Register new user (ROLE_USER only) |
| POST | /api/auth/login | Public | Login, returns JWT |
| POST | /api/auth/logout | JWT | Blacklist token in Redis |
| POST | /api/auth/forgot-password | Public | Generate OTP → Kafka → email |
| POST | /api/auth/reset-password | Public | Validate OTP, reset password |
| GET | /api/user/profile | All roles | Get own profile (UserResponse DTO) |
| PATCH | /api/user/profile | All roles | Update own name |
| GET | /api/admin/users | ADMIN | Paginated user list with filters |
| GET | /api/admin/users/count | ADMIN | {total, active, inactive} |
| GET | /api/admin/users/{id} | ADMIN | Single user detail |
| POST | /api/admin/users/create | ADMIN | Create user with role |
| PATCH | /api/admin/users/{id}/role | ADMIN | Change role → blacklists tokens |
| PATCH | /api/admin/users/{id}/status | ADMIN | Toggle active/inactive |
| DELETE | /api/admin/users/{id} | ADMIN | Soft delete |
| GET | /api/admin/services/health | ADMIN | Aggregated health of all services |

### Database: userdb
```sql
Table: users
  id, first_name, last_name, email (unique), password (bcrypt),
  role (VARCHAR), is_enabled, last_login_at, created_at, updated_at
  
Flyway:
  V1__init_user_service.sql  — users table + admin seed
  V2__add_last_login_at.sql  — last_login_at column
```

### Roles
```
ROLE_ADMIN            — access to all modules
ROLE_STORE_MANAGER    — store operations
ROLE_KITCHEN_MANAGER  — kitchen operations
ROLE_CANTEEN_MANAGER  — canteen operations
ROLE_ACCOUNT_MANAGER  — accounts operations (account-service built, port 8087)
ROLE_USER             — profile only
```

---

## 4. STORE-SERVICE

### Database: storedb (11 tables + 1 price history + 3 production)
```
Flyway V1: item_categories, store_locations, items, suppliers, supplier_items,
           stock, purchase_orders, po_line_items, transfer_challans,
           challan_line_items, ledger
Flyway V2: item_price_history
Flyway V3: store_production_bom, store_production_bom_ingredients,
           store_production_orders                      [BUILT — was PLANNED]
Flyway V4: items.avg_daily_consumption column           [column BUILT; days-of-stock
           calc NOT wired into DTOs/services — still PLANNED]
```

### Frontend-facing endpoints added (July 2026 — Store UI Phases S1–S4)
- `GET /api/store/stock/search?locationId=&categoryId=&search=` → `Page<StockResponse>`
  (STORE-012 Stock View — paginated + filterable; existing List endpoints untouched)
- `GET /api/store/dashboard/summary?locationId=` → StoreDashboardSummaryResponse
  (STORE-001 KPI counts: totalStockItems, lowStockCount, pendingPoCount
   [SENT+PARTIALLY_RECEIVED], pendingChallanCount [SUBMITTED..IN_TRANSIT], totalStockValue)
- `GET /api/store/ledger?locationId=&itemId=&fromDate=&toDate=&type=&page=&size=`
  → `Page<LedgerResponse>` (STORE-013 Stock Ledger — paginated + filterable;
   type=IN|OUT|ALL maps to MovementDirection; existing List endpoints untouched)
- `GET /api/store/po?status=&supplierId=&fromDate=&toDate=&page=&size=`
  → `Page<POResponse>` (STORE-006 PO List — filters added to the existing paginated
   endpoint; default sort createdAt DESC when caller sends none)
- `GET /api/store/challans?status=&fromLocationId=&toLocationId=&fromDate=&toDate=&page=&size=`
  → `Page<ChallanResponse>` (STORE-009 Challan List — filters added to existing paginated
   endpoint; fromLocationId/toLocationId drive Outgoing/Incoming tabs; default sort
   challanDate DESC when caller sends none)
- Day Book (STORE-014) uses existing `GET /api/store/ledger/daybook?locationId=&date=`
- PO create/send/receive/cancel/detail (STORE-007/008) use existing endpoints:
  POST /api/store/po, PUT /{id}/send, PUT /{id}/receive, PUT /{id}/cancel?reason=, GET /{id}
- Challan create + full workflow (STORE-010/011) use existing endpoints:
  POST /api/store/challans, GET /{id}, and PUT /{id}/{submit|approve|pack|dispatch|
  acknowledge|receive|verify|cancel}

### Store UI screens built (frontend)
- ✅ STORE-001 Store Dashboard   ✅ STORE-012 Stock View
- ✅ STORE-013 Stock Ledger      ✅ STORE-014 Day Book
- ✅ STORE-006 PO List           ✅ STORE-007 Create PO   ✅ STORE-008 PO Detail + GRN
- ✅ STORE-009 Challan List      ✅ STORE-010 Create Challan   ✅ STORE-011 Challan Detail + Workflow
- ✅ STORE-002 Categories   ✅ STORE-003 Items   ✅ STORE-004 Suppliers   ✅ STORE-005 Locations
  (masters CRUD under /store/masters/{categories,items,suppliers,locations})
- ✅ STORE-015/016 BOM Master + Detail   ✅ STORE-017/018 Production Order List + Create
  (Store Production under /store/production/{boms,orders} — separate from Kitchen recipes)
- Store vertical FE complete, incl. days-of-stock column, Stock-Out Risk KPI,
  Include-Work-in-Store toggle (FR-064/069), ledger CSV/PDF export (FR-032),
  and supplier negotiated pricing + PO-line price prefill (FR-020).

### Cross-role UI screens built (frontend)
- ✅ My Profile (/profile) — view account details + edit firstName/lastName
  via GET/PATCH /api/user/profile. Available to every authenticated role
  (not role-gated). Syncs auth store on save so the header name updates.
- ✅ Admin User Management (/admin/users) — full CRUD table (list/search/
  filter/paginate, create, view, edit-role, status toggle, delete) over the
  7 /api/admin/** endpoints. Extracted out of the Admin Dashboard, which is
  now KPI cards + system health + a "Manage users →" link.
- ✅ Admin Roles & Permissions (/admin/roles) — role-only variant of the
  user list; single action = change role (reuses EditRoleDrawer +
  PATCH /api/admin/users/{id}/role). No create/delete/status here.
- ✅ Accounts vertical (ACCT-002..005) — Bills (list Pending/All, detail with
  verify/approve/dispute/cancel, create-bill drawer), Payments (record from
  bill, list, approve/reject), Vendor Ledger (per-supplier entries + balance).
  AM lands on /accounts/bills (no dashboard screen). /accounts/bills/:id is the
  bill detail. Store supplier+item read granted to ACCOUNT_MANAGER (Phase 0).
- ✅ Kitchen vertical (KTCHN) — complete. Kitchen Items + Recipes masters,
  Stock (raw+semi, wastage, initialize), Production (orders detail with
  start/complete/cancel + batches with distributions/dispatch/receive),
  Transfers (create/dispatch/receive/cancel), Ledger (per-location, item
  filter), Kitchen Locations master (admin). KM lands on
  /kitchen/production/orders (no dashboard endpoint). Shared
  KitchenLocationSelect. Store supplier+item read already allowed KM.
- ✅ Canteen vertical (CNTN) — complete. Menu (items + ingredients, activate/
  deactivate, search, by-type), Preparation (orders detail with start/complete/
  cancel), Stock (raw + semi + finished-goods, available finished), Consumption
  (record consumption + wastage, by-location/date), Transfers (create/dispatch/
  receive/cancel), Daily Reports (create/submit + admin approve/reject, detail),
  Ledger (per item+location, per location, date-range), Canteen Locations master
  (admin create; CM read). CM lands on /canteen/dashboard (placeholder — no
  dashboard endpoint). Shared CanteenLocationSelect.
- Pending: Audit UI only.

### Kitchen UI deltas (code wins)
- No kitchen-dashboard endpoint — KM home is /kitchen/production/orders.
- Paginated lists: production orders, batches, transfers. Everything else
  (stock, ledger, by-status, by-location) returns plain arrays. Status
  filters use the by-status list endpoints; "ALL" uses the paginated one.
- Verb endpoints use query params: order cancel ?reason=, batch
  cancel/receive (?toKitchenId=&receivedQty=&remarks=), transfer
  dispatch ?dispatchRemarks= / cancel ?reason=, recipe adjust-ingredient
  (?ingredientItemId=&newQuantity=&reason=).
- Kitchen items are a separate master (RecipeItem), distinct from store
  items; RAW_MATERIAL items may link a store item (optional).
- ledgerType is a plain String on the backend; FE maps known
  KitchenLedgerType values, falls back to raw.
- Kitchen item `unit` is a free String (not the store UnitType enum).

### Canteen UI deltas (code wins)
- No canteen-dashboard endpoint — /canteen/dashboard is a DashboardPlaceholder
  (unlike Kitchen, KM has no landing screen either; CM still lands here).
- Paginated list: preparation orders only. Everything else (stock, ledger,
  consumption, transfers list, reports list, by-status/by-location) returns
  plain arrays; status filters use the by-status endpoints.
- Verb endpoints use query params: preparation cancel ?reason=, transfer
  dispatch ?dispatchRemarks= / receive (?remarks=) / cancel ?reason=, daily
  report reject ?reason=.
- Daily Report is submit → admin approve/reject (approve/reject are ADMIN-only,
  not CM). Menu item deactivate is ADMIN-only.
- Menu items: create plain or create-with-ingredients (two endpoints);
  MenuItem links a kitchen RecipeItem (IDs only, denormalised names).
- Stock is split across three endpoints (raw / semi / finished); finished goods
  also expose an available-only cut for preparation.

### Accounts UI deltas (code wins)
- ACCT-001 Accounts Dashboard: NO backend endpoint (GET /api/accounts/dashboard
  does not exist) — skipped; AM home is /accounts/bills.
- Bills list has no server status filter (getAllBills(Pageable) only) — UI
  offers two cuts: Pending Verification (GET /bills/pending) + All Bills
  (GET /bills paginated). No arbitrary status filtering.
- dispute/cancel (bills) and reject (payments) take ?reason= as a QUERY param,
  not a body — shared ReasonModal supplies it.
- Manual bill line items denormalise itemName/itemCode/unitName from the picked
  store item (no cross-service relation); unitName = the item's UnitType value.
- Record Payment amount is capped client-side at the bill's outstanding balance.

### ROLE_ACCOUNT_MANAGER blocker — RESOLVED (2026-07-25)
- account-service controllers already gated on hasAnyRole('ADMIN',
  'ACCOUNT_MANAGER') but the role was unassignable. Added it to:
  backend Role enum + AdminService label map + V3 migration (role_enum type;
  users.role is VARCHAR so cosmetic); frontend UserRole union + all role maps
  (labels/home/badge/tag) + create/edit/filter dropdowns.
- Account-manager login now lands on /accounts/bills (roleRedirect), with the
  role's sidebar entries active.
- Accounts UI (Bills, Verify, Payments, Vendor Ledger) is BUILT — vertical complete.

### Known frontend-vs-spec deltas (backend DTO wins)
- Profile (/profile): user-service GET/PATCH /api/user/profile return the
  UserResponse DTO RAW (ResponseEntity.ok(dto)), NOT wrapped in ApiResponse —
  unlike /api/admin/**. profile.api unwraps with .data, not .data.data.
  PATCH accepts only {firstName,lastName}; email/role/password are ignored
  server-side (admin-only elsewhere).
- Day Book: DayBookLineResponse gives consolidated columns (poReceipt,
  transferIn, return, transferOut, prodConsumption, prodReceipt, adjustmentIn,
  adjustmentOut[incl. wastage], closing). The spec's finer department splits
  (Receipt=PO/Langar/CTN/Other, Transfer=CTN/LGR/Pusa) are NOT in the DTO —
  frontend renders the consolidated columns as-is.
- Stock View days-of-stock + Include-Work-in-Store toggle BUILT (FR-064/069).
  avg_daily_consumption is wired: recomputed on every OUT movement and by a
  daily scheduled recompute-all (00:05, 7-day window). StockResponse carries
  daysLeft; with includeWorkInStore=true it also carries lockedQuantity /
  availableQuantity (raw committed to completed-untransferred orders) and
  workInStoreQuantity / consolidatedQuantity (produced output not yet posted).
  Dashboard adds stockOutRiskCount (< 7 days cover).
- Create PO (STORE-007): supplier_items promoted to the SupplierItem association
  entity with a negotiated unit_price (FR-020, Flyway V6). GET
  /api/store/suppliers/{id}/items returns items + price; the PO item dropdown
  still shows ALL active items (BR-004), but selecting an item prefills its
  negotiated price when one exists (still manually overridable).
- PO Detail (STORE-008): backend stores only cumulative receivedQuantity per line
  + the LATEST bill (billNumber/billDate/billAmount overwritten each GRN). There is
  NO per-receipt GRN history table, so the "GRN history section" shows current
  received/pending state per line, not a list of past receipts.
- Challan transitions (STORE-011): backend uses explicit verb endpoints
  (PUT /{id}/submit|approve|pack|dispatch|acknowledge|receive|verify), NOT the spec's
  single PATCH /status. Only the valid next action is shown per status.
- Challan Detail timeline: no dedicated status-history log exists — the timeline is
  built from the by/date milestone fields (created/approved/dispatched/received/verified),
  not every intermediate transition.
- Challan List Outgoing/Incoming tabs: "managed locations per manager" is not modeled,
  so the tabs filter by a selected location (Outgoing=fromLocationId, Incoming=toLocationId).
- Create Challan: source/destination dropdowns both list all active locations
  (validation enforces they differ); backend re-validates stock availability on dispatch.
- Create Challan "Save as Draft" only (no combined create+submit) — Submit is one click
  away on the detail page. VERIFIED is terminal in the manager UI (Close endpoint exists
  but is not surfaced, matching the spec's button set which ends at Verify).

### API path truth (FOMP_Doc06 is stale — code wins)
- POs:      `/api/store/po`         (doc says /purchase-orders)
- Challans: `/api/store/challans`   (doc says /transfer-challans)
- Categories: `/api/store/categories` (doc says /item-categories)
- Day Book: `GET /api/store/ledger/daybook?locationId=&date=` (doc says /api/store/daybook)

### Key Entities
- Item → category, unit, reorder_level, max_stock_level, avg_daily_consumption (PLANNED — 7-day rolling avg, drives days-of-stock)
- Stock → item + location (unique), weighted avg price
- PurchaseOrder → DRAFT/SENT/PARTIALLY_RECEIVED/FULLY_RECEIVED/CANCELLED
- TransferChallan → DRAFT/SUBMITTED/APPROVED/PACKING/DISPATCHED/IN_TRANSIT/RECEIVED/VERIFIED
- Ledger → append-only, movement IN/OUT, balance_after
- StoreProductionBom (PLANNED) → output_item_id (SEMI_FINISHED), output_quantity_base
- StoreProductionBomIngredient (PLANNED) → bom_id, raw_item_id, ratio_quantity
- StoreProductionOrder (PLANNED) → bom_id, target_output_quantity, status (PENDING/COMPLETED/CANCELLED), is_transferred flag — separate module from kitchen-service recipe engine

### Kafka Topics Published
- `stock-low` → notification-service
- `po-sent` → notification-service
- `po-received` → notification-service + account-service
- `challan-dispatched` → notification-service
- `challan-received` → notification-service
- `store-production-completed` (PLANNED) → notification-service, audit-service
- `store-production-transferred` (PLANNED) → notification-service, audit-service
- `material-request-approved` → notification-service, audit-service  [Material Request — Gap 5]
- `material-request-dispatched` → notification-service, audit-service
- `material-request-rejected` → notification-service, audit-service
- Consumes `material-request-submitted` (from canteen-service) → seeds inbound queue

### Material Request inbox (STORE — Gap 5, BUILT)
- MaterialRequestController → `/api/store/material-requests` (ADMIN/STORE_MANAGER):
  list (paginated, filter status/storeLocationCode), get, approve, reject, pack, dispatch
- Store-side copy seeded from `material-request-submitted` (event-carried, no cross-service FK)
- approve → generates a linked TransferChallan in APPROVED state via
  `ChallanService.createApprovedChallan` (Central Store → CANTEEN store_location);
  pack + dispatch delegate to ChallanService (dispatch deducts source stock +
  ledger OUT + emits `challan-dispatched`). MaterialRequest.challanId links them.
- Flyway V5: material_requests, material_request_lines

---

## 5. KITCHEN-SERVICE

### Database: kitchendb (14 tables)
```
Flyway V1: kitchen_locations, kitchen_transfer_routes, recipe_items, recipes,
           recipe_ingredients, raw_material_stock, semi_finished_stock,
           production_orders, production_logs, production_batches,
           batch_distributions, kitchen_transfers, kitchen_transfer_lines,
           kitchen_ledger
```

### Key Entities
- RecipeItem → RAW_MATERIAL / SEMI_FINISHED / FINISHED
- Recipe → ingredients with wastage factors, cost estimation
- ProductionOrder → PENDING/IN_PROGRESS/COMPLETED/CANCELLED/FAILED
- KitchenLedger → append-only per item per kitchen

---

## 6. CANTEEN-SERVICE

### Database: canteendb (16 tables)
```
Flyway V1: canteen_locations, canteen_transfer_routes, menu_items,
           menu_ingredients, canteen_raw_material_stock,
           canteen_semi_finished_stock, finished_goods_stock,
           preparation_orders, preparation_logs, consumption_records,
           wastage_records, daily_reports, daily_report_lines,
           canteen_transfers, canteen_transfer_lines, canteen_ledger
```

### Controllers / API base paths (all @PreAuthorize ADMIN/CANTEEN_MANAGER unless noted)
- CanteenLocationController → `/api/canteen/locations` (POST create = ADMIN only; GET list/{id})
- MenuController → `/api/canteen/menu/items` (+ /with-ingredients, /{id}/deactivate = ADMIN,
  /{id}/ingredients, /type/{itemType}, /search)
- PreparationController → `/api/canteen/preparation/orders` (+ /{id}/start|complete|cancel,
  /location/{id}, /status/{status}) — orders list is paginated
- StockController → `/api/canteen/stock/{raw|semi|finished}/location/{id}` (+ finished/available/{id})
  - Expired finished goods (Gap 3, BUILT): `/finished/expired`, `/finished/expiring-soon?withinHours=2`
    (mirrors kitchen /semi/expired, /semi/expiring-soon). `FinishedGoodsStockResponse.expiringSoon` added.
- ConsumptionController → `/api/canteen/consumption` (+ /wastage, /location/{id}[/date/{date}|/date-range])
  - Wastage register READ (Gap 2, BUILT): `/wastage/location/{id}` (paginated),
    `/wastage/location/{id}/date/{date}`, `/wastage/total?itemId=&locationId=&from=&to=`

### Canteen Kafka (BUILT)
- Publishes `material-request-submitted` (Gap 1) and `finished-goods-expired` (Gap 3).
- `FinishedGoodsExpiryService` (@Scheduled hourly, store cron pattern) detects expired finished
  goods still in stock → publishes `finished-goods-expired` → notification-service email
  (FR-044 auto-flagging). Non-destructive; isAvailable() already excludes expired from serving.
- Consumes store material-request-approved/dispatched/rejected (Gap 1).
- CanteenTransferController → `/api/canteen/transfers` (+ /{id}/dispatch|receive|cancel,
  /{id}, /canteen/{id})
- DailyReportController → `/api/canteen/reports` (+ /{id}/submit, /{id}/approve|reject = ADMIN,
  /{id}, /location/{id}[/date-range], /status/{status} = ADMIN)
- LedgerController → `/api/canteen/ledger/{item/{itemId}/location/{locationId} | location/{id} | date-range}`
- MaterialRequestController → `/api/canteen/material-requests` (ADMIN/CANTEEN_MANAGER):
  create, list (paginated), get, submit, cancel, verify-on-receipt  [Gap 1, BUILT]
  - Demand system-of-record. Lines reference store items (denormalised, no MenuItem FK).
  - First real Kafka in canteen-service: publishes `material-request-submitted` on submit;
    consumes `material-request-approved`/`-dispatched`/`-rejected` from store to mirror status.
  - verify-on-receipt records received quantities + marks VERIFIED (no MenuItem-keyed
    stock post — store raw items have no canteen MenuItem). Flyway V2: material_requests,
    material_request_lines.

### Key Entities
- MenuItem → links to kitchen RecipeItem
- PreparationOrder → PENDING/IN_PROGRESS/COMPLETED/CANCELLED
- FinishedGoodsStock → daily counter reset, shelf life tracking
- DailyReport → unique per canteen per date, submit/approve workflow

---

## 7. NOTIFICATION-SERVICE

### Database: MongoDB (notificationdb)
### Kafka Consumer Topics
- `stock-low` → sends stock alert email
- `po-sent` → sends PO notification
- `po-received` → sends GRN notification
- `challan-dispatched` → sends dispatch notification
- `challan-received` → sends shortage alert (if shortage)
- `otp-generated` → sends OTP email for password reset
- `material-request-approved|dispatched|rejected` → notifies canteen (Phase 1)
- `finished-goods-expired` → food-safety alert (Phase 2)
- `payment-completed` → payment alert (Gap 16 / FR-063, Phase 5)

### Notification read model (Gap 14/15/16, BUILT — Phase 5)
- `NotificationController` → `/api/notifications` (ADMIN; common-security added to pom):
  list (paginated, filter `type`/`status`/`recipient`/`from`/`to`), `GET /{id}`,
  `GET /stats`, `POST /{id}/retry`.
- `NotificationService` + paginated `findByFilters` Mongo query + stats aggregation.
- Retry re-sends a FAILED log to its recipient (HTML if body is HTML) and bumps retryCount.
- Frontend: `/notifications` list (stats cards + filters + inline retry) + `/notifications/:id`
  detail (ADMIN menu entry).

### Config
```yaml
spring.data.mongodb:
  host: ${MONGODB_HOST}
  port: ${MONGODB_PORT}
  username: ${MONGODB_USERNAME}
  password: ${MONGODB_PASSWORD}
  authentication-database: ${MONGODB_AUTH_DB}
  database: notificationdb
```

---

## 8. AUDIT-SERVICE

### Database: MongoDB (auditdb)
- 90-day TTL auto-cleanup
- Append-only audit log
- Consumes all business events from all services

### Audit integrity (Gap 17 + Gap 18, BUILT)
- Now subscribes to `payment-completed` (account-service) + `store-production-completed`
  (store-service) — previously escaped the log.
- The 4 formerly-dead subscriptions now have real producers:
  `challan-approved` (store ChallanService.approveChallan), `daily-report`
  (canteen DailyReportService submit/approve/reject), `items-produced`
  (kitchen ProductionService — kitchen's FIRST real Kafka, producer-only KafkaConfig),
  `items-prepared` (canteen PreparationService).
- `AuditLog` gains `actionType`, `entityType`, `entityId` (indexed). `AuditFieldResolver`
  derives them from topic + payload on write (shared by consumer + backfill).
- `GET /api/audit` adds `actionType`, `entityType`, `entityId` filters (FR-058).
- `POST /api/audit/backfill?batchSize=` (ADMIN) — idempotent classification of
  pre-existing records; safe to re-run; TTL self-heals the rest.

---

## 9. ACCOUNT-SERVICE (BUILT — port 8087)

### Package Structure
```
account-service/src/main/java/org/ctn/account/
├── controller/
│   ├── BillController.java       — /api/accounts/bills/**
│   ├── PaymentController.java    — /api/accounts/payments/**
│   └── VendorLedgerController.java — /api/accounts/vendor-ledger/**
├── service/
│   ├── BillService.java
│   ├── PaymentService.java
│   └── VendorLedgerService.java
├── entity/
│   ├── SupplierBill.java
│   ├── BillLineItem.java
│   ├── PaymentRecord.java
│   └── VendorLedger.java
├── enums/
│   ├── BillStatus.java
│   ├── PaymentMode.java
│   ├── PaymentStatus.java
│   └── VendorLedgerType.java
├── kafka/
│   ├── config/KafkaConfig.java
│   ├── consumer/AccountEventConsumer.java — consumes `po-received`
│   ├── producer/AccountEventProducer.java — publishes `payment-completed`
│   └── event/
│       ├── POReceivedEvent.java
│       └── PaymentCompletedEvent.java
└── repository/
    ├── SupplierBillRepository.java
    ├── BillLineItemRepository.java
    ├── PaymentRecordRepository.java
    └── VendorLedgerRepository.java
```

### Database: accountdb (V1 migration)
- `supplier_bills` — linked to PO, PENDING/VERIFIED/APPROVED/PAID/DISPUTED/CANCELLED
- `bill_line_items` — per-bill line items
- `payment_records` — payment history
- `vendor_ledger` — append-only per-supplier ledger

### Kafka Consumer: `po-received` → auto-create pending bill
### Kafka Producer: `payment-completed` → notification + audit

---

## 10. CONFIG SERVER — SHARED CONFIG

### Location: config-server/src/main/resources/config/

#### application.yml (ALL services inherit)
```yaml
spring.jpa.hibernate.ddl-auto: validate
spring.jpa.open-in-view: false
spring.flyway.enabled: true
spring.flyway.baseline-on-migrate: true
spring.data.redis: host/port/password from env vars
spring.kafka: bootstrap-servers, producer/consumer serializers
spring.jackson: dates as ISO, non-null
spring.main.allow-bean-definition-overriding: true
eureka: prefer-ip-address, service-url from env
management: health, info, prometheus, metrics
app.jwt.secret: from env var
logging.pattern: with correlationId
```

#### Per-service overrides
- user-service.yml → port 8081, datasource userdb
- store-service.yml → port 8082, datasource storedb, kafka group-id
- kitchen-service.yml → port 8084, datasource kitchendb, kafka group-id
- canteen-service.yml → port 8085, datasource canteendb, kafka group-id
- notification-service.yml → port 8083, mongodb notificationdb, kafka group-id, flyway disabled
- audit-service.yml → port 8086, mongodb auditdb, kafka group-id, flyway disabled
- api-gateway.yml → management endpoints include gateway

---

## 11. DOCKER INFRASTRUCTURE

### docker-compose.yml
```
fomp-postgres    → PostgreSQL 16 (4 DBs: userdb, storedb, kitchendb, canteendb)
fomp-mongodb     → MongoDB 7.0 (auth: mongoadmin/mongosecret, DBs: notificationdb, auditdb)
fomp-redis       → Redis 7.2 (no password in dev)
fomp-zookeeper   → Confluent Zookeeper 7.6.0
fomp-kafka       → Confluent Kafka 7.6.0
fomp-kafka-ui    → Kafka UI (localhost:9090)
```

### .env Variables
```
DB_USERNAME=postgres, DB_PASSWORD=postgres
MONGODB_HOST=localhost, MONGODB_PORT=27017
MONGODB_USERNAME=mongoadmin, MONGODB_PASSWORD=mongosecret, MONGODB_AUTH_DB=admin
REDIS_HOST=localhost, REDIS_PORT=6379, REDIS_PASSWORD=
KAFKA_BOOTSTRAP_SERVERS=localhost:9092
EUREKA_URL=http://localhost:8761/eureka/
CONFIG_SERVER_URL=http://localhost:8888
JWT_SECRET=404E635266556A586E3272357538782F413F4428472B4B6250645367566B5970
MAIL_USERNAME=..., MAIL_PASSWORD=...
CORS_ORIGIN_1=http://localhost:3000
CORS_ORIGIN_2=http://localhost:5173
```

---

## 12. REDIS KEY NAMESPACES

| Key Pattern | TTL | Purpose |
|-------------|-----|---------|
| blacklist:{jti} | Remaining token life | JWT blacklisted on logout |
| blacklist:user:{userId} | 24 hours | All tokens invalidated (role change/pw reset) |
| otp:{email} | 5 minutes | One-time password for reset |
| rate:login:{ip} | 15 minutes | 5 attempts max |
| rate:otp:{email} | 60 minutes | 3 OTP requests max |
| rate:api:{userId} | 1 minute | 100 API calls max |

---

## 13. MENU STRUCTURE (SUPER ADMIN)

```
1. Dashboard → Admin Dashboard
2. Store
   ├── Store Dashboard
   ├── Stock View (+ days-of-stock column, "Include Work-in-Store" consolidated toggle [BUILT])
   ├── Day Book (item-wise: Opening, Receipt [PO/Langar/CTN/Other], Return [Purchase/Other],
   │             Transfer [CTN/LGR/Pusa], Production Consumption, Production Receipt,
   │             Wastage, Closing) [UPDATED — see FOMP_Doc06 STORE-014]
   ├── Ledger
   ├── PO Creation
   ├── Challan → Packed (PACKING/DISPATCHED/IN_TRANSIT)
   │             Unpacked (DRAFT/SUBMITTED/APPROVED) [BUILT — packState filter, FE submenus + BE query group]
   └── Store Production [PLANNED — new, separate from Kitchen recipes]
       ├── BOM Master (STORE-015)
       ├── BOM Detail/Create (STORE-016)
       ├── Production Order List (STORE-017)
       └── Create Production Order (STORE-018)
3. Kitchen [BUILT — vertical complete]
   ├── Kitchen Dashboard (FE placeholder; KM lands on Production → Orders.
   │   Backend KPI endpoint GET /api/kitchen/dashboard/summary?locationId= exists)
   ├── Items          ├── Recipes
   ├── Stock (raw + semi, wastage, initialize)
   ├── Production → Orders, Batches
   ├── Transfers      ├── Ledger
   └── Kitchen Locations (admin)
4. Canteen [BUILT — vertical complete]
   ├── Canteen Dashboard (FE placeholder;
   │   backend KPI endpoint GET /api/canteen/dashboard/summary?locationId= exists)
   ├── Menu           ├── Preparation
   ├── Stock          ├── Consumption
   ├── Transfers      ├── Daily Reports
   ├── Ledger
   └── Canteen Locations (admin)
5. Accounts [BUILT — vertical complete; AM lands on /accounts/bills]
   ├── Bills (Pending Verification + All)
   ├── Payments (record, approve/reject)
   └── Vendor Ledger
```

### Role → Menu Visibility

| Section | Super Admin | Store Mgr | Kitchen Mgr | Canteen Mgr | Account Mgr |
|---------|-------------|-----------|-------------|-------------|-------------|
| Admin Dashboard | ✅ | ❌ | ❌ | ❌ | ❌ |
| Store | ✅ | ✅ | ❌ | ❌ | ❌ |
| Kitchen | ✅ | ❌ | ✅ | ❌ | ❌ |
| Canteen | ✅ | ❌ | ❌ | ✅ | ❌ |
| Accounts | ✅ | ❌ | ❌ | ❌ | ✅ |

---

## 14. FIXES COMPLETED

| # | Fix | Files Changed |
|---|-----|---------------|
| 1 | Deleted GatewayConfig.java (overrode application.yml routes) | api-gateway |
| 2 | CORS only at gateway, disabled in SecurityConfig | common-security, api-gateway |
| 3 | Removed admin methods from UserController | user-service |
| 4 | UserController returns UserResponse DTO (not raw User entity) | user-service |
| 5 | ApiResponse moved to common-security | common-security |
| 6 | GlobalExceptionHandler with correct HTTP status codes | common-security |
| 7 | AuthController wrapped with ApiResponse | user-service |
| 8 | AdminController wrapped with ApiResponse | user-service |
| 9 | ForgotPasswordRequest / ResetPasswordRequest DTOs with @Valid | user-service |
| 10 | JwtAuthenticationFilter sets UserDetails as principal (not String) | common-security |
| 11 | JwtUserDetailsService — conditional bean for non-user services | common-security |
| 12 | SecurityConfig from store/kitchen/canteen deleted | 3 services |
| 13 | StoreUserDetailsService/KitchenUserDetailsService/CanteenUserDetailsService deleted | 3 services |
| 14 | UserExceptionHandler for TooManyRequestsException | user-service |
| 15 | SecurityAutoConfiguration — no @EnableDiscoveryClient, no application.name | common-security |
| 16 | common-security pom — no spring-boot-maven-plugin | common-security |
| 17 | Redis requirepass removed (empty password in dev) | docker-compose |
| 18 | Zookeeper healthcheck fixed (bash /dev/tcp instead of nc) | docker-compose |
| 19 | MongoDB URI → separate host/port/username/password fields | notification/audit config |
| 20 | PATCH method added to gateway CORS allowedMethods | api-gateway |
| 21 | allowedOrigins changed from "*" to env vars (CORS_ORIGIN_1/2) | api-gateway |
| 22 | OTP via Kafka (user-service → notification-service) | user-service, notification-service |
| 23 | ServiceHealthController for aggregated health endpoint | user-service |
| 24 | spring.main.allow-bean-definition-overriding: true | config-server shared |
| 25 | Config server profiles.active: native | config-server |
| 26 | Added lastLoginAt to User entity + V2 migration | user-service |
| 27 | Swagger/OpenAPI on all services via gateway aggregation | all services |

---

## 15. KNOWN ISSUES — STILL PENDING

### Before Staging
| # | Issue | Service | Risk |
|---|-------|---------|------|
| 1 | ~~store/kitchen/canteen ApiResponse local copies~~ | ~~3 services~~ | ✅ Fixed — all import from common-security |
| 2 | ~~EmailService dead code: `log2 = null` lines~~ | ~~notification-service~~ | ✅ Fixed — cleaned up |
| 3 | ~~Kafka Dead Letter Topics not configured~~ | ~~notification, audit~~ | ✅ Fixed — DLT + DefaultErrorHandler(3 retries, 2s backoff) on all consumers |
| 4 | Actuator endpoints fully public | all services | Security recon — needs management port segregation in prod |
| 5 | ~~account-service needs frontend screens~~ | ✅ Built — Accounts vertical (Bills/Payments/Vendor Ledger) complete |

### Before Production
| # | Issue | Risk |
|---|-------|------|
| 6 | ~~Login 3 DB calls → reduce to 2~~ | ✅ Fixed — login is 2 DB calls (authenticate + save lastLoginAt) |
| 7 | ~~fail-fast: false in prod bootstrap.yml~~ | ✅ Fixed — `fail-fast: ${CONFIG_FAIL_FAST:false}` in all bootstrap.yml; set `CONFIG_FAIL_FAST=true` in prod env |
| 8 | ~~Request size limits not configured~~ | ✅ Fixed — `spring.servlet.multipart.max-file-size: 10MB` in shared config |
| 9 | JWT secret length validation at startup | Weak signing |
| 10 | ~~Structured JSON logging for ELK~~ | ✅ Fixed — `logback-spring.xml` with LogstashEncoder in all 8 services |
| 11 | Kafka topics not pre-created | Silent failures on first deploy before producers run |
| 12 | ~~MongoDB indexes not programmatic~~ | ✅ Fixed — `auto-index-creation: true` in audit-service and notification-service config |
| 13 | ~~baseline-on-migrate: true after first run~~ | ✅ Non-issue — never added; fresh DBs created by init.sql |
| 14 | JWT 24h expiry, no refresh token rotation | Compromised token valid up to 24h if Redis blacklist unavailable |
| 15 | Tracing 100% sampling in prod | ✅ Fixed — `${TRACING_PROBABILITY:0.1}` |
| 16 | api-gateway exposes routing internals via actuator | ✅ Fixed — gateway/routes removed from actuator exposure |

---

## 16. STARTUP ORDER

```
1. Docker: docker compose up -d
2. service-discovery (8761) — wait for "Started Eureka Server"
3. config-server (8888) — wait for "Started ConfigServerApplication"
4. api-gateway (8080)
5. user-service (8081)
6. store-service (8082)
7. kitchen-service (8084)
8. canteen-service (8085)
9. notification-service (8083)
10. audit-service (8086)
```

---

## 17. DOCUMENTS GENERATED

| Doc | Name | Status |
|-----|------|--------|
| 01 | Project Vision Document (v1.2) | ✅ Generated |
| 02 | Business Requirement Document (BRD) | ✅ Generated — updated with Store module changes (days-of-stock, Day Book v2, Store Production, consolidated stock) |
| 03 | Software Requirement Specification (SRS) | ✅ Generated — updated (FR-064–069) |
| 04 | User Roles & Permissions Matrix | ✅ Generated |
| 05 | User Journey Document | ✅ Generated |
| 06 | Screen Inventory Document | ✅ Generated — updated (STORE-012, STORE-014 revised; STORE-015–018 new) |
| 07 | UI/UX Specification Document | ✅ Generated |
| 08 | Database Design Document | ✅ Generated — updated (avg_daily_consumption column; 3 new Store Production tables) |
| 09 | API Design Document | ✅ Generated — updated (new stock/daybook endpoints; new production API group) |
| 10 | High Level Design (HLD) | ✅ Generated — updated (store-service scope, 2 new Kafka topics) |
| 11 | Low Level Design (LLD) | ✅ Generated — updated (StoreProductionService class design; store-service package tree) |
| 12 | Security Design Document | ✅ Generated |
| 13 | Test Strategy Document | ✅ Generated |
| 14 | Deployment & Operations Guide | ✅ Generated |
| 15 | Project Plan & Roadmap | ✅ Generated |

**Note:** Docs 02, 03, 06, 08, 09, 10, 11 updated July 2026 for Store module BRD changes (see Section 4 above). All Store module design docs now consistent.

---

## 18. FRONTEND STRUCTURE

```
src/
├── api/         — client.ts + per-domain: auth, admin, health, profile,
│                  store, kitchen, canteen, accounts
├── store/       — auth.store.ts (Zustand)
├── utils/       — roleRedirect.ts (role → landing + label + colour)
├── router/      — index.tsx (routes), paths.ts, lazyPages.tsx, PrivateRoute, RoleRoute
├── layouts/     — sidebar/menuConfig.ts (role-gated nav), AppBreadcrumb
└── pages/       — feature-first; each screen folder owns components/, hooks/,
                   validation/. Verticals: auth, admin, profile, store,
                   kitchen, canteen, accounts (all built). Per-page React
                   Query hooks wrap api/ calls.
```

### Auth Flow
```
Login → POST /api/auth/login → JWT stored in Zustand memory
     → Decode JWT → extract role → redirect to role dashboard
     → Every API call: Authorization: Bearer {token}
     → 401 response → clear store → redirect /login
```

---

## 19. ADMIN DASHBOARD (from UI mockup)

### KPI Cards
| Card | API | Status |
|------|-----|--------|
| Total Users | GET /api/admin/users/count | ✅ Built |
| Active Sessions | — | Skipped (hard to track) |
| Services Health | GET /api/admin/services/health | ✅ Built |
| Pending Approvals | GET /api/store/purchase-orders?status=DRAFT | Exists in store |

### User Management Table
| Feature | API | Status |
|---------|-----|--------|
| Paginated list | GET /api/admin/users | ✅ Built |
| Search by name/email | ?search= | ✅ Built |
| Filter by role | ?role= | ✅ Built |
| Filter by status | ?status= | ✅ Built |
| Create user | POST /api/admin/users/create | ✅ Built |
| Edit role | PATCH /api/admin/users/{id}/role | ✅ Built |
| Toggle status | PATCH /api/admin/users/{id}/status | ✅ Built |
| Delete (soft) | DELETE /api/admin/users/{id} | ✅ Built |

### Bottom Widgets
| Widget | Source | Status |
|--------|--------|--------|
| System Health | /api/admin/services/health | ✅ Built |
| Login Activity chart | — | Skipped (no login audit) |
| Recent Activities | audit-service | Exists |
