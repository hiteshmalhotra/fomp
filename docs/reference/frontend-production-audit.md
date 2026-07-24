# FOMP Frontend — Production Readiness Audit

**Date:** 2026-07-23
**Scope:** `frontend/` — React 18 + TypeScript + Vite 8 + Ant Design 5 + Zustand + React Query
**Reviewed as:** Staff Frontend Engineer · UX Designer · Accessibility Expert · Technical Architect
**Method:** Full source read (all 90 files), build + lint verification, WCAG/HIG/Material rubric (ui-ux-pro-max §1–§10)

---

## Executive Summary

The frontend has a **solid architectural skeleton** — clean feature-folder structure, typed API layer, React Query with optimistic updates, role-driven menu config, Zod validation, and a well-executed auth flow. The auth pages are the strongest surface in the app.

However, it is **not production ready**. The blockers fall into five clusters:

1. **Fake data presented as real** — stat cards, login activity, recent activities are mocks; "System Health" pings `http://localhost:8080` five times and labels the same response as five different services.
2. **Zero responsiveness** — not a single `@media` query exists. The fixed 240px sidebar + 32px padding layout is unusable below ~1024px.
3. **Zero accessibility work** — no ARIA attributes anywhere, icon-only buttons without labels, emoji used as icons, a white-on-white text bug, no skip link, no route announcements.
4. **No failure containment** — no ErrorBoundary, no router `errorElement`, no query error states. Any render error or failed fetch produces a white screen or a silently empty table.
5. **Quality gates failing** — `npm run lint` fails with 10 errors (including a genuine React rules-of-hooks violation), zero tests exist despite Vitest being installed, and the bundle is a single 1.75 MB chunk.

Roughly **2 of 19 routes are real** (login flow + admin dashboard); 17 are placeholders. Even the built screens contain non-functional controls (global search, role/status filters, notification badge, "View All" links).

---

## Overall Score

| Category               | Score  | Verdict |
|------------------------|--------|---------|
| UI Design              | 6/10   | Clean new palette, but legacy theme leftovers, emoji icons, one visible rendering bug |
| UX                     | 5.5/10 | Auth flow good; dashboard has dead controls, broken pagination, OTP paste unsupported |
| Accessibility          | 3.5/10 | No ARIA, no responsive text handling, small fonts, contrast issues |
| Code Quality           | 6.5/10 | Good structure and patterns, but dead code, duplication, `any` abuse, lint failures |
| Production Readiness   | 4/10   | Mock data, hardcoded localhost, no error boundary, no tests |
| Performance            | 5/10   | 1.75 MB single chunk, no code splitting, no lazy routes |
| Enterprise Readiness   | 5/10   | Scalable menu/role config; no design tokens, no tests, no i18n foundation |
| **Overall**            | **5/10** | **Not production ready — Phase 1 items are blocking** |

---

## Strengths

- **Feature-folder architecture** — `pages/{domain}/{feature}/{components,hooks,validation}` is consistent and scales well.
- **Auth flow engineering** — startup token-expiry guard in `main.tsx`, rehydration guard in `auth.store.ts`, JWT decode without extra profile fetch, rate-limit countdown on login, field-level backend error mapping (409 → email field, 401 → password field).
- **React Query usage** — `useToggleUserStatus` implements a textbook optimistic update with rollback (`onMutate`/`onError`/`onSettled`).
- **Role-driven menu system** — `menuConfig.ts` + pure `menuUtils.ts` (recursive role filter, deepest-match selection, open-key derivation) is genuinely extensible.
- **Layered route protection** — `PrivateRoute` + `RoleRoute` + per-role home routing, mirroring backend `@PreAuthorize`.
- **Validation UX** — visible labels (never placeholder-only), errors below fields, Zod schemas, password strength indicator with live checklist, confirm-before-delete modal.
- **Consistent loading states** — skeletons for stat cards, `Card loading` for panels, button `loading` on every submit.

---

## Weaknesses

- 17 of 19 protected routes are `DashboardPlaceholder`; the shell suggests far more product than exists.
- Two design systems coexist: the new blue/slate palette (`#1e40af`) and a legacy teal/dark palette (`#1A7A6E`, `#0D1B2A`, `#5A7A84`) that still leaks into ~10 places.
- Multiple decorative-only controls shipped as if functional.
- Significant dead code: unused schemas, unused hooks, unused mocks, unused store, duplicated types.
- All styling values are hardcoded hex — no CSS variables / token layer despite an `antd.theme.ts` existing.

