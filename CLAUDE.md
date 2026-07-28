# FOMP — AI Agent Context

## Mode
No filler. No greetings. Short sentences. Result first. Explain only if asked "why".

---

## Workspace Layout

```
fomp/                          ← workspace root (NOT a git repo)
├── backend/                   ← fomp-backend (independent git repo → github.com/hiteshmalhotra/fomp-backend)
├── frontend/                  ← fomp-frontend (independent git repo → github.com/hiteshmalhotra/fomp-frontend)
├── docs/                      ← architecture, API, setup, deployment, coding-guidelines
├── diagrams/                  ← hld/, lld/, sequence/, database/, kafka/
├── postman/                   ← API collections
├── scripts/                   ← start-all.sh, stop-all.sh, health-check.sh
├── docker-compose.yml         ← core infrastructure (Postgres, Mongo, Redis, Kafka)
├── docker-compose.monitoring.yml  ← ELK + Prometheus + Grafana + Zipkin
├── .env                       ← real credentials (never commit)
└── .env.example               ← template
```

---

## Source of Truth

`docs/reference/FOMP_Project_Reference_Graph.md` — read this before any backend task.

---

## Workflow

1. Read the reference graph section relevant to the task.
2. Scan actual code for gap vs spec.
3. Report gap. Wait for approval.
4. Execute one phase only. Stop.
5. Wait for next instruction.

---

## Project Overview

**FOMP** (Food Order Management Platform) is a full-stack microservices application for canteen/cafeteria management. It serves elderly residents in a care-home setting.

**Business domain**: Food ordering, kitchen preparation, store inventory, user management, notifications, auditing, and account management.

**Personas**: SuperAdmin, Admin, Canteen Manager, Kitchen Manager, Store Manager, Resident.

---

## Architecture

### Communication Flow

```
Browser (localhost:3000)
  ↓ /api/**
API Gateway (:8080) — Spring Cloud Gateway (WebFlux), sole CORS owner
  ↓ lb://SERVICE-NAME via Eureka (:8761)
Microservices (:8081–:8087) — Spring Boot 3.3.6, JWT-protected
  ↓ Kafka topics
notification-service (:8083)  — async emails/alerts
audit-service (:8086)         — immutable event log
```

### Service Registry

| Service              | Port | DB                    | Status       |
|----------------------|------|-----------------------|--------------|
| service-discovery    | 8761 | none                  | Eureka       |
| config-server        | 8888 | none (classpath)      | Spring Cloud |
| api-gateway          | 8080 | none                  | WebFlux      |
| user-service         | 8081 | PostgreSQL `userdb`   | Complete     |
| store-service        | 8082 | PostgreSQL `storedb`  | Complete     |
| notification-service | 8083 | MongoDB `notificationdb` | Complete  |
| kitchen-service      | 8084 | PostgreSQL `kitchendb` | Complete    |
| canteen-service      | 8085 | PostgreSQL `canteendb` | Complete    |
| audit-service        | 8086 | MongoDB `auditdb`     | Complete     |
| account-service      | 8087 | PostgreSQL `accountdb` | Complete (bills, payments, vendor ledger) |

### Config Loading Order

```
bootstrap.yml → config-server (:8888) → application.yml (shared) → {service}.yml (override)
```

---

## Technology Stack

### Backend (`backend/`)

| Layer        | Technology                   | Version       |
|--------------|------------------------------|---------------|
| Language     | Java                         | 17            |
| Framework    | Spring Boot                  | 3.3.6         |
| Cloud        | Spring Cloud                 | 2023.0.3      |
| API Gateway  | Spring Cloud Gateway (WebFlux) | Reactive    |
| ORM          | Spring Data JPA + Hibernate  | via Boot      |
| SQL DB       | PostgreSQL                   | 16            |
| NoSQL DB     | Spring Data MongoDB          | 7.0           |
| Migrations   | Flyway                       | via Boot      |
| Messaging    | Spring Kafka + Confluent     | 7.6.0         |
| Cache        | Redis                        | 7.2           |
| Security     | common-security (shared JAR) | internal      |
| Tracing      | Micrometer + Zipkin          | via Boot      |
| Logging      | logstash-logback-encoder     | JSON          |
| API Docs     | SpringDoc OpenAPI            | 2.3.0         |
| Utilities    | Lombok                       | via Boot      |
| Build        | Maven                        | multi-module  |

