# FOMP — Food Operations Management Platform

> A production-grade, full-stack microservices application for care-home canteen management. Built with Java 17 + Spring Boot 3 (backend) and React 18 + TypeScript (frontend).

---

## Business Problem

Care homes and institutional canteens face fragmented operations: stock is managed in spreadsheets, kitchen teams lack visibility of orders, residents have no self-service ordering, and management has no real-time reporting. FOMP replaces this with a unified digital platform covering the full flow from procurement through to resident meal delivery.

---

## Features

| Domain | Capabilities |
|--------|-------------|
| **Authentication** | JWT login, role-based access, OTP password reset, token blacklist |
| **User Management** | Admin CRUD, role assignment, account activation/suspension |
| **Store** | Inventory management, stock items, categories, procurement |
| **Kitchen** | Recipe management, production orders, batch tracking |
| **Canteen** | Resident ordering, menu management, daily reports |
| **Notifications** | Async email alerts for orders, OTPs, and system events |
| **Audit** | Immutable event log for all business operations |
| **Accounts** | Meal credits and resident account management *(planned)* |
| **Observability** | Distributed tracing (Zipkin), metrics (Grafana/Prometheus), log search (Kibana) |

---

## Technology Stack

### Backend

| Layer | Technology | Version |
|-------|-----------|---------|
| Language | Java | 17 |
| Framework | Spring Boot | 3.3.6 |
| Cloud | Spring Cloud | 2023.0.3 |
| API Gateway | Spring Cloud Gateway (WebFlux) | Reactive |
| ORM | Spring Data JPA + Hibernate | via Boot |
| SQL | PostgreSQL | 16 |
| NoSQL | MongoDB | 7.0 |
| Schema migration | Flyway | via Boot |
| Messaging | Apache Kafka (Confluent) | 7.6.0 |
| Cache | Redis | 7.2 |
| Security | common-security (shared JAR) | internal |
| Tracing | Micrometer + Zipkin | via Boot |
| Logging | logstash-logback-encoder | JSON |
| API Docs | SpringDoc OpenAPI | 2.3.0 |
| Build | Maven (multi-module) | 3.9+ |

### Frontend

| Layer | Technology | Version |
|-------|-----------|---------|
| Language | TypeScript | ~6.0 |
| Framework | React | 18 |
| Build | Vite | 8 |
| UI Library | Ant Design | 5 |
| State | Zustand | 5 |
| HTTP | Axios | 1.x |
| Data Fetching | React Query (@tanstack) | 5 |
| Routing | React Router | v6 |
| Forms | React Hook Form + Zod | 7.x / 4.x |
| Charts | Recharts | 3 |

---

## Architecture Overview

```
Browser (React SPA — localhost:3000)
        │
        │  HTTP  /api/**
        ▼
API Gateway (localhost:8080)
  Spring Cloud Gateway — sole CORS owner
  Routes via Eureka service discovery
        │
        ├── /api/auth,user,admin  ──▶  user-service      :8081  [PostgreSQL userdb]
        ├── /api/store            ──▶  store-service      :8082  [PostgreSQL storedb]
        ├── /api/kitchen          ──▶  kitchen-service    :8084  [PostgreSQL kitchendb]
        ├── /api/canteen          ──▶  canteen-service    :8085  [PostgreSQL canteendb]
        └── /api/accounts         ──▶  account-service    :8087  [PostgreSQL accountdb]
        │
        │  Kafka topics
        ▼
notification-service  :8083  [MongoDB — async emails]
audit-service         :8086  [MongoDB — immutable event log]

Supporting:
  service-discovery  :8761   Eureka registry
  config-server      :8888   Centralised Spring Cloud Config
  common-security    (JAR)   Shared JWT, Redis, rate limiting
```

---

## Folder Structure

```
fomp/                            workspace root (not a git repo)
├── backend/                     Spring Boot multi-module Maven project
│   ├── common-security/         shared security JAR (JWT, Redis, ApiResponse)
│   ├── config-server/           Spring Cloud Config
│   ├── service-discovery/       Eureka server
│   ├── api-gateway/             Spring Cloud Gateway
│   ├── user-service/            auth + user management
│   ├── store-service/           inventory
│   ├── kitchen-service/         meal production
│   ├── canteen-service/         resident ordering
│   ├── notification-service/    async notifications
│   ├── audit-service/           event log
│   ├── account-service/         accounts (planned)
│   └── docker/                  init SQL, Mongo JS, Prometheus, Grafana, Filebeat configs
│
├── frontend/                    React + TypeScript SPA
│   └── src/
│       ├── api/                 axios call modules
│       ├── components/          shared UI components
│       ├── hooks/               React Query hooks
│       ├── pages/               role-organised pages
│       ├── store/               Zustand stores
│       ├── types/               TypeScript types
│       └── router/              React Router config
│
├── docs/                        architecture, API, setup, deployment, coding-guidelines
├── diagrams/                    hld/, lld/, sequence/, database/, kafka/
├── postman/                     API collections
├── scripts/                     start-all.sh, stop-all.sh, health-check.sh
├── docker-compose.yml           core infrastructure
├── docker-compose.monitoring.yml ELK + Prometheus + Grafana + Zipkin
├── .env.example                 environment variable template
└── CLAUDE.md                    AI agent context file
```

