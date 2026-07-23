# Architecture

## Overview

FOMP is a microservices-based food order management platform built with Spring Boot and React. The system is designed for care-home canteen operations serving elderly residents.

## Component Interaction

```
Browser (React SPA — localhost:3000)
        │
        │  HTTP  /api/**
        ▼
API Gateway (localhost:8080)
  - Spring Cloud Gateway (WebFlux / Reactive)
  - Sole CORS owner for the entire platform
  - Routes by path prefix to downstream services via Eureka
  - No Spring Security (pure router)
        │
        ├── /api/auth/**  /api/user/**  /api/admin/**  ──▶  user-service      :8081
        ├── /api/store/**                               ──▶  store-service     :8082
        ├── /api/kitchen/**                             ──▶  kitchen-service   :8084
        ├── /api/canteen/**                             ──▶  canteen-service   :8085
        └── /api/accounts/**                            ──▶  account-service   :8087 (planned)
        │
        │  Kafka topics
        ▼
notification-service  :8083  — async email/alerts (MongoDB)
audit-service         :8086  — immutable event log (MongoDB)

Supporting services:
  service-discovery   :8761  — Eureka registry (all services register here)
  config-server       :8888  — Spring Cloud Config, classpath/native backend
  common-security     (JAR)  — JWT, Redis cache, rate limiting, shared filter chain
```

## Infrastructure (Docker Compose)

```
PostgreSQL 16    :5432   — 5 databases (userdb, storedb, kitchendb, canteendb, accountdb)
MongoDB 7.0      :27017  — 2 databases (notificationdb, auditdb)
Redis 7.2        :6379   — JWT blacklist, OTP, rate limiting, stock cache
Kafka            :9092   — async event bus (Confluent 7.6.0)
Zookeeper        :2181   — Kafka coordination
```

## Security Model

- JWT issued by `user-service` on login.
- Tokens validated at every downstream service via `JwtAuthenticationFilter` (common-security JAR).
- Token blacklist stored in Redis — logout invalidates tokens immediately.
- `@PreAuthorize` on every endpoint — no implicit access.
- CORS only at api-gateway — downstream services disable CORS entirely.

## Data Isolation

- No cross-service JPA relations. Services store foreign IDs and denormalised names only.
- Each service owns its own database — no shared schemas.

## Observability

| Tool       | URL                   | Purpose              |
|------------|-----------------------|----------------------|
| Eureka     | localhost:8761        | Service registry UI  |
| Grafana    | localhost:3001        | Metrics dashboards   |
| Prometheus | localhost:9090        | Raw metrics          |
| Zipkin     | localhost:9411        | Distributed tracing  |
| Kibana     | localhost:5601        | Log search           |

## Future Microservice Roadmap

1. **account-service** (:8087) — resident account balance, meal credits, transaction history.
2. **report-service** — aggregated reporting across services (read-only, CQRS pattern).
3. **scheduler-service** — automated meal scheduling, recurring orders.
4. **gateway → BFF** — evolve api-gateway to include a Backend-For-Frontend layer per role.