### Frontend (`frontend/`)

| Layer        | Technology               | Version   |
|--------------|--------------------------|-----------|
| Language     | TypeScript               | ~6.0      |
| Framework    | React                    | 18        |
| Build tool   | Vite                     | 8         |
| UI library   | Ant Design               | 5         |
| State        | Zustand                  | 5         |
| HTTP         | Axios                    | 1.x       |
| Data fetching| React Query (@tanstack)  | 5         |
| Routing      | React Router             | v6        |
| Forms        | React Hook Form + Zod    | 7.x / 4.x |
| Charts       | Recharts                 | 3         |

---

## Backend Conventions

### Package Structure (per service)

```
org.ctn.{service}/
  controller/  — thin HTTP, @PreAuthorize, return ApiResponse<T>
  service/     — business logic, @Transactional
  repository/  — Spring Data JPA/Mongo interfaces
  entity/      — @Data @Builder @NoArgsConstructor @AllArgsConstructor
  dto/         — request/response POJOs (never expose entities)
  enums/       — status/type enums
  kafka/
    config/    — KafkaConfig (topics, producer, consumer, DLT)
    consumer/  — @KafkaListener classes
    producer/  — event publishing
    event/     — event POJOs
```

### Mandatory Rules

- `common-security` module only — never duplicate security code locally.
- `ApiResponse<T>` from `org.ctn.security.dto.ApiResponse` in every controller.
- CORS only at api-gateway. All services: `.cors(AbstractHttpConfigurer::disable)`.
- Constructor injection only. No `@Autowired` field injection.
- `@Value` on constructor parameters, not fields.
- `@Transactional(readOnly = true)` on all read/query methods.
- All list endpoints must be paginated (`Page<T>`, `Pageable`). Never `findAll()`.
- `@PreAuthorize` on every controller endpoint.
- Flyway owns all schema changes. Never `ddl-auto: create` or `update`.
- Kafka consumers: `DefaultErrorHandler(3 retries, 2s backoff)` + DLT on every `KafkaListenerContainerFactory`.
- No cross-service JPA relations — store IDs + denormalised names only.

### Exception Handling

`GlobalExceptionHandler` in `common-security` handles:
- `MethodArgumentNotValidException` → 400
- `BadCredentialsException` → 401
- `AccessDeniedException` → 403
- `IllegalArgumentException`, `IllegalStateException` → 400/409
- `DataIntegrityViolationException` → 409
- `Exception` (catch-all) → 500

Never add local `@ExceptionHandler` that duplicates this.

### Logging

- JSON structured logs via `logstash-logback-encoder`.
- `X-Correlation-ID` injected by `CorrelationIdFilter` (common-security) into MDC.
- Log `correlationId` on every service boundary.
- Service logs go to `backend/logs/{service-name}/` (mounted in Docker for Filebeat).

### Authentication

- JWT issued by `user-service`, validated by `JwtAuthenticationFilter` in `common-security`.
- Token blacklist in Redis (`TokenBlacklistService`).
- OTP via Redis (`OtpService`).
- Rate limiting via Redis Lua script (`RateLimiterService`).
- Principal is a `UserDetails` object (not a raw String).

---

## Frontend Conventions

### Directory Structure

```
frontend/src/
  api/        — axios calls, one file per domain (auth.api.ts, admin.api.ts …)
  components/ — shared UI components
  hooks/      — React Query hooks wrapping api/ calls
  pages/      — page-level components, organised by role/domain
  store/      — Zustand stores (auth.store.ts)
  types/      — TypeScript types
  utils/      — pure utility functions
  router/     — React Router config
  layouts/    — shell layouts (sidebar, header)
  theme/      — Ant Design token overrides
```

### API Client

`frontend/src/api/client.ts` — single Axios instance.
- `baseURL` = `VITE_API_BASE_URL` (env var, default `http://localhost:8080`)
- In dev: Vite proxies `/api` → `http://localhost:8080`
- Request interceptor: attaches JWT Bearer token, redirects on expiry.
- Response interceptor: handles 401 → clearAuth, 429 → retryAfter.

