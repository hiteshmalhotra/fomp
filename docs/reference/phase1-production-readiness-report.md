# FOMP — Phase 1 Production Readiness Verification

**Date:** 2026-07-24
**Scope:** Full workspace — `backend/`, `frontend/`, `docs/`
**Method:** Direct codebase analysis (endpoints, contracts, routing, config, tests, docs), `/code-review` (high) bug-hunt on the store vertical, `/ui-ux-pro-max` rubric for UI/UX. No assumptions — every conclusion cited.
**Verdict basis:** Roadmap `docs/roadmap.md` defines **Phase 1 = Milestone 1 "Core Platform"**; **Milestone 3 "Production Readiness"** (Dockerfiles, CI, integration tests) is a separate, unstarted milestone.

---

## 1. Executive Summary

The **core platform is functionally complete and the code is high quality**. Backend has 8 services with ~245 endpoints, shared security (JWT + OTP + rate-limit + blacklist + RBAC), Flyway migrations, a centralized `GlobalExceptionHandler`, structured logging, Kafka audit/notification, and observability wiring. The frontend delivers a polished authentication flow, an admin dashboard, and a **complete store operations vertical** (10 screens: dashboard, stock, ledger, day book, PO list/create/detail+GRN, challan list/create/detail+8-state workflow) — server-driven tables, error/empty/loading states, accessibility floor, responsive layout, design tokens, and 40 passing E2E + 51 unit tests.

However, **this is not a production-deployable Version 1.0**. The blockers are structural, not cosmetic:

1. **No containerization or CI** — zero Dockerfiles for any service or the frontend; `docker-compose.yml` starts infrastructure only. Deployment today is `mvn spring-boot:run` × N + `vite`. (Roadmap Milestone 3 — not started.)
2. **13 of ~19 frontend routes are placeholders** — Kitchen, Canteen, Resident ordering, Account, Inventory, Reports, Audit, Settings, Profile, Notifications, and the dedicated Admin Users/Roles pages are `DashboardPlaceholder`.
3. **Backend test coverage is minimal** — 4 test files total; `kitchen`, `canteen`, `account`, `notification`, `gateway` services have **zero tests**; no integration tests exist.
4. **Security hardening gaps** — actuator endpoints public, JWT stored in `localStorage`, no refresh-token flow.

**Recommendation: NO-GO for production.** GO for **UAT/QA of the auth + admin + store scope**, which is genuinely solid.

---

## 2. Overall Production Readiness Score: **68 / 100**

## 3–10. Category Scores

| # | Category | Score | One-line basis |
|---|----------|-------|----------------|
| 3 | Backend | **78/100** | All services built, strong security & error handling; thin tests, public actuator, no refresh token |
| 4 | Frontend | **72/100** | Auth + admin + full store vertical are excellent; 13 placeholder routes, no kitchen/canteen/resident/account UI |
| 5 | Security | **74/100** | JWT/OTP/rate-limit/blacklist/RBAC solid; localStorage token, public actuator, no refresh, no CSP |
| 6 | UI/UX | **85/100** | Consistent tokens, accessible, responsive, elderly-friendly light theme; a few placeholder screens |
| 7 | Performance | **80/100** | Route code-splitting, server pagination, AbortSignal, DB indexes; minor N+1 risk, unbounded lookup lists |
| 8 | Maintainability | **85/100** | Clean feature-folder architecture, typed API layer, design tokens, docs, tests |
| 9 | Integration | **65/100** | Store fully wired end-to-end; kitchen/canteen/account/resident backends have no frontend; admin pages partial |
| 10 | Production Deployment | **35/100** | No Dockerfiles, no CI, no service compose, actuator public, no graceful-shutdown config |

---

## 11. Completed Features (✓ Implemented — with evidence)