---

## High Priority Issues (blocking)

| # | Issue | Location | Detail |
|---|-------|----------|--------|
| H1 | **Mock data rendered as production data** | `useAdminDashboard.ts:14-21,34-40`, `data/mockDashboardData.ts` | Stat cards ("1,245 users"), login activity chart, and recent activities are hardcoded mocks behind fake 300ms delays. An admin would make decisions on fabricated numbers. |
| H2 | **Hardcoded localhost + fabricated service health** | `api/health.api.ts:5-13` | `HEALTH_ENDPOINT = 'http://localhost:8080/actuator/health'` — breaks in any deployed environment (and is a mixed-content error under HTTPS). All 5 "services" hit the *same* URL, so the panel shows 5 copies of gateway health labeled as different services. |
| H3 | **Rules-of-hooks violation** | `ResetPasswordPage.tsx:44,72` | `useWatch` for `otp` is called *after* the `if (!hasValidState) return null` early return. Hook order changes between renders — undefined behavior / crash risk. Lint confirms. |
| H4 | **`npm run lint` fails — 10 errors** | 9 files | 7× `no-explicit-any` in error handlers/store, 2× setState-in-effect (`AppSidebar.tsx:39`, `EditRoleDrawer.tsx:23`), 1× rules-of-hooks. Violates the project's own Definition of Done. |
| H5 | **No ErrorBoundary / router errorElement** | `App.tsx`, `router/index.tsx` | Any render exception = permanent white screen. `createBrowserRouter` has zero `errorElement` entries. |
| H6 | **Zero responsiveness** | all CSS modules | No `@media` query in the codebase. `DashboardLayout` hardcodes `marginLeft: 240/64`; sidebar is `position: fixed` with no mobile drawer; header search is fixed 288px; table has no `scroll={{ x }}`. Unusable on tablet/phone. |
| H7 | **Broken table pagination + no-op filters** | `UserManagementTable.tsx:49-53,127-138`, `useAdminDashboard.ts:26` | Fetches only server page 0 (size 10), then client-paginates those 10 rows at `pageSize: 7` — with >10 users, the table silently shows a subset while looking complete. Role and Status `Select`s have **no onChange** — they do nothing. Search filters only the 10 fetched rows. |
| H8 | **No query error states anywhere** | dashboard hooks/components | Failed `getUsers` → empty table, no message, no retry. `ViewUserModal` renders `null` on error. Violates error-recovery (§8). |
| H9 | **White-on-white text bug** | `ResetPasswordPage.module.css` `.emailBannerValue { color: #ffffff }` | The email address in the "Code sent to" banner is white text on a white card — invisible. Leftover from the old dark theme. |
| H10 | **1.75 MB single JS chunk (539 KB gzip)** | `router/index.tsx` (all static imports), build output | No `React.lazy`, no route splitting. Recharts + all antd icons + all pages ship to the login screen. |
| H11 | **Global 403 redirect hijacks navigation** | `api/client.ts:46-52` | Any background query returning 403 does a full-page `window.location.href = '/unauthorized'` — destroys SPA state and can bounce a user out of a valid screen because one widget lacked permission. 401 path has the same hard-reload issue (acceptable for logout, but should use router navigation + state preservation). |
| H12 | **Authenticated users can sit on /login** | `router/index.tsx:192-193`, `LoginPage` | `/` and `*` always redirect to `/login`; the login page never checks `isAuthenticated`. A logged-in user visiting `/` sees the login form. Also: **no 404 page** — every unknown URL silently becomes /login. |
| H13 | **Breadcrumb links navigate to non-routes** | `AppBreadcrumb.tsx` | Intermediate crumbs (e.g. `/store/challan`) link to paths with no route definition → caught by `*` → redirected to `/login` while authenticated. Navigation self-destructs. |

---

## Medium Priority Issues