### Environment Variables

| File                         | Used by      |
|------------------------------|--------------|
| `frontend/.env.development`  | `npm run dev`|
| `frontend/.env.production`   | `npm run build` |

All env vars must be prefixed `VITE_`.

---

## Full-Stack Feature Rule

**Treat backend and frontend as one application.**

When implementing any feature, always check:
- [ ] Backend: controller, service, repository, entity, dto, migrations
- [ ] Frontend: api file, hook, page/component, types, routing
- [ ] Docker: new env vars in `.env.example` if infrastructure changes
- [ ] Tests: backend unit + integration, frontend if applicable
- [ ] Documentation: update relevant docs/ file

**Never update only one side** if the feature requires both.

When APIs change:
- Update frontend API call (`api/*.ts`)
- Update request/response DTOs
- Update Zod validation schemas
- Update TypeScript types

---

## Build and Test Commands

### Backend

```bash
cd backend

# Compile all modules
mvn clean compile

# Run all tests (12 modules, 35 tests)
mvn test

# Package (skip tests)
mvn clean package -DskipTests

# Run single service
cd user-service && mvn spring-boot:run

# Run single module tests
mvn test -pl user-service
```

### Frontend

```bash
cd frontend
npm install
npm run dev       # dev server :3000
npm run build     # TypeScript compile + Vite build
npm run preview   # preview prod build
npm run lint      # ESLint
```

### Docker

```bash
# From fomp/ root
docker compose up -d                                                          # core infra only
docker compose -f docker-compose.yml -f docker-compose.monitoring.yml up -d  # + observability
docker compose down                                                           # stop, keep data
docker compose down -v                                                        # stop + destroy data
```

---

## Startup Order (backend services)

```
1. docker compose up -d                   ← Postgres, Mongo, Redis, Kafka
2. service-discovery  :8761
3. config-server      :8888
4. api-gateway        :8080
5. user-service       :8081
6. store-service :8082 | kitchen-service :8084 | canteen-service :8085 | account-service :8087
7. notification-service :8083 | audit-service :8086
```

---

## Git Workflow

- Backend repo: `fomp/backend/` → `github.com/hiteshmalhotra/fomp-backend`
- Frontend repo: `fomp/frontend/` → `github.com/hiteshmalhotra/fomp-frontend`
- Push backend: `cd backend && git push origin main`
- Push frontend: `cd frontend && git push origin main`
- Commit messages: imperative, present tense, max 72 chars on first line.
- Branch naming: `feature/`, `fix/`, `refactor/`, `chore/`

---

## Observability URLs (local)

| Tool       | URL                     | Purpose               |
|------------|-------------------------|-----------------------|
| Eureka     | http://localhost:8761   | Service registry UI   |
| Swagger    | http://localhost:{port}/swagger-ui.html | Per-service API docs |
| Grafana    | http://localhost:3001   | Metrics dashboards    |
| Prometheus | http://localhost:9090   | Raw metrics           |
| Zipkin     | http://localhost:9411   | Distributed tracing   |
| Kibana     | http://localhost:5601   | Log search            |
| Kafka UI   | http://localhost:8090   | Topic browser         |

---

## Definition of Done

- [ ] Compiles: `mvn clean compile` (backend), `npm run build` (frontend)
- [ ] Tests pass: `mvn test` (backend)
- [ ] No lint errors: `npm run lint` (frontend)
- [ ] No `findAll()`, no field injection, no local security code
- [ ] `@PreAuthorize` on every new endpoint
- [ ] Flyway migration for every schema change
- [ ] Paginated response for every list endpoint
- [ ] Frontend and backend in sync (no stale API calls)
- [ ] `.env.example` updated if new env vars introduced

---

## Development Guidelines

1. Never build unrequested features.
2. Never touch unrelated services — changes are scoped to the service mentioned.
3. Frontend scope: React app in `frontend/`. Backend gap analysis never includes screens unless explicitly asked.
4. Workflow: Read reference graph → scan code for gap → report gap → wait for approval → execute one phase → stop.
5. Docker compose files live at `fomp/` root. Volume paths are `./backend/docker/...` and `./backend/logs`.
6. Grafana runs on :3001 (3000 is the frontend dev server).