---

## Backend Setup

### Prerequisites

- Java 17
- Maven 3.9+
- Docker Desktop

### Steps

```bash
# 1. Configure environment
cp .env.example .env
# Edit .env — set MAIL_USERNAME and MAIL_PASSWORD

# 2. Start infrastructure
docker compose up -d

# 3. Build all modules
cd backend
mvn clean package -DskipTests

# 4. Load env vars into shell
export $(grep -v '^#' ../.env | xargs)

# 5. Start services in order (each in its own terminal)
cd service-discovery && mvn spring-boot:run
cd config-server     && mvn spring-boot:run
cd api-gateway       && mvn spring-boot:run
cd user-service      && mvn spring-boot:run
# ... remaining services
```

Or open `backend/` in IntelliJ IDEA → create Run Configurations for each service.

---

## Frontend Setup

### Prerequisites

- Node.js 20+
- npm 10+

### Steps

```bash
cd frontend
npm install
npm run dev    # http://localhost:3000
```

The Vite dev server proxies all `/api/**` requests to `http://localhost:8080`.

---

## Running Locally (Full Stack)

```bash
# Terminal 1 — infrastructure
docker compose up -d

# Terminal 2 — Spring Boot services (via IntelliJ or per-service mvn spring-boot:run)

# Terminal 3 — React frontend
cd frontend && npm run dev
```

Open http://localhost:3000

---

## Docker Setup

```bash
# Core infrastructure only (Postgres, MongoDB, Redis, Kafka)
docker compose up -d

# Core + observability (ELK, Prometheus, Grafana, Zipkin)
docker compose -f docker-compose.yml -f docker-compose.monitoring.yml up -d

# Stop (preserve data)
docker compose down

# Stop + destroy all data volumes
docker compose down -v

# Logs
docker compose logs -f postgres
docker compose logs -f kafka

# Shell into Postgres
docker exec -it fomp-postgres psql -U postgres -d userdb
```

---

## Environment Variables

Copy `.env.example` to `.env`. Key variables:

| Variable | Purpose |
|----------|---------|
| `POSTGRES_USER` / `POSTGRES_PASSWORD` | PostgreSQL credentials |
| `MONGO_INITDB_ROOT_USERNAME` / `MONGO_INITDB_ROOT_PASSWORD` | MongoDB credentials |
| `JWT_SECRET` | 256-bit hex secret for JWT signing |
| `KAFKA_BOOTSTRAP_SERVERS` | Kafka broker address |
| `REDIS_HOST` / `REDIS_PORT` | Redis connection |
| `MAIL_USERNAME` / `MAIL_PASSWORD` | Gmail SMTP (App Password required) |
| `CORS_ORIGIN_1` / `CORS_ORIGIN_2` | Allowed frontend origins |
| `CONFIG_SERVER_URL` | Spring Cloud Config URL |

---

## Build Commands

### Backend

```bash
cd backend

mvn clean compile           # compile all modules
mvn test                    # run all tests (35 tests, 12 modules)
mvn clean package -DskipTests  # build JARs
mvn test -pl user-service   # test single module
```

### Frontend

```bash
cd frontend

npm run dev       # dev server
npm run build     # production build
npm run lint      # ESLint
npm run preview   # preview production build
```

---

## Test Commands

```bash
# Backend — all tests
cd backend && mvn test

# Backend — single service
cd backend && mvn test -pl user-service

# Frontend — unit tests (Vitest)
cd frontend && npx vitest run
```

---

## Screenshots

> *(Add screenshots here — Admin Dashboard, Login, Order Management, Kitchen View)*

---

## Deployment Guide

See [docs/deployment.md](docs/deployment.md).

Short summary:
- Backend: package JARs → build Docker images → deploy to Kubernetes (EKS/GKE)
- Frontend: `npm run build` → deploy `dist/` to Vercel or S3 + CloudFront
- Infrastructure: migrate from Docker Compose to Helm charts

---

## Troubleshooting

**Services fail to register with Eureka**
→ Start `service-discovery` first. Wait for "Eureka Server started" log.

**`Config server not responding`**
→ Start `config-server` second. It must be up before any other service.

**`Connection refused` on Postgres/Kafka**
→ `docker compose up -d` first. Wait 20s for healthchecks to pass.

