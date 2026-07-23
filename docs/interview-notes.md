# Interview Notes — Lead Java Developer

Decisions made in this project and why. Useful for technical interviews.

---

## Why Microservices?

**Decision**: 9 independently deployable services.

**Reason**: Each business domain (users, store, kitchen, canteen, accounts, notifications, audit) has different scaling requirements, deployment cadences, and team ownership boundaries. Demonstrates understanding of bounded contexts (DDD).

**Trade-off**: Operational complexity, distributed tracing overhead, eventual consistency challenges. For a small team this might be over-engineered — acknowledged and accepted for portfolio purposes.

---

## Why Spring Cloud Gateway instead of Nginx?

**Decision**: Spring Cloud Gateway (WebFlux) as the sole entry point.

**Reason**:
- Native Eureka integration — no hardcoded upstream addresses.
- JWT parsing / rate limiting / correlation ID injection in reactive pipeline.
- Routes configured in YAML — no code changes needed to add a route.
- Demonstrates Spring Cloud ecosystem mastery.

**Trade-off**: Heavier than Nginx, adds a JVM hop. For extreme throughput, Nginx/Envoy would be better. Here it enables service-discovery-driven routing.

---

## Why a Shared `common-security` Module?

**Decision**: Extracted JWT filter, Redis services, and `GlobalExceptionHandler` into a shared JAR.

**Reason**:
- Eliminates copy-paste security code across 7+ services.
- Single place to patch a security vulnerability.
- Forces consistent `ApiResponse<T>` shape across all endpoints.

**Trade-off**: Creates a coupling point — all services rebuild when common-security changes. Mitigated by strict SRP: only security/cross-cutting concerns live here.

---

## Why Flyway instead of `ddl-auto: update`?

**Decision**: Flyway manages all schema changes. `ddl-auto` is set to `validate` in production config.

**Reason**:
- `ddl-auto: update` is destructive and unpredictable. It drops constraints you forgot about.
- Flyway gives reproducible, versioned, auditable migrations.
- Migration history is in source control alongside the code.

**Interview answer**: "Never use `ddl-auto: create` or `update` in a shared or production environment. Use `validate` at startup to catch drift, and manage changes with Flyway."

---

## Why Kafka for Notifications and Audit?

**Decision**: Order-placed, OTP-generated, and other business events go over Kafka. Notification and audit services consume.

**Reason**:
- Decouples producers from consumers — user-service doesn't know about email delivery.
- Audit log is append-only and cannot be tampered with by the producing service.
- Demonstrates Event-Driven Architecture (EDA) and eventual consistency.

**DLT (Dead Letter Topic)**: Every consumer has a DLT + `DefaultErrorHandler(3 retries, 2s backoff)`. Failed events land in the DLT for manual investigation without blocking the partition.

---

## Why Redis for JWT Blacklist?

**Decision**: Tokens are stateless JWTs but logout invalidates them by storing the JTI in Redis with TTL = token expiry.

**Reason**:
- Pure stateless JWTs cannot be revoked — if a token is stolen, it remains valid until expiry.
- Redis TTL means the blacklist entry expires automatically — no cleanup job.
- O(1) lookup per request.

**Trade-off**: Adds a network hop on every authenticated request. Acceptable given Redis is in-process memory speed.

---

## Why Constructor Injection instead of `@Autowired`?

**Decision**: All dependencies injected via constructor (`@RequiredArgsConstructor`).

**Reason**:
- Makes dependencies explicit — easy to see what a class needs.
- Enables immutability (`final` fields).
- Works without Spring container in unit tests.
- Spring itself recommends it since 4.3.

---

## Why `@Transactional(readOnly = true)` on Query Methods?

**Decision**: Every read-only service method is annotated `readOnly = true`.

**Reason**:
- Allows Hibernate to skip dirty checking on entities in session.
- Postgres can route to read replicas if configured.
- Signals intent to the reader — this method never mutates.

---

## Why No Cross-Service JPA Relations?

**Decision**: Services store foreign IDs and denormalised names (e.g., `userId`, `userName`) instead of `@ManyToOne` joins.

**Reason**:
- Cross-service JPA joins require shared datasource — breaks service isolation.
- Denormalisation trades some data freshness for true service independence.
- Each service can be deployed, scaled, and recovered independently.

---

## API Gateway: No `GatewayConfig.java`

**Decision**: All routes defined in `application.yml`, no Java config.

**Reason**:
- YAML routes are declarative and readable without IDE.
- No recompilation to change routing rules.
- Demonstrates knowledge that Spring Cloud Gateway supports full YAML configuration.

---

## Why `@PreAuthorize` on Every Endpoint?

**Decision**: No method is left without an explicit authorisation annotation.

**Reason**:
- Prevents accidental exposure — "deny by default" at the method level.
- Security audits are straightforward: grep for `@PreAuthorize` to see all access rules.
- Role escalation bugs are caught at compile time (Spring Security SpEL).

---

## Pagination: Why Never `findAll()`?

**Decision**: All list queries return `Page<T>` via `Pageable`.

**Reason**:
- `findAll()` on a large table is a silent OOM bomb in production.
- Paginated queries allow index-range scans rather than full table scans.
- Frontend table components expect paginated data.

**Interview answer**: "If a reviewer sees `findAll()` in a production service, that's a flag. It works in demos, fails at scale."
