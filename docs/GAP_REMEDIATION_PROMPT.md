# Claude Code Prompt — FOMP Gap Remediation

Paste the block below into Claude Code from the `fomp/` workspace root.

---

## PROMPT

```
Read these first, in order:
1. CLAUDE.md (workspace root) — mode, conventions, definition of done
2. docs/reference/FOMP_Project_Reference_Graph.md — source of truth
3. docs/FOMP_Functional_Gap_Analysis.md — 19 functional gaps, evidence-backed

You are closing functional gaps in FOMP. Backend-first, then frontend for the same
feature in the same phase. Treat backend and frontend as one application.

## Rules

- Follow every convention in CLAUDE.md. No exceptions.
- Execute ONE phase. Then STOP and wait for approval.
- Before writing code in a phase: scan the actual code, report the concrete
  delta vs the gap document, wait for my approval.
- Do not build anything not listed in the phase you are executing.
- Do not touch services outside the phase scope.
- Flyway migration for every schema change. Never ddl-auto.
- @PreAuthorize on every endpoint. Paginated response on every list endpoint.
- ApiResponse<T> from org.ctn.security.dto.ApiResponse. Constructor injection only.
- Kafka consumers: DefaultErrorHandler(3 retries, 2s backoff) + DLT.
- No cross-service JPA relations. Store IDs + denormalised names.
- Done means: mvn clean compile && mvn test pass, npm run build && npm run lint pass.

## Phases

### Phase 1 — Material Request workflow (Gap 1 + Gap 5) — HIGH

The single largest gap. Documented in FOMP_Doc01 as a 10-step canteen→store cycle,
fully present in the prototype on both sides, entirely absent from the backend.

canteen-service:
- MaterialRequest + MaterialRequestLine entities, Flyway migration
- Lifecycle: DRAFT → SUBMITTED → APPROVED → PACKING → DISPATCHED → RECEIVED → VERIFIED
  plus CANCELLED / REJECTED. Validate transitions; reject invalid ones.
- MaterialRequestService, MaterialRequestController
- Endpoints: create, list (paginated), get by id, submit, cancel, verify-on-receipt
- Publish material-request-submitted to Kafka on submit

store-service:
- Inbound request queue. Store Manager sees SUBMITTED requests as "Unpacked".
- Endpoints: list (paginated, filter by status/location), get by id, approve
  (with per-line quantity adjustment), reject (with reason), pack (record package
  count), dispatch (vehicle details)
- On dispatch: deduct source stock, write ledger OUT entry, generate or link a
  Transfer Challan so fulfilment reuses the existing ChallanService lifecycle
  rather than duplicating it. Decide and justify: link vs generate.
- Publish material-request-approved / material-request-dispatched

audit-service: subscribe to the new topics.
notification-service: notify canteen on approve/reject/dispatch.

frontend: api/materialRequest.api.ts, React Query hooks, canteen request pages,
store inbox pages, types, Zod schemas, routes.

Report the delta before coding. Confirm the challan link/generate decision with me
before implementing it.

### Phase 2 — Canteen parity with kitchen (Gap 2 + Gap 3) — HIGH/MEDIUM

kitchen-service already implements these patterns. Port them; do not reinvent.

- GET wastage register in canteen-service. WastageRecordRepository already declares
  findByCanteenLocationId and a date-range aggregate — both are currently dead code.
  Wire them through ConsumptionService and expose paginated read endpoints.
- Expired finished-goods endpoint + alert. FinishedGoodsStockRepository.findExpiredStock()
  exists and is never called. Mirror kitchen's /semi/expired and /semi/expiring-soon.
  Publish an expiry alert event. FR-044 requires automatic flagging — include a
  scheduled check, matching whatever pattern kitchen uses.

### Phase 3 — Audit integrity (Gap 18 + Gap 17) — HIGH

- AuditKafkaConsumer subscribes to 4 topics no producer ever publishes:
  challan-approved, daily-report, items-produced, items-prepared.
  Add the missing producers in store-service, canteen-service and kitchen-service
  so these business actions are actually audited.
- Add audit subscriptions for payment-completed and store-production-completed,
  which are published today but escape the audit log.
- Add actionType and entityType/entityId filters to GET /api/audit (FR-058).
  Populate those fields on write; backfill strategy for existing records is in scope
  — propose one.

### Phase 4 — Accounts financial control (Gap 12 + Gap 13) — HIGH/MEDIUM

- Implement the 3-way match in BillService. Today verifyBill is a status flip that
  reads no PO and no GRN. Per FOMP_Doc01: compare bill amount vs PO amount vs received
  quantity, 2% tolerance, auto-verify on pass, auto-dispute with discrepancy detail on
  fail. Store-service data is needed — use the existing inter-service pattern, do not
  add a cross-service JPA relation.
- Add SCHEDULED and PAID to PaymentStatus. Add schedulePayment and a settlement
  operation. Update the vendor ledger on settlement.

### Phase 5 — Notification read model (Gap 14 + 15 + 16) — HIGH/MEDIUM

notification-service has no controller. NotificationLog is written to MongoDB and
is unreadable through the application.

- NotificationController: list (paginated, filter by type/status/recipient/date),
  get by id, stats
- Operator-triggered retry for a specific failed notification
- @KafkaListener for payment-completed (FR-063)
- frontend: notification list, detail, stats pages

### Phase 6 — Store reporting (Gap 6 + 7 + 8 + 9) — MEDIUM

- FR-032 ledger export CSV and PDF
- FR-064 days-of-stock: 7-day rolling average consumption, Days_Left on store
  dashboard and stock view, recalculated daily
- FR-069 consolidated stock toggle: add the untransferred/locked-quantity flag that
  FR-067 implies but never got built, then the Include Work-in-Store parameter on
  stock view. Not on Day Book.
- FR-020 supplier negotiated unit price: supplier_items is a bare join table. Promote
  it to an entity with a unit price. Surface the reference rate at PO line creation.

### Phase 7 — Dashboards and cleanup (Gap 4 + 10 + 11 + 19) — MEDIUM/LOW

- CanteenDashboardController + service. Mirror StoreDashboardService.
- KitchenDashboardController + service.
- Recipe item deactivate in kitchen-service.
- User-scoped audit endpoint, or a documented userId filter on GET /api/audit.
- Correct backend/CLAUDE.md: account-service is listed as "Not built". It is built,
  with bills, payments and vendor ledger.

## Start

Execute Phase 1 discovery only. Report the concrete gap between the phase spec and
the current code — files that exist, files that must be created, schema impact,
Kafka topic impact, frontend surface. Then stop.
```

---

## Notes on using this

- Run it from `fomp/` root, not from `backend/` or `frontend/` — Phase 1 touches both repos.
- Phases 1–5 are ordered by business impact. Phases 6–7 can be reordered freely.
- Phase 1 is the only phase with a genuine design decision in it (link vs generate a
  Transfer Challan on dispatch). Expect to be asked.
- Phase 3 changes producer behaviour across three services. Review the topic list
  carefully before approving.