**Frontend shows 401 after login**
→ Check JWT_SECRET is the same value exported in shell and used by `user-service`.

**Mail not sending**
→ Gmail requires an App Password (not your account password). Enable 2FA → Generate App Password.

**`docker compose up` says port 5432 already in use**
→ Stop local Postgres: `brew services stop postgresql`

---

## Future Roadmap

See [docs/roadmap.md](docs/roadmap.md).

Key milestones:
1. account-service (meal credits, transaction history)
2. Production Dockerfiles + GitHub Actions CI
3. Cloud deployment (EKS + Vercel)
4. Real-time order status (WebSocket)
5. Mobile app (React Native)

---

## Repository Structure

This workspace groups two independent Git repositories:

| Repo | GitHub | Local path |
|------|--------|------------|
| Backend | [fomp-backend](https://github.com/hiteshmalhotra/fomp-backend) | `backend/` |
| Frontend | [fomp-frontend](https://github.com/hiteshmalhotra/fomp-frontend) | `frontend/` |


## URLS

All bound to 0.0.0.0, so reachable at localhost (or <your-host-IP> from another machine on the LAN — find it with ipconfig getifaddr en0).

Observability URLs

┌───────────────────────────┬───────────────┬───────────────────────┬─────────────────────────────────────────────────────────────────────┐
│          Purpose          │     Tool      │          URL          │                                Notes                                │
├───────────────────────────┼───────────────┼───────────────────────┼─────────────────────────────────────────────────────────────────────┤
│ ELK logs                  │ Kibana        │ http://localhost:5601 │ Discover → data view fomp-logs-*, filter by service                 │
├───────────────────────────┼───────────────┼───────────────────────┼─────────────────────────────────────────────────────────────────────┤
│ ↳ raw ES                  │ Elasticsearch │ http://localhost:9200 │ GET /_cat/indices/fomp-logs-*?v                                     │
├───────────────────────────┼───────────────┼───────────────────────┼─────────────────────────────────────────────────────────────────────┤
│ Metrics                   │ Grafana       │ http://localhost:3001 │ dashboards (login admin/admin default)                              │
├───────────────────────────┼───────────────┼───────────────────────┼─────────────────────────────────────────────────────────────────────┤
│ ↳ raw metrics             │ Prometheus    │ http://localhost:9090 │ scrapes /actuator/prometheus per service                            │
├───────────────────────────┼───────────────┼───────────────────────┼─────────────────────────────────────────────────────────────────────┤
│ Distributed logs / traces │ Zipkin        │ http://localhost:9411 │ search by service or traceId; spans across gateway→service→Kafka    │
├───────────────────────────┼───────────────┼───────────────────────┼─────────────────────────────────────────────────────────────────────┤
│ ↳ correlate in Kibana     │ Kibana        │ http://localhost:5601 │ filter correlationId: "<id>" to see one request across all services │
└───────────────────────────┴───────────────┴───────────────────────┴─────────────────────────────────────────────────────────────────────┘

Per-service metric endpoint (behind Prometheus): http://localhost:{8081-8087}/actuator/prometheus.

Kafka — consumers / producers

Kafka UI → http://localhost:8090 — the tool for this.
- Topics tab → per-topic partitions, messages, throughput.
- Consumers tab → consumer groups, members, lag per partition (e.g. store-service-group, notification-*).
- Producers aren't a first-class object in Kafka; you observe them via topic produce rate (Topics → a topic → Messages / metrics) and by tracing the producing service in Zipkin.

Partitions

Via Kafka UI (easiest): Topics → create (set partition count), or open a topic → Edit / Add partitions to increase. Note: you can only increase, never decrease.

Via CLI (container is fomp-kafka, broker localhost:9092 inside it):

# list topics
docker exec fomp-kafka kafka-topics --bootstrap-server localhost:9092 --list

# describe (see current partitions + replicas)
docker exec fomp-kafka kafka-topics --bootstrap-server localhost:9092 \
  --describe --topic <topic-name>

# create with N partitions
docker exec fomp-kafka kafka-topics --bootstrap-server localhost:9092 \
  --create --topic <topic-name> --partitions 3 --replication-factor 1

# increase partitions on an existing topic (cannot decrease)
docker exec fomp-kafka kafka-topics --bootstrap-server localhost:9092 \
  --alter --topic <topic-name> --partitions 6

Two cautions for this project:
- Single broker → --replication-factor 1 is the max.
- Topics are created in code by KafkaConfig (per the service conventions). If you want a different partition count as the default, set it there (NewTopic(name, partitions, replicas)) rather than only via CLI, so it survives a down -v. Increasing partitions changes key→partition routing — fine for these event topics, but avoid if any consumer relies on strict per-key ordering.

How to check the list the actual topics + current partition/lag now