### Backend
- **Authentication** ✓ — `AuthController` (`user-service`): `/register`, `/login`, `/logout`, `/forgot-password`, `/reset-password`, `/ping`. JWT issued by `JwtService` (`common-security`), HS256, `app.jwt.expiration`.
- **Authorization / RBAC** ✓ — `@PreAuthorize("hasAnyRole(...)")` on every controller method (verified across store's 8 controllers, admin, auth). Roles: `ROLE_ADMIN/STORE_MANAGER/KITCHEN_MANAGER/CANTEEN_MANAGER/USER` (`Role.java`).
- **JWT handling** ✓ — `JwtAuthenticationFilter` sets `UserDetails` principal; `TokenBlacklistService` (Redis) invalidates on logout; `isTokenValid` checks expiry + blacklist.
- **OTP password reset** ✓ — `OtpService` (Redis, 5-min TTL, `OTP_TTL_MIN=5`), Kafka `otp-generated` → notification-service.
- **Rate limiting** ✓ — `RateLimiterService` (Redis Lua) used in `AuthService`; namespaces `rate:login`, `rate:otp`, `rate:api` (reference graph §12).
- **Global Exception Handling** ✓ — `GlobalExceptionHandler` (`common-security`): 7 handlers (`MethodArgumentNotValid`→400, `BadCredentials`→401, `AccessDenied`→403, `IllegalArgument/State`→400/409, `DataIntegrityViolation`→409, `Exception`→500).
- **DTO/Service/Repository layering** ✓ — every service uses `*Request`/`*Response` DTOs, `@Transactional(readOnly=true)` on queries, Spring Data repositories. No entities exposed.
- **Pagination / Filtering / Sorting / Search** ✓ — `Page<T>` + `Pageable`; store search endpoints added for stock/ledger/PO/challan with null-safe filters + default sort (S1–S4).
- **Migrations** ✓ — Flyway per service (`user` V1–V2, `store` V1–V4, `kitchen`/`canteen`/`account` V1).
- **Audit logging** ✓ — `audit-service` consumes Kafka business events (2 `@KafkaListener`), 90-day TTL (reference graph §8).
- **Logging** ✓ — `logback-spring.xml` + LogstashEncoder in all 8 services; `CorrelationIdFilter` injects `X-Correlation-ID` into MDC.
- **CORS** ✓ — owned solely at api-gateway (`allowedOrigins` = `CORS_ORIGIN_1/2` env); `.cors(disable)` in all service `SecurityConfig`.
- **Environment configuration** ✓ — env placeholders `${JWT_SECRET}`, `${REDIS_*}`, `${KAFKA_BOOTSTRAP_SERVERS}`, `${EUREKA_URL}`, `${CORS_ORIGIN_*}`; `.env.example` present.
- **Health endpoints** ✓ — actuator `health,info,prometheus,metrics` exposed (config-server `application.yml:99`).

### Frontend
- **Login / Logout / Register / Forgot / Reset** ✓ — full auth flow, field-level backend error mapping, rate-limit countdown, OTP via `Input.OTP` with live countdown + resend.
- **Protected + role-based routes** ✓ — `PrivateRoute` + `RoleRoute` + `GuestRoute`; auth-aware root redirect; 404 page.
- **Admin Dashboard** ✓ — real KPI cards (`/api/admin/users/count`), server-driven user table (search/filter/pagination), create/edit-role/delete/toggle with optimistic update.
- **Store vertical (10 screens)** ✓ — Dashboard, Stock View, Ledger, Day Book, PO List/Create/Detail+GRN, Challan List/Create/Detail+workflow. All server-driven, CSV export, error/empty/loading states.
- **State management** ✓ — Zustand (auth with dual localStorage/sessionStorage, store-location, preferences) + React Query (queries, mutations, optimistic, AbortSignal).
- **Error boundaries** ✓ — `ErrorBoundary` wraps app; router `errorElement`.
- **Reusable components** ✓ — `StatCard`, `Logo`, `PasswordStrengthIndicator`, `LineQuantityModal`, `DispatchModal`, `LocationSelect`, `WidgetCard`.
- **Responsive + a11y + tokens** ✓ — `@media` breakpoints, sidebar→Drawer <992px, `aria-label`s, skip link, focus-on-route-change, `role="alert"` errors, design-token CSS variables, larger-text preference.
- **Toasts** ✓ — antd `App.useApp()` message/modal everywhere.

---

## 12. Partially Completed Features (⚠)

| Feature | Status | Evidence |
|---|---|---|
| **Admin User/Role management screens** | ⚠ | CRUD works *inside* the dashboard table, but dedicated routes `/admin/users` and `/admin/roles` render `DashboardPlaceholder` (`router/index.tsx`). |
| **Health checks** | ⚠ | Actuator exposed, but `management` endpoints are **public** (reference graph Known Issue #4) and there's no per-service liveness/readiness split or `docker-compose` healthcheck for services. |
| **Frontend↔backend integration** | ⚠ | Store vertical fully wired; `admin.api.ts` consumes 6 admin endpoints; **kitchen/canteen/account/notification/audit backends have no frontend consumer**. |
| **Observability** | ⚠ | `docker-compose.monitoring.yml` + Zipkin/Prometheus wiring exist, but no dashboards/alerts committed; monitoring is "ready" not "configured". |
| **Session continuity** | ⚠ | JWT expiry handled (startup/rehydrate/interceptor + 2-min warning modal) but there is **no refresh-token flow** — expiry forces full re-login. |

---

## 13. Missing Features (✗)

| Feature | Why it matters | Where it belongs | Priority |
|---|---|---|---|
| **Dockerfiles (all services + frontend)** | Cannot deploy to any container platform; `docker-compose.yml` starts infra only. | `backend/{service}/Dockerfile`, `frontend/Dockerfile`, `docker-compose` service override | **Critical** |
| **CI pipeline** | No automated `mvn test` / `npm run build` gate; regressions ship silently. | `.github/workflows/` | **Critical** |
| **Refresh-token flow** | Users hard-logged-out on JWT expiry mid-task; no silent renewal. | `user-service` AuthController + `common-security` JwtService; frontend `client.ts` | High |
| **Integration tests** | Zero cross-layer tests; critical flows (auth, GRN, dispatch) unverified end-to-end on the backend. | `{service}/src/test` (`@SpringBootTest`) | High |
| **Backend tests for kitchen/canteen/account/notification/gateway** | 4 of 8 services have **no tests at all**. | respective `src/test` | High |
| **Kitchen / Canteen / Resident-ordering / Account frontend** | Backends (kitchen 56 eps, canteen 45 eps, account 17 eps) have **no UI** — core personas (Kitchen Mgr, Canteen Mgr, Resident, Account Mgr) cannot use the app. | `frontend/src/pages/{kitchen,canteen,account}` | High (product scope) |
| **Inventory / Reports / Audit / Settings / Profile / Notifications screens** | Nav links resolve to placeholders. | `frontend/src/pages/*` | Medium |
| **Graceful shutdown config** | In-flight requests dropped on redeploy. | `application.yml` `server.shutdown=graceful` | Medium |
| **Content-Security-Policy / security headers** | XSS blast-radius unmitigated at edge. | api-gateway / serving layer | Medium |

---

## 14. Bugs Found (`/code-review` high — store vertical)

No crash-level or data-corruption bugs were confirmed in the built code (consistent with 40 passing E2E + 51 unit + 16 backend tests). The following are **real, low/medium-severity correctness/consistency findings**:

| # | File | Finding | Severity |
|---|---|---|---|
| B1 | `frontend/src/pages/store/dashboard/hooks/useStoreDashboard.ts` | Recent-PO/Recent-Challan feeds are **global** (`getRecentPOs`/`getRecentChallans` take no location), while the KPI cards and low-stock are location-scoped — the dashboard mixes global and location-scoped data for the same selected location. | Low |
| B2 | `frontend/src/pages/store/challan/hooks/useChallans.ts` | Outgoing/Incoming tabs key off the persisted store-location which defaults to Central Store; a manager of a non-central location sees Central's challans until they switch the selector. "Managed locations per manager" is not modeled backend-side. | Low |
| B3 | `frontend/src/api/store.api.ts` `getStockByLocation` | Create-Challan available-qty lookup fetches the **unbounded** `/stock/location/{id}` list; large locations return every stock row for a dropdown hint. | Low |
| B4 | Challan/PO transitions | No optimistic-concurrency token; two managers advancing the same challan/PO race. Backend rejects the second with 400 (invalid transition) and the UI surfaces it, so no corruption — but the UX is a raw error. | Medium |
| B5 | `store-service` search queries (e.g. `StockRepository.searchStock`, `PurchaseOrderService.toResponse`) | `JOIN` without `JOIN FETCH` on paginated searches can trigger N+1 when mapping line items/category per row. Small at current scale; watch under load. | Medium |

---

## 15. High Priority Issues

1. **No Dockerfiles / no deployable artifact** — blocks any production deployment. *(Critical)*
2. **No CI** — no automated quality gate. *(Critical)*
3. **Backend test coverage minimal** — 4 files; 4 services untested; no integration tests. *(High)*
4. **Actuator endpoints public** — information disclosure / recon surface (reference graph Known Issue #4). *(High)*
5. **No refresh-token flow** — session UX + security tradeoff. *(High)*
6. **Core personas have no UI** — Kitchen/Canteen/Resident/Account. *(High, product-scope)*

## 16. Medium Priority Issues

1. Dedicated Admin Users/Roles pages are placeholders (CRUD only via dashboard table).
2. JWT in `localStorage` (XSS-stealable; mitigated by blacklist + short expiry — documented).
3. No CSP / security headers at the gateway.
4. No graceful-shutdown configuration.
5. N+1 risk on paginated search mappers (B5).
6. Observability wired but no committed dashboards/alerts.
7. Concurrency races surface as raw 400s (B4).

## 17. Low Priority Improvements

1. Dashboard feed/KPI location-scope inconsistency (B1).
2. Challan tab default-location UX (B2).
3. Unbounded stock lookup for the create form (B3).
4. `frontend/README.md` still the Vite template (298 lines, not project-specific).
5. Personas in `CLAUDE.md` (SuperAdmin, Resident) don't match the implemented role enum.

---

## 18. Technical Debt

- **Test debt** — the single largest gap; backend is ~5% covered by file count, no integration layer.
- **Placeholder debt** — 13 routes must be built or removed before the nav reflects real capability.
- **Deployment debt** — entire Milestone 3 (Dockerfiles, CI, health split, graceful shutdown) outstanding.
- **Spec drift** — `CMS_Doc06` API paths are stale vs code (documented in the reference graph "API path truth" section); backend Store Production module (V3/V4) built but was marked PLANNED.
- **Auth debt** — refresh-token + httpOnly cookie migration deferred (documented in `docs/frontend-production-audit.md`).

---

## 19. Risks Before Production

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Cannot deploy (no containers/CI) | Certain | Blocker | Milestone 3: Dockerfiles + compose override + CI |
| Regression ships undetected (no CI, thin tests) | High | High | Add CI gate + integration tests for auth/GRN/dispatch |
| Actuator recon / info leak in prod | Medium | Medium | Segregate management port, secure actuator |
| Session expiry frustrates users (no refresh) | High | Low-Med | Implement refresh token |
| Users beyond Admin/Store can't work (no UI) | Certain (if in scope) | High | Build kitchen/canteen/resident/account UI |
| XSS → token theft | Low | High | CSP + move token to httpOnly refresh cookie |

---

## 20. Recommendations

**Before any production release (Critical):**
1. Add Dockerfiles for all 8 backend services + frontend; `docker-compose` service override (Milestone 3).
2. Stand up CI: `mvn test` + `npm run build && npm test && npx playwright test`.
3. Secure/segregate actuator; add liveness/readiness + graceful shutdown.

**Before UAT of full product (High):**
4. Build the missing role UIs (kitchen, canteen, resident ordering, account) or explicitly de-scope them from V1 and remove their nav entries.
5. Add backend integration tests for auth, PO GRN, challan dispatch/receive.
6. Implement refresh-token flow.

**Hardening (Medium):**
7. CSP/security headers at gateway; plan httpOnly refresh-cookie migration.
8. Add `JOIN FETCH` to paginated search mappers; monitor N+1.
9. Replace `frontend/README.md` with project docs; reconcile personas vs roles.

---

## 21. Final Go / No-Go Decision

**NO-GO for production deployment of Version 1.0.**

**GO for QA/UAT of the delivered scope** (authentication + admin dashboard + full store operations vertical), which is production-*quality* code but not production-*deployable* as a whole product.

**Evidence for NO-GO:**
- Zero Dockerfiles (`find backend frontend -name Dockerfile` → empty); `docker-compose.yml` defines only `postgres/mongodb/redis/kafka` — no service containers.
- No `.github/workflows/` CI.
- 13 frontend routes are `DashboardPlaceholder` (`router/index.tsx`).
- 4 backend test files total; `kitchen/canteen/account/notification/gateway` untested.
- Roadmap itself lists "Production Readiness" (Dockerfiles, CI, integration tests, health checks) as **Milestone 3 — not started**.
- Kitchen/Canteen/Account/Resident backends (118 endpoints combined) have **no frontend consumer**.

---

## Final Checklist

- ☑ **Phase 1 Complete** — *as scoped (Milestone 1 core platform + auth + admin + store vertical): substantially complete.* ⚠ *as a whole product: no (kitchen/canteen/resident/account UI absent).*
- ☐ **Ready for Production** — No (no containers/CI, public actuator, thin tests).
- ☑ **Ready for UAT** — Yes, for the auth + admin + store scope.
- ☑ **Ready for QA** — Yes, for the built scope (40 E2E + 51 unit + 16 backend tests green).
- ☐ **Ready for Deployment** — No (Milestone 3 outstanding).

---

## Conclusion

**"NO – Phase 1 is NOT production ready."**

The core platform and the store operations vertical are well-architected, tested, and production-quality *code*. But Version 1.0 cannot be released to production because it has **no deployable artifact (no Dockerfiles/CI), minimal backend test coverage, public actuator endpoints, and no UI for four of six personas**. These are the exact items the project roadmap assigns to the still-unstarted **Milestone 3 (Production Readiness)** and **Milestone 2 (Account/Resident flows)** — confirming, from the project's own plan, that production readiness is not yet reached.