| # | Issue | Location | Detail |
|---|-------|----------|--------|
| M1 | Duplicate + conflicting register schemas | `useRegister.ts:15-43` vs `validation/register.schema.ts` | The hook defines its own inline schema (no special-char rule); the file version requires a special char and is **unused**. The strength indicator shows 4 rules including special char → user sees "Strong" requirements that the form doesn't enforce. `login.schema.ts` is likewise unused (inline duplicate in `useLogin`). |
| M2 | Static `message`/`Modal` outside App context | `useRegister.ts:6`, `useCreateUser.ts:2`, `UserManagementTable.tsx:16,37` | antd v5: static `message.error` and `Modal.confirm` don't inherit `ConfigProvider` theme or `App` context (console warning, unthemed modals). Other hooks correctly use `App.useApp()` — inconsistent. |
| M3 | OTP input: no paste, no numeric keyboard, no autofill | `ResetPasswordPage.tsx:47-70` | Pasting a 6-digit code fills one box. Missing `inputMode="numeric"`, `autocomplete="one-time-code"`, and paste-splitting. This is the highest-friction moment of the reset flow. |
| M4 | OTP expiry timer is fake | `ResetPasswordPage.tsx:28,154-158` | "Code expires in 5:00" is static text — it never counts down. "Resend" navigates back to /forgot-password instead of resending. |
| M5 | `rememberMe` collected, never used | `useLogin.ts`, `auth.store.ts` | Token is persisted to localStorage regardless. Either wire it (session vs local storage) or remove the checkbox. |
| M6 | Dead code | `useRateLimit.ts` (unused), `ui.store.ts` (unused — `DashboardLayout` uses local `useState`), `mockUsers`, `mockServiceHealth`, `LoginResponse`, `UserRow`, duplicate `ApiResponse`/`ApiError` in `auth.types.ts` + `common.types.ts`, `permissions.ts` (route lists don't match actual routes), `format.ts` (unused — table uses raw `toLocaleString()`) | Confuses the source of truth. `permissions.ts` is dangerous: a second, divergent authorization map. |
| M7 | Decorative controls shipped as real | `AppHeader.tsx:66-88`, `SystemHealthPanel`, `RecentActivitiesPanel` | Header search has no handler ("Search anything…"), notification `Badge count={8}` is hardcoded, Help button does nothing, "View all services →" and "View All" are dead `<Link>`s with no href. |
| M8 | Legacy dark-theme leftovers | `index.css` (body `#0d1b2a` + white text → dark flash before app paints; focus ring `#1a7a6e`), `UnauthorizedPage` (dark navy full-screen, off-brand), `EyeTwoTone twoToneColor="#1A7A6E"` (4 places), `RegisterPage.module.css .checkboxLabel #8ab0ad` (dead), `helperText/expiryText #5a7a84` | Two design languages visible to users in one flow. |
| M9 | Token in localStorage | `auth.store.ts` (zustand persist) | XSS ⇒ token theft. Backend has Redis blacklist + short expiry which mitigates; long-term move to httpOnly refresh cookie + in-memory access token. At minimum document the accepted risk. |
| M10 | Inconsistent API unwrapping | `admin.api.ts:33-36` | `deleteUser` returns the raw envelope (`r.data`) while every other method returns `r.data.data`. `auth.api.ts` has a transitional `unwrap()` handling two response shapes — remove once the backend envelope is final. |
| M11 | No per-route document titles | all pages | `<title>` stays "fomp-frontend" (also the wrong product name) on every route — bad for tabs, history, screen readers, analytics. |
| M12 | Queries ignore AbortSignal | all `useQuery` fns | `queryFn` doesn't forward React Query's `signal` to axios — switching pages doesn't cancel in-flight requests. |
| M13 | `autoComplete="off"` on auth `<Form>`s | Login/Register/Forgot/Reset pages | Fights password managers (§8 autofill-support). Field-level `autoComplete` is correct; remove the form-level `off`. |
| M14 | Build artifacts committed | `frontend/` root | `vite.config.js`, `vite.config.d.ts`, `tsconfig.tsbuildinfo`, `tsconfig.node.tsbuildinfo`, `dist/` present in working tree — should be gitignored. |
| M15 | `console.error` in production path | `api/client.ts:61` | Correlation-ID logging is a good idea, but gate it by env and surface it in the error UI (users can't relay a console line to support). No monitoring/Sentry hook exists. |

---

## Low Priority Improvements

- `EditRoleDrawer` mirrors props into state via `useEffect` (lint flagged); no `destroyOnClose`, no form-level validation; width 360 vs CreateUserDrawer 440.
- `Drawer destroyOnClose` is deprecated in current antd 5 (→ `destroyOnHidden`).
- Sidebar bottom user-card duplicates the header user block — redundant chrome.
- `Last Login` column uses `new Date().toLocaleString()` while `format.ts` (dayjs) exists — inconsistent date formatting; use tabular numerals for data columns.
- `Card bordered` prop is deprecated (antd 5 → `variant`).
- Table: no column sorting, no `aria-sort`, no empty-state customization (default "No data" only), fixed `pageSize: 7` (odd number, not user-adjustable).
- `StatCard` `ICON_MAP`/`iconBg` couple data to presentation — mock data dictates colors.
- `menuUtils.buildMenuForRole` return typed as `MenuItemProps[]` then cast again at the call site — should be `MenuProps['items']` directly.
- Auth footer links (Privacy Policy, Terms, Security) are `<Link>` with no href — dead.
- Copyright hardcoded "© 2026"; `APP_VERSION` hardcoded rather than injected from `package.json`.
- QueryClient: no global `onError`/mutation defaults — every hook re-implements toast-on-error.
- No `prefers-reduced-motion` handling (low impact — animations are minimal).
- No prettier script wired (`prettier` installed, no `format` script); no `test` script despite vitest + testing-library installed.

---

## Security Concerns

1. **JWT in localStorage** (M9) — persistent XSS-stealable credential. Mitigations present: backend blacklist, expiry checks at startup/rehydrate/request. Roadmap: httpOnly refresh cookie.
2. **No Content-Security-Policy / security headers** — `index.html` has none; must be set at the serving layer (gateway/CDN) and documented.
3. **Client-only role gating** — `RoleRoute` relies on an unverified decoded JWT. Fine as UX (backend enforces `@PreAuthorize`), but `permissions.ts` creates a second divergent permission map that could mask backend mismatches — delete or generate from one source.
4. **Open self-registration** to an internal ops platform (`/register` public, backend grants ROLE_USER). Confirm this is intended for a care-home internal tool; typically registration is admin-invite only.
5. **Error message passthrough** — `message.error(err?.response?.data?.message)` renders backend strings verbatim; harmless with your own gateway, but a compromised/misconfigured upstream could inject misleading text. Consider a whitelist of known error codes.
6. **`window.location.href` redirects** on 401/403 — full reloads; ensure no open-redirect style concatenation ever gets added here (currently static, OK).

---

## Accessibility Findings (WCAG 2.1 AA)

| Check | Status | Detail |
|-------|--------|--------|
| ARIA labels on icon-only buttons | ❌ | Collapse toggle, bell, help, eye/edit/delete row actions, status Switch — zero `aria-label`s in the codebase. Screen reader hears "button" ×6 per table row region. |
| Emoji as icons | ❌ | 🍽 logo (3 places), activity icons 👤🛡️🔑⚙️ (`dashboard.constants.ts`) — unreadable/announced literally by screen readers; violates no-emoji-icons. |
| Contrast | ⚠️ | White-on-white email banner (H9); `.roleTag` 10px `#64748b`; 12px trend/expiry text; `#94a3b8` placeholder on `#f1f5f9` search ≈ 2.4:1. Primary text (#1e293b on white) is fine. |
| Focus visibility | ⚠️ | Global `*:focus-visible` override exists (good instinct) but uses legacy teal `#1a7a6e` that fails 3:1 against the blue-tinted selected states; conflicts with antd's own focus styles. |
| Keyboard navigation | ⚠️ | antd primitives are keyboard-capable, but: OTP boxes trap logic on keydown only, header user dropdown trigger is a `<div>` (not focusable via tab in some antd configs), dead `<Link>`s with no href are unfocusable. |
| Skip link | ❌ | None. Sidebar (up to 4-level nesting) must be tabbed through on every page. |
| Route change announcement / focus | ❌ | No focus management or `document.title` change on navigation — SPA route changes are silent to screen readers. |
| Form labels | ✅ | All inputs have visible labels via `Form.Item`; errors render below fields with `help`. |
| `aria-live` for async feedback | ⚠️ | antd `message` uses aria-live internally (OK); inline field errors set via `setError` are not announced (`role="alert"` missing on help text — antd limitation, needs verification). |
| Charts | ❌ | Recharts line chart has no text alternative, no table fallback, no `aria-label` summary. |
| Heading hierarchy | ⚠️ | Dashboard has no `h1`/page heading at all — jumps straight to `h5` card titles. |
| Touch targets | ⚠️ | Row action buttons (`size="small"`, `Space size={4}`) and small Switch are below 44px with <8px gaps. |
| Zoom/viewport | ✅ | Viewport meta correct, zoom not disabled. |

---

## UX Findings

**Good:** role-based landing routes; field-level backend error mapping; rate-limit countdown replacing the button label; optimistic status toggle; delete confirmation naming the user; drawer-based create/edit keeps table context; breadcrumbs + collapsible nav with correct open/selected state on deep links.

**Broken flows:**
- Table pagination shows a fraction of users with no indication (H7).
- Filters and global search are placebo controls (H7, M7).
- Breadcrumb intermediate crumbs log you out to /login (H13).
- Unknown URL → /login even when authenticated; no 404 (H12).
- OTP: can't paste, timer doesn't tick, resend restarts the whole flow (M3, M4).
- Reset-password state lives in `location.state` — a page refresh on /reset-password ejects to /forgot-password, losing the emailed code's context.
- No session-expiry warning despite `getTokenRemainingSeconds` existing — user is hard-redirected to /login mid-task when the token dies.
- `DashboardPlaceholder` uses `status="success"` (green check) + a red Logout button as the only action for 17 routes — a "coming soon" state shouldn't celebrate, and logout isn't the natural next step.
- Deleting a user: no undo (soft-delete/undo toast is the safer enterprise pattern for destructive bulk-capable actions).

---

## UI Findings

- **Palette split-brain:** new blue/slate system (`antd.theme.ts`, auth CSS) vs legacy teal/dark remnants (M8). The login eye icon is teal inside a blue-themed form.
- **Body background is dark navy** while every screen is light — visible dark flash on load and behind overscroll (`index.css`).
- **Emoji logo** 🍽 renders differently per OS; not a brand asset (also in the browser tab as… nothing — title is "fomp-frontend").
- **Hardcoded hex everywhere** — 40+ inline hex values across TSX/CSS; `antd.theme.ts` tokens exist but components bypass them (`style={{ color: '#5A7A84' }}` etc.). No CSS variables.
- **`!important` saturation** — auth and layout CSS fight antd specificity with `!important` on nearly every rule; brittle under upgrades. Prefer theme tokens/component tokens.
- **Typography:** `fontSizeHeading3: 14` makes `h3` smaller than body-large — broken type scale; dashboard lacks a page title; 10–12px text used for meaningful data (role tag, trends, timestamps).
- **Spacing is ad-hoc:** mix of 4/6/8/10/12/14/16/20/24/32/40/48 with inline `style={{ marginBottom: 20 }}` sprinkled through forms — no spacing scale.
- **Header height 80px vs sidebar logo block 88px** — 8px misalignment at the top seam.
- **Empty states:** none designed — empty table/chart/panels fall through to antd defaults or blank divs.

---

## Performance Findings

| Metric | Current | Target |
|--------|---------|--------|
| JS bundle | 1,753 KB (539 KB gzip), 1 chunk | < 200 KB gzip initial via route splitting |
| CSS | 16 KB | fine |
| Code splitting | none — all 19 routes static imports | `React.lazy` per route group; recharts async |
| Build time | 450 ms (Vite 8 / Rolldown) | fine |

- Login page downloads the entire admin dashboard, recharts, and all antd icon chunks before first paint.
- Recharts (~100 KB gzip) is imported statically for one chart used on one route.
- Artificial 300 ms `setTimeout` delays in mock queries add fake latency (H1).
- No memoization issues of note at current scale (lists are small); `buildMenuForRole`/`findSelectedKeys` run every sidebar render — trivial now, memoize when menu grows.
- `staleTime: 5 min` + `refetchOnWindowFocus: false` is reasonable; health check re-polls only on mount — consider `refetchInterval` for a health panel.
- No image assets yet (favicon only) — no image optimization concerns.
- Missing `font-display` strategy: Inter is referenced in the token font stack but never loaded — the app silently falls back to system-ui (either load Inter properly or remove it).

---

## Suggested Refactoring

1. **Single API error type** — define `ApiClientError` (status, code, message, correlationId, retryAfter) normalized in the axios interceptor; kill all 7 `err: any` handlers with one typed helper `getApiError(err)`.
2. **One schema per form** — delete inline schemas in `useLogin`/`useRegister`; import from `validation/`. Align password rules with `PasswordStrengthIndicator` (single RULES source consumed by both).
3. **Server-driven table state** — lift `page/size/search/role/status` into `GetUsersParams` state, pass to `useQuery` key, wire antd Table `pagination.total = totalElements` + `onChange`. Debounce search 300 ms.
4. **Route module splitting** — `React.lazy` + `Suspense` per section (auth eager, admin/store/kitchen/canteen lazy); add `errorElement` and a `NotFoundPage`; add `GuestRoute` (redirect authenticated users off /login).
5. **Design tokens** — move all hex into `antd.theme.ts` tokens + a small CSS-variable sheet; delete legacy teal values; fix body background; replace emoji with an SVG logo component.
6. **Centralize feedback** — QueryClient global `onError` (toast + correlation ID), per-hook overrides only where field-mapping is needed; use `App.useApp()` everywhere, delete static `message`/`Modal.confirm` usage.
7. **Health API** — accept base URL from env (`VITE_API_BASE_URL`), call a real per-service aggregate endpoint (gateway should expose one); remove the 5×same-URL sham.
8. **Delete dead code** — `useRateLimit` (or adopt it in `useLogin` — it's the better implementation), `ui.store.ts` (or adopt it in `DashboardLayout`), `permissions.ts`, mock arrays that are unused, duplicated types (`ApiResponse` ×2, `UserRow`, `LoginResponse`).
9. **AbortSignal passthrough** — `queryFn: ({ signal }) => adminApi.getUsers(params, signal)`.
10. **Auth hardening path** — document localStorage risk now; plan refresh-token + in-memory access token once backend supports it; wire `rememberMe` or remove it.

---

## Recommended Component Improvements

| Component | Improvement |
|-----------|-------------|
| `UserManagementTable` | Server pagination/filter/sort; `aria-label`s + tooltips on row actions; ≥32px targets with 8px gaps; empty state with "Add User" CTA; error state with retry; `scroll={{ x: 800 }}`; use `formatDateTime` |
| `AppHeader` | Remove or implement search (Cmd+K palette is the enterprise pattern); real notification count from API; make user dropdown trigger a `<button>`; `aria-label` bell/help/collapse |
| `AppSidebar` | Mobile: switch to `Drawer` below 992px (antd `breakpoint` prop); SVG logo; derive `openKeys` without setState-in-effect (derive from pathname, keep user overrides in state) |
| `AppBreadcrumb` | Only link crumbs that resolve to real routes (route handles or a route-registry check) |
| `ResetPasswordPage` | Real countdown from `useRateLimit`-style hook; paste-splitting OTP (or antd `Input.OTP`, available in antd ≥5.16 — replaces the entire hand-rolled block); `inputMode="numeric"`, `autocomplete="one-time-code"`; move `useWatch` above the early return; resend button that calls forgot-password API in place |
| `PasswordStrengthIndicator` | Export its RULES for schema reuse; add `role="status"` + `aria-live="polite"` on the strength label |
| `StatCard` | Trend direction must not rely on color alone (already has arrows — good; increase to 12px+ and add sr-only text); accept semantic variant instead of raw `iconBg` hex |
| `LoginActivityChart` | Empty/error states; `aria-label` summary; lazy-load recharts; axis tick styling meets 3:1 |
| `SystemHealthPanel` | Real data (H2); status dot + text already paired (good); make "View all services" a real route or remove |
| `ViewUserModal` | Error + retry state; `Descriptions` is fine otherwise |
| `EditRoleDrawer` | `key={user?.id}` remount instead of effect-sync; validate role selected; explain what the role change does |
| `DashboardPlaceholder` | Neutral "in development" state (info icon, ETA if known, link back to user's dashboard); remove Logout as primary action |
| `UnauthorizedPage` | Re-skin to light theme; keep Go-to-Dashboard primary, Logout secondary |

---

## Production Readiness Checklist

| Item | Status |
|------|--------|
| `npm run build` passes | ✅ (450 ms, warnings on chunk size) |
| `npm run lint` passes | ❌ 10 errors |
| Tests exist and pass | ❌ zero tests (vitest installed, no script wired) |
| No mock data in shipped screens | ❌ H1 |
| No hardcoded environment URLs | ❌ H2 |
| Error boundaries / route error elements | ❌ H5 |
| Query error + empty states | ❌ H8 |
| 404 page / guest-route guard | ❌ H12 |
| Responsive ≥375px | ❌ H6 |
| Code splitting / initial bundle < 200 KB gz | ❌ H10 |
| ARIA labels on icon-only controls | ❌ |
| WCAG AA contrast | ❌ (several failures incl. invisible text) |
| Per-route document titles | ❌ |
| Security headers / CSP documented | ❌ |
| Monitoring/error reporting hook | ❌ |
| `.env.example` for frontend env vars | ❌ (no `frontend/.env.example`) |
| Build artifacts gitignored | ❌ M14 |
| Auth flow (login/register/forgot/reset/logout) | ✅ functionally complete |
| Route protection (auth + role) | ✅ |
| Token expiry handling (startup/rehydrate/request) | ✅ |

---

## Prioritized Roadmap

### Phase 1 — Critical before production
1. Fix rules-of-hooks violation in `ResetPasswordPage` (H3) and the two setState-in-effect errors; get lint to zero (H4).
2. Remove mock data from admin dashboard — hide panels or build the real endpoints (H1); fix health API base URL + real per-service checks (H2).
3. Add `ErrorBoundary` + router `errorElement` + `NotFoundPage` + guest-guard on /login (H5, H12).
4. Query error/empty states for users table, view modal, panels (H8).
5. Server-side pagination + wire or remove the role/status filters and search (H7).
6. Fix breadcrumb dead links (H13) and the 403 interceptor navigation hijack (H11).
7. Fix white-on-white email banner + body background flash + remaining teal leftovers in user-visible paths (H9, M8).
8. Responsive pass: sidebar → Drawer under 992px, fluid header, table horizontal scroll, auth card padding at 375px (H6).
9. Route-level code splitting; lazy recharts (H10).
10. Accessibility floor: `aria-label` every icon-only button, replace emoji icons with SVG, fix focus-ring color, add page `h1`s + document titles (subset of a11y findings).

### Phase 2 — Recommended improvements
1. Consolidate schemas + align password rules with the strength indicator (M1); typed API error helper to eliminate `any` (part of H4 hygiene).
2. `App.useApp()` everywhere; kill static `message`/`Modal.confirm` (M2).
3. OTP overhaul: antd `Input.OTP`, real countdown, in-place resend (M3, M4).
4. Wire or remove `rememberMe` (M5); remove dead code — `permissions.ts`, `ui.store.ts` or adopt it, unused mocks/types/hooks (M6).
5. Implement or remove decorative controls: header search, notification count, help, "View All" links (M7).
6. Session-expiry warning modal using `getTokenRemainingSeconds`; silent-refresh plan (M9 roadmap).
7. Testing foundation: wire `test` script, unit tests for `jwt.ts`, `menuUtils.ts`, auth store guards, `useLogin` error mapping; component tests for LoginPage + UserManagementTable.
8. Normalize `deleteUser` return shape; remove transitional `unwrap()` once backend envelope is final (M10); AbortSignal passthrough (M12).
9. Design tokens: hex → theme tokens + CSS variables; spacing scale; fix type scale (`fontSizeHeading3`); load Inter with `font-display: swap` or drop it.
10. Frontend `.env.example`; gitignore build artifacts (M14); env-gated logging + error-reporting hook (Sentry or similar) with correlation ID surfaced in error UI (M15).

### Phase 3 — Nice-to-have enhancements
1. Full WCAG AA sweep: skip link, focus-on-route-change, chart text alternatives/table fallback, `aria-sort`, aria-live on inline errors, touch-target audit.
2. Command palette (Cmd+K) replacing header search; real notifications center with badge from API.
3. Undo-toast pattern for destructive actions (user delete/deactivate).
4. Dark mode via antd `theme.darkAlgorithm` (design light/dark pairs together).
5. i18n scaffold (react-i18next) — labels are 100% hardcoded English today.
6. Table virtualization when user counts exceed ~500; column preferences persistence.
7. Storybook (or Ladle) for the emerging component library; document `AuthLayout`, `StatCard`, `PasswordStrengthIndicator` as the design-system seed.
8. E2E smoke suite (Playwright): login → dashboard → create user → toggle → delete.
9. Web-vitals reporting (CLS/LCP/INP) into the existing Prometheus/Grafana stack.
10. `prefers-reduced-motion` support and standardized motion tokens (150–300 ms, ease-out enter / ease-in exit).

---

*No code was modified during this audit. Awaiting approval to begin Phase 1.*
