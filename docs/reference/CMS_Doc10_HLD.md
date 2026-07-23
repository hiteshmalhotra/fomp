**CANTEEN MANAGEMENT SYSTEM (CMS)**

**HIGH LEVEL DESIGN DOCUMENT**

Document No: CMS-HLD-010

Version: 1.0 \| Status: Draft \| Date: June 2026

  ---------------- ---------------- ---------------- -----------------
    **Version**        **Date**        **Author**     **Description**

        1.0           June 2026     CMS Architecture   Initial Draft
                                          Team       
  ---------------- ---------------- ---------------- -----------------

**1. EXECUTIVE SUMMARY**

**1.1 Purpose of This Document**

This High Level Design (HLD) Document provides the architectural
blueprint for the Canteen Management System (CMS). It defines the system
context, architectural style, component decomposition, inter-service
communication patterns, data flow, deployment topology, and integration
architecture. This document serves as the definitive reference for
enterprise architects, solution architects, technical leads, and senior
developers involved in building, reviewing, or extending the CMS
platform.

**1.2 System Overview**

The CMS is a cloud-ready, microservices-based enterprise platform
designed to digitize and automate the end-to-end operations of
institutional canteen management --- spanning store procurement, kitchen
production, canteen service, and financial accountability. The system
replaces manual, register-based processes with real-time digital
workflows accessible via a modern React web application.

**1.3 Architectural Goals**

  ------------------- ----------------------------------------------
       **Goal**                      **Description**

  **Loose Coupling**   Each microservice owns its domain, database,
                      and deployment lifecycle. No shared databases.
                      No direct service-to-service synchronous calls
                                except where unavoidable.

        **High          System designed for 99.9% uptime. Critical
    Availability**           services (gateway, user-service,
                         store-service) designed with horizontal
                      scalability. Circuit breakers prevent cascade
                                        failures.

   **Observability**     Every request carries a Correlation ID.
                       Structured JSON logging across all services.
                          Spring Boot Actuator health endpoints.
                           Centralized log aggregation via ELK.

     **Security by    Zero-trust between clients and backend (JWT +
       Design**        RBAC). Internal service communication behind
                        private network. All secrets externalized.
                           Audit trail for every state-changing
                                        operation.

      **Developer     Independent deployability per service. Config
       Agility**       externalized via Spring Cloud Config. Flyway
                        migrations per service. Docker Compose for
                                        local dev.

        **Data         Each service owns its data. No cross-service
     Sovereignty**       database joins. Cross-service data needs
                       satisfied by denormalization or event-driven
                                     sync via Kafka.
  ------------------- ----------------------------------------------

**2. SYSTEM CONTEXT DIAGRAM**

**2.1 Context Overview**

The CMS sits within an organizational boundary and interacts with
external actors (users via browser), an external email infrastructure
(SMTP), and internal organizational systems. The diagram below shows the
Level 0 system context --- what the CMS is, who uses it, and what
external systems it depends on.

+----------------------------------------------------------------------------------+
| ┌──────────────────────────────────────────────────────────────────────────────┐ |
|                                                                                  |
| │ ORGANIZATIONAL BOUNDARY │                                                      |
|                                                                                  |
| │ │                                                                              |
|                                                                                  |
| │ ┌──────────────┐ HTTPS ┌───────────────────────────────────────┐ │             |
|                                                                                  |
| │ │ Admin / │ ────────────► │ │ │                                                |
|                                                                                  |
| │ │ Store Mgr / │ │ CANTEEN MANAGEMENT SYSTEM │ │                                |
|                                                                                  |
| │ │ Kitchen Mgr │ ◄──────────── │ (CMS Platform) │ │                             |
|                                                                                  |
| │ │ Canteen Mgr │ │ │ │                                                          |
|                                                                                  |
| │ └──────────────┘ │ - User management & authentication │ │                      |
|                                                                                  |
| │ │ - Store procurement (PO, GRN) │ │                                            |
|                                                                                  |
| │ ┌──────────────┐ │ - Kitchen production management │ │                         |
|                                                                                  |
| │ │ Account │ ────────────► │ - Canteen service management │ │                   |
|                                                                                  |
| │ │ Manager │ │ - Daily reporting & approvals │ │                                |
|                                                                                  |
| │ │ (Planned) │ ◄──────────── │ - Audit trail & notifications │ │                |
|                                                                                  |
| │ └──────────────┘ │ │ │                                                         |
|                                                                                  |
| │ └──────────────┬────────────────────────┘ │                                    |
|                                                                                  |
| │ │ │                                                                            |
|                                                                                  |
| │ SMTP Email │ (OTP, Alerts, PO emails) │                                        |
|                                                                                  |
| │ ▼ │                                                                            |
|                                                                                  |
| │ ┌─────────────────────────┐ │                                                  |
|                                                                                  |
| │ │ Email Server / SMTP │ │                                                      |
|                                                                                  |
| │ │ (e.g. SendGrid, AWS │ │                                                      |
|                                                                                  |
| │ │ SES, or on-prem) │ │                                                         |
|                                                                                  |
| │ └─────────────────────────┘ │                                                  |
|                                                                                  |
| │ │                                                                              |
|                                                                                  |
| └──────────────────────────────────────────────────────────────────────────────┘ |
+----------------------------------------------------------------------------------+

**2.2 External Actors**

  -------------- ---------------- -----------------------------------
    **Actor**        **Type**               **Interaction**

    **Admin**     Internal Human       Full system access: user
                       User         management, PO approval, daily
                                  report approval, audit log review.

     **Store      Internal Human   Create/manage POs, receive goods,
    Manager**          User         manage challans, view stock and
                                                ledger.

    **Kitchen     Internal Human    Manage recipes, create/complete
    Manager**          User        production orders, manage kitchen
                                         stock and transfers.

    **Canteen     Internal Human    Manage menu items, preparation
    Manager**          User       orders, record consumption/wastage,
                                         submit daily reports.

    **Account     Internal Human  View/process supplier bills, manage
    Manager**     User (Planned)   payment records. Account-service
                                         not yet implemented.

   **SMTP Email  External System   Receives email send requests from
     Server**                     notification-service. Delivers OTP
                                  emails, PO confirmations, low-stock
                                                alerts.
  -------------- ---------------- -----------------------------------

**3. ARCHITECTURAL STYLE & PATTERNS**

**3.1 Architectural Style: Microservices**

The CMS adopts a Microservices Architecture style. The system is
decomposed into independently deployable services, each owning a bounded
domain context. This stands in contrast to a monolithic architecture and
provides the following structural characteristics:

- Database per service: userdb, storedb, kitchendb, canteendb,
  notificationdb, auditdb are separate database instances. No shared
  schema.

- Independent deployment: Each service has its own Dockerfile,
  application.yml, Flyway migrations, and CI/CD pipeline stage.

- Technology heterogeneity: PostgreSQL 16 for transactional services;
  MongoDB 7.0 for notification logs and audit trail; Redis 7.2 for JWT
  blacklisting, OTP, and rate limiting; Kafka for asynchronous events.

- API Gateway pattern: Spring Cloud Gateway is the single ingress point.
  Clients never call microservices directly.

- Service Registry: Netflix Eureka (port 8761) provides dynamic service
  discovery. The gateway resolves service instances by logical name
  (e.g., USER-SERVICE) rather than hard-coded IPs.

- Externalized Configuration: Spring Cloud Config Server (port 8888)
  serves configuration from a Git-backed repository. Services pull
  config at startup.

**3.2 Communication Patterns**

  ---------------- ----------------- --------------------------------
    **Pattern**     **Where Used**            **Technology**

   **Synchronous   Client → Gateway      Spring WebFlux (gateway
       REST**      → Service; Admin  reactive), Spring MVC (services)
                    reads, reports,  
                        queries      

   **Asynchronous  Service → Kafka → Apache Kafka (Confluent 7.6.0).
      Event**           Service           Topics: otp-generated,
                    (notifications,  stock-low, po-sent, po-received,
                     audit trail)          challan-dispatched,
                                             challan-received

     **Service     Gateway → Eureka   Netflix Eureka Server + Spring
    Discovery**    → resolve service        Cloud LoadBalancer
                       hostname      

  **Config Pull**   All services →      Spring Cloud Config + Git
                    Config Server →              backend
                       Git repo      

      **Cache       JWT blacklist,   Redis 7.2 via Spring Data Redis
    Read/Write**    OTP, rate limit  
                       counters      
  ---------------- ----------------- --------------------------------

**3.3 Architectural Patterns Applied**

  ------------------- ----------------------------------------------
      **Pattern**                 **Application in CMS**

    **API Gateway**      Spring Cloud Gateway routes all traffic,
                       applies JWT auth, rate limiting, correlation
                        ID injection, and circuit breaking before
                                 forwarding to services.

    **Event-Driven      State-changing operations in store-service
    Architecture**           publish Kafka events consumed by
                       notification-service and audit-service. This
                           decouples operational services from
                                 cross-cutting concerns.

   **CQRS (Light)**           Ledger tables (storedb.ledger,
                                kitchendb.kitchen_ledger,
                        canteendb.canteen_ledger) are append-only
                        write models. Reports and stock views are
                             separate read-optimized queries.

    **Saga Pattern      Multi-step workflows (PO creation → send →
      (Manual)**         receive; challan dispatch → receive) are
                         implemented as sequential state machine
                       transitions with explicit status columns and
                                  compensating actions.

  **Circuit Breaker**     Resilience4j circuit breakers wrap all
                       gateway-to-service calls. Open state returns
                            503 instead of cascading failures.

  **Sidecar / Shared    common-security JAR (shared library, not a
       Library**        service) provides JwtAuthenticationFilter,
                             RateLimiterService, OtpService,
                          TokenBlacklistService to all services.
                        Eliminates cross-cutting code duplication.

     **Repository     All services use Spring Data JPA (PostgreSQL)
       Pattern**       or Spring Data MongoDB repositories. Service
                           layers are isolated from persistence
                                        mechanics.

      **Outbox /       Kafka events are published after successful
     Transactional     database commits. Services do not publish to
      Messaging**        Kafka inside a transaction (risk-managed
                      through at-least-once delivery and idempotent
                                       consumers).
  ------------------- ----------------------------------------------

**4. COMPONENT ARCHITECTURE DIAGRAM**

**4.1 Component Overview**

The diagram below shows all system components, their ports, their
databases, and the inter-component communication flows. Infrastructure
components (Eureka, Config Server, Kafka, Redis, SMTP) are shown
alongside the application microservices.

+----------------------------------------------------------------------------------+
| ╔══════════════════════════════════════════════════════════════════════════════╗ |
|                                                                                  |
| ║ CMS COMPONENT ARCHITECTURE ║                                                   |
|                                                                                  |
| ╚══════════════════════════════════════════════════════════════════════════════╝ |
|                                                                                  |
| ┌─────────────────────────────────────────────────────────────────────────┐      |
|                                                                                  |
| │ CLIENT LAYER │                                                                 |
|                                                                                  |
| │ React 18 + TypeScript + Ant Design 5.x (port 3000) │                           |
|                                                                                  |
| │ Zustand \| Axios \| React Router v6 \| PrivateRoute/RoleRoute │                |
|                                                                                  |
| └──────────────────────────────┬──────────────────────────────────────────┘      |
|                                                                                  |
| │ HTTPS /api/v1/\*                                                               |
|                                                                                  |
| ▼                                                                                |
|                                                                                  |
| ┌──────────────────────────────────────────────────────────────────────────┐     |
|                                                                                  |
| │ SPRING CLOUD GATEWAY (port 8080) │                                             |
|                                                                                  |
| │ JwtAuthFilter \| RateLimiter \| CorrelationIdFilter \| CircuitBreaker │        |
|                                                                                  |
| │ Routes via Eureka service discovery │                                          |
|                                                                                  |
| └────┬──────────┬──────────┬──────────┬──────────┬──────────┬────────────┘       |
|                                                                                  |
| │ │ │ │ │ │                                                                      |
|                                                                                  |
| ▼ ▼ ▼ ▼ ▼ ▼                                                                      |
|                                                                                  |
| ┌─────────┐ ┌───────┐ ┌───────┐ ┌───────┐ ┌───────┐ ┌───────┐                    |
|                                                                                  |
| │ user │ │ store │ │kitchen│ │canteen│ │ notif │ │ audit │                       |
|                                                                                  |
| │ :8081 │ │ :8082 │ │ :8084 │ │ :8085 │ │ :8083 │ │ :8086 │                      |
|                                                                                  |
| └────┬────┘ └───┬───┘ └───┬───┘ └───┬───┘ └───┬───┘ └───┬───┘                    |
|                                                                                  |
| │ │ │ │ │ │                                                                      |
|                                                                                  |
| userdb storedb kitchendb canteendb notification auditdb                          |
|                                                                                  |
| (PG 16) (PG 16) (PG 16) (PG 16) db (Mongo) (Mongo)                               |
|                                                                                  |
| ┌──────────────────────────────────────────────────────────────────────────┐     |
|                                                                                  |
| │ INFRASTRUCTURE LAYER │                                                         |
|                                                                                  |
| │ │                                                                              |
|                                                                                  |
| │ Eureka Server :8761 Config Server :8888 Redis :6379 │                          |
|                                                                                  |
| │ Kafka Broker :9092 Zookeeper :2181 SMTP Server │                               |
|                                                                                  |
| └──────────────────────────────────────────────────────────────────────────┘     |
|                                                                                  |
| KAFKA TOPICS (store-service → Kafka → notification-service / audit-service):     |
|                                                                                  |
| otp-generated \| stock-low \| po-sent \| po-received                             |
|                                                                                  |
| challan-dispatched \| challan-received \| payment-completed (planned)            |
+----------------------------------------------------------------------------------+

**4.2 Service Component Details**

  -------------------------- ---------- ---------------- ------------ ------------------------------
         **Service**          **Port**       **DB**      **DB Type**       **Responsibilities**

   **spring-cloud-gateway**     8080          ---            ---       API routing, JWT auth, rate
                                                                       limiting, circuit breaking,
                                                                           CORS, correlation ID

       **user-service**         8081         userdb       PostgreSQL   User CRUD, BCrypt auth, OTP
                                                              16        generation/validation via
                                                                        Redis, JWT issuance, token
                                                                          refresh, blacklisting

      **store-service**         8082        storedb       PostgreSQL  Item/supplier/category master,
                                                              16           stock management, PO
                                                                      lifecycle, challan lifecycle,
                                                                         ledger, Kafka publishing
                                                                        Days-of-stock calculation
                                                                      (7-day rolling avg). Day Book
                                                                       (item-wise daily register).
                                                                       Store Production module: BOM
                                                                      management, production orders,
                                                                       semi-finished stock tracking
                                                                      (separate from kitchen-service
                                                                       recipe engine). Consolidated
                                                                            stock view (raw +
                                                                             locked-in-WIP).

   **notification-service**     8083     notificationdb  MongoDB 7.0      Kafka consumer for all
                                                                           notification topics,
                                                                      JavaMailSender email dispatch,
                                                                      retry logic, notification log
                                                                               persistence

     **kitchen-service**        8084       kitchendb      PostgreSQL  Recipe management, production
                                                              16         order lifecycle, kitchen
                                                                       stock, kitchen ledger, batch
                                                                               distribution

     **canteen-service**        8085       canteendb      PostgreSQL   Menu management, preparation
                                                              16      orders, finished goods stock,
                                                                      consumption/wastage recording,
                                                                      daily reports, canteen ledger

      **audit-service**         8086        auditdb      MongoDB 7.0   Kafka consumer for all audit
                                                                        events from all services,
                                                                           immutable audit log
                                                                      persistence, 90-day TTL, read
                                                                                   APIs

     **account-service**        8087       accountdb      PostgreSQL    Supplier bill management,
                                                         16 (PLANNED)   payment recording, vendor
                                                                      ledger --- not yet implemented

      **eureka-server**         8761          ---         In-memory   Service registry. All services
                                                                       register on startup and poll
                                                                             for peer health.

      **config-server**         8888          ---            Git      Centralized configuration. All
                                                          (external)     services pull config at
                                                                         startup via Spring Cloud
                                                                                 Config.
  -------------------------- ---------- ---------------- ------------ ------------------------------

**5. KEY DATA FLOW DIAGRAMS**

**5.1 Authentication Flow (Two-Factor: Password + OTP)**

+-----------------------------------------------------------------+
| Browser Gateway user-service Redis Email (SMTP)                 |
|                                                                 |
| │ │ │ │ │                                                       |
|                                                                 |
| │ POST /auth/login │ │ │ │                                      |
|                                                                 |
| │ {email,password} ──►│ │ │ │                                   |
|                                                                 |
| │ │──validateJWT skip─────►│ │ │                                |
|                                                                 |
| │ │ forward request │ │ │                                       |
|                                                                 |
| │ │ │──BCrypt.verify() │ │                                      |
|                                                                 |
| │ │ │──generate 6-digit OTP │                                   |
|                                                                 |
| │ │ │──SET otp:{email} ──►│ TTL=300s │                          |
|                                                                 |
| │ │ │──publish Kafka: otp-generated │                           |
|                                                                 |
| │◄───────────────────│◄─ 200 {otpExpiry} ────│ │ │              |
|                                                                 |
| │ │ │ │ notification-svc │                                      |
|                                                                 |
| │ │ │ │ consumes Kafka ──► │                                    |
|                                                                 |
| │ │ │ │ sends OTP email │                                       |
|                                                                 |
| │ │ │ │ ◄───│                                                   |
|                                                                 |
| │ POST /auth/verify-otp │ │ │                                   |
|                                                                 |
| │ {email, otp} ──────►│──────────────────────►│ │ │             |
|                                                                 |
| │ │ │──GET otp:{email} ──►│ │                                   |
|                                                                 |
| │ │ │◄── stored OTP ──────│ │                                   |
|                                                                 |
| │ │ │──compare OTP │ │                                          |
|                                                                 |
| │ │ │──DEL otp:{email} ──►│ │                                   |
|                                                                 |
| │ │ │──sign JWT (HS256) │ │                                     |
|                                                                 |
| │ │ │──set refresh cookie │ │                                   |
|                                                                 |
| │◄───────────────────│◄─ 200 {accessToken} ─│ │ │               |
|                                                                 |
| │ │ Set-Cookie: refresh│ │ │                                    |
+-----------------------------------------------------------------+

**5.2 Purchase Order Flow (Full Lifecycle)**

+-----------------------------------------------------------------+
| Store Mgr (Browser) Gateway store-service storedb Kafka         |
| notif-svc audit-svc                                             |
|                                                                 |
| │ │ │ │ │ │ │                                                   |
|                                                                 |
| POST /purchase-orders │ │ │ │ │ │                               |
|                                                                 |
| (DRAFT creation) ─────►──────────────► │ │ │ │                  |
|                                                                 |
| │ │──INSERT PO ───►│ │ │ │                                      |
|                                                                 |
| │◄─ 201 PO ────│◄── PO id ─────│ │ │ │                          |
|                                                                 |
| │ │ │ │ │ │                                                     |
|                                                                 |
| PATCH /po/{id}/send │ │ │ │ │ │                                 |
|                                                                 |
| ─────────────────────►──────────────► │ │ │ │                   |
|                                                                 |
| │ │──UPDATE status DRAFT→SENT │ │ │                             |
|                                                                 |
| │ │──INSERT ledger no action ───►│ │ │                          |
|                                                                 |
| │ │──publish po-sent ────────────►────────────► │               |
|                                                                 |
| │ │──publish audit:PO_SENT ──────►────────────────────► │       |
|                                                                 |
| │◄─ 200 sent ──│ │ notif sends audit │                          |
|                                                                 |
| │ │ │ email to logs │                                           |
|                                                                 |
| │ │ │ supplier event │                                          |
|                                                                 |
| PATCH /po/{id}/receive │ │ │ │ │                                |
|                                                                 |
| {receivedLines} ──────►──────────────► │ │ │ │                  |
|                                                                 |
| │ │──UPDATE received_qty │ │ │                                  |
|                                                                 |
| │ │──UPDATE stock quantity ──────►│ │ │                         |
|                                                                 |
| │ │──INSERT ledger (IN) ─────────►│ │ │                         |
|                                                                 |
| │ │──UPDATE weighted_avg_price ───►│ │ │                        |
|                                                                 |
| │ │──INSERT item_price_history ───►│ │ │                        |
|                                                                 |
| │ │──publish po-received ─────────►────────────► │              |
|                                                                 |
| │◄─ 200 GRN ───│ │ │ │ │                                        |
+-----------------------------------------------------------------+

**5.3 Daily Report Submission & Approval Flow**

+-----------------------------------------------------------------+
| Canteen Mgr Gateway canteen-service canteendb Admin (Browser)   |
|                                                                 |
| │ │ │ │ │                                                       |
|                                                                 |
| POST /daily-reports/generate │ │ │                              |
|                                                                 |
| {canteenId, date} ────────►────────────────────► │ │            |
|                                                                 |
| │ │──query consumption for today │                              |
|                                                                 |
| │ │──query wastage for today ───► │                             |
|                                                                 |
| │ │──query preparation orders for today │                       |
|                                                                 |
| │ │──compute line items per menu item │                         |
|                                                                 |
| │ │──INSERT daily_report (DRAFT) ────────►│                     |
|                                                                 |
| │◄─ 201 {reportId} ─│ │ │                                       |
|                                                                 |
| │ │ │ │                                                         |
|                                                                 |
| PUT /daily-reports/{id} │ │ │ │                                 |
|                                                                 |
| {remarks: \'\...\'} ─────────►────────────────────► │ │         |
|                                                                 |
| │ │──UPDATE remarks ─────────────────────►│                     |
|                                                                 |
| │◄─ 200 updated ────│ │ │                                       |
|                                                                 |
| │ │ │ │                                                         |
|                                                                 |
| PATCH /daily-reports/{id}/submit │ │ │                          |
|                                                                 |
| ──────────────────────────►────────────────────► │ │            |
|                                                                 |
| │ │──UPDATE status DRAFT→SUBMITTED │                            |
|                                                                 |
| │◄─ 200 submitted ──│ │ │                                       |
|                                                                 |
| │ │ │ │                                                         |
|                                                                 |
| │ │ │ GET /daily-reports                                        |
|                                                                 |
| │ │ │ ?status=SUBMITTED◄─                                       |
|                                                                 |
| │ │◄────────────────────────────────────── │                    |
|                                                                 |
| │ │──UPDATE status SUBMITTED→APPROVED │                         |
|                                                                 |
| │ │──or REJECTED with rejectionReason │                         |
|                                                                 |
| │ │──UPDATE approved_by, approved_at ────►│                     |
+-----------------------------------------------------------------+

**6. DEPLOYMENT ARCHITECTURE**

**6.1 Deployment Overview**

The CMS uses a containerized deployment model. Each microservice is
packaged as a Docker image and orchestrated via Docker Compose in
development and test environments. Production deployment targets a
container orchestration platform (Kubernetes or Docker Swarm).
Infrastructure services (PostgreSQL, MongoDB, Redis, Kafka, Zookeeper)
run as Docker containers in non-production and as managed cloud services
in production.

**6.2 Development Environment Topology**

+------------------------------------------------------------------------------+
| ╔══════════════════════════════════════════════════════════════════════════╗ |
|                                                                              |
| ║ DEVELOPMENT ENVIRONMENT (Docker Compose) ║                                 |
|                                                                              |
| ╚══════════════════════════════════════════════════════════════════════════╝ |
|                                                                              |
| ┌─────────────────────┐ ┌─────────────────────────────────────────┐          |
|                                                                              |
| │ DEVELOPER LAPTOP │ │ DOCKER COMPOSE NETWORK │                              |
|                                                                              |
| │ │ │ │                                                                      |
|                                                                              |
| │ React App :3000 │─────► gateway :8080 │                                    |
|                                                                              |
| │ (npm run start) │ │ eureka-server :8761 │                                  |
|                                                                              |
| │ │ │ config-server :8888 │                                                  |
|                                                                              |
| │ IDE (IntelliJ / │ │ user-service :8081 │                                   |
|                                                                              |
| │ VS Code) │ │ store-service :8082 │                                         |
|                                                                              |
| │ │ │ notification-svc :8083 │                                               |
|                                                                              |
| │ Maven / Gradle │ │ kitchen-service :8084 │                                 |
|                                                                              |
| │ build tools │ │ canteen-service :8085 │                                    |
|                                                                              |
| │ │ │ audit-service :8086 │                                                  |
|                                                                              |
| └─────────────────────┘ │ │                                                  |
|                                                                              |
| │ postgres-userdb :5432 │                                                    |
|                                                                              |
| │ postgres-storedb :5433 │                                                   |
|                                                                              |
| │ postgres-kitchendb :5434 │                                                 |
|                                                                              |
| │ postgres-canteendb :5435 │                                                 |
|                                                                              |
| │ mongodb :27017 │                                                           |
|                                                                              |
| │ redis :6379 │                                                              |
|                                                                              |
| │ kafka :9092 │                                                              |
|                                                                              |
| │ zookeeper :2181 │                                                          |
|                                                                              |
| │ mailhog (SMTP mock):8025 (UI: 8026) │                                      |
|                                                                              |
| └─────────────────────────────────────────┘                                  |
+------------------------------------------------------------------------------+

**6.3 Production Environment Topology**

+------------------------------------------------------------------------------+
| ╔══════════════════════════════════════════════════════════════════════════╗ |
|                                                                              |
| ║ PRODUCTION ENVIRONMENT ║                                                   |
|                                                                              |
| ╚══════════════════════════════════════════════════════════════════════════╝ |
|                                                                              |
| Internet / Intranet                                                          |
|                                                                              |
| │                                                                            |
|                                                                              |
| ▼                                                                            |
|                                                                              |
| ┌─────────────────────────────────────────────────────────────────────┐      |
|                                                                              |
| │ LOAD BALANCER / REVERSE PROXY (Nginx) │                                    |
|                                                                              |
| │ TLS termination \| Port 443 → 8080 │                                       |
|                                                                              |
| └──────────────────────────┬──────────────────────────────────────────┘      |
|                                                                              |
| │                                                                            |
|                                                                              |
| ┌───────────────────┼───────────────────┐                                    |
|                                                                              |
| ▼ ▼ ▼                                                                        |
|                                                                              |
| ┌──────────────┐ ┌──────────────┐ ┌──────────────┐                           |
|                                                                              |
| │ Gateway │ │ Gateway │ │ Gateway │ (3 replicas)                             |
|                                                                              |
| │ Instance 1 │ │ Instance 2 │ │ Instance 3 │                                 |
|                                                                              |
| └──────┬───────┘ └──────┬───────┘ └──────┬───────┘                           |
|                                                                              |
| └─────────────────┼──────────────────┘                                       |
|                                                                              |
| │ (Eureka round-robin)                                                       |
|                                                                              |
| ┌──────────┬───────────┼──────────┬───────────┬──────────┐                   |
|                                                                              |
| ▼ ▼ ▼ ▼ ▼ ▼                                                                  |
|                                                                              |
| user-svc store-svc kitchen-svc canteen-svc notif-svc audit-svc               |
|                                                                              |
| (2 rep) (2 rep) (2 rep) (2 rep) (2 rep) (2 rep)                              |
|                                                                              |
| │ │ │ │ │ │                                                                  |
|                                                                              |
| userdb storedb kitchendb canteendb notification auditdb                      |
|                                                                              |
| PG 16 PG 16 PG 16 PG 16 db (Mongo) (Mongo)                                   |
|                                                                              |
| SHARED INFRASTRUCTURE:                                                       |
|                                                                              |
| ┌──────────────────────────────────────────────────────────┐                 |
|                                                                              |
| │ Eureka (HA pair) \| Config Server \| Redis Cluster │                       |
|                                                                              |
| │ Kafka Cluster (3 brokers) \| Zookeeper (3 nodes) │                         |
|                                                                              |
| │ ELK Stack (Elasticsearch + Logstash + Kibana) │                            |
|                                                                              |
| └──────────────────────────────────────────────────────────┘                 |
+------------------------------------------------------------------------------+

**6.4 Docker Compose Service Configuration (Summary)**

+-----------------------------------------------------------------+
| \# docker-compose.yml (excerpt --- key services)                |
|                                                                 |
| version: \'3.8\'                                                |
|                                                                 |
| services:                                                       |
|                                                                 |
| eureka-server:                                                  |
|                                                                 |
| image: cms/eureka-server:latest                                 |
|                                                                 |
| ports: \[\'8761:8761\'\]                                        |
|                                                                 |
| healthcheck:                                                    |
|                                                                 |
| test: \[\"CMD\", \"curl\", \"-f\",                              |
| \"http://localhost:8761/actuator/health\"\]                     |
|                                                                 |
| interval: 10s retries: 5                                        |
|                                                                 |
| config-server:                                                  |
|                                                                 |
| image: cms/config-server:latest                                 |
|                                                                 |
| ports: \[\'8888:8888\'\]                                        |
|                                                                 |
| environment:                                                    |
|                                                                 |
| GIT_URI: https://github.com/cms-org/cms-config.git              |
|                                                                 |
| depends_on: \[eureka-server\]                                   |
|                                                                 |
| gateway:                                                        |
|                                                                 |
| image: cms/gateway:latest                                       |
|                                                                 |
| ports: \[\'8080:8080\'\]                                        |
|                                                                 |
| depends_on: \[eureka-server, config-server, redis\]             |
|                                                                 |
| user-service:                                                   |
|                                                                 |
| image: cms/user-service:latest                                  |
|                                                                 |
| ports: \[\'8081:8081\'\]                                        |
|                                                                 |
| environment:                                                    |
|                                                                 |
| SPRING_DATASOURCE_URL:                                          |
| jdbc:postgresql://postgres-userdb:5432/userdb                   |
|                                                                 |
| SPRING_REDIS_HOST: redis                                        |
|                                                                 |
| SPRING_KAFKA_BOOTSTRAP_SERVERS: kafka:9092                      |
|                                                                 |
| depends_on: \[postgres-userdb, redis, kafka, eureka-server,     |
| config-server\]                                                 |
|                                                                 |
| postgres-userdb:                                                |
|                                                                 |
| image: postgres:16                                              |
|                                                                 |
| environment:                                                    |
|                                                                 |
| POSTGRES_DB: userdb POSTGRES_USER: cms_user POSTGRES_PASSWORD:  |
| \<secret\>                                                      |
|                                                                 |
| volumes: \[\'userdb_data:/var/lib/postgresql/data\'\]           |
|                                                                 |
| kafka:                                                          |
|                                                                 |
| image: confluentinc/cp-kafka:7.6.0                              |
|                                                                 |
| environment:                                                    |
|                                                                 |
| KAFKA_ZOOKEEPER_CONNECT: zookeeper:2181                         |
|                                                                 |
| KAFKA_ADVERTISED_LISTENERS: PLAINTEXT://kafka:9092              |
|                                                                 |
| KAFKA_AUTO_CREATE_TOPICS_ENABLE: \'true\'                       |
+-----------------------------------------------------------------+

**7. INTEGRATION ARCHITECTURE**

**7.1 Kafka Integration Design**

Kafka (Confluent 7.6.0) is the asynchronous messaging backbone.
Producers publish domain events after successful database commits.
Consumers process events independently. The audit-service and
notification-service consume from all topics.

  ------------------------------ ----------------- ----------------------- ----------------------- ----------------------
            **Topic**              **Producer**        **Consumer(s)**           **Trigger**       **Payload Key Fields**

          otp-generated            user-service     notification-service    OTP created for login  email, otp, expiresAt

            stock-low              store-service    notification-service,     Stock drops below      itemId, itemName,
                                                        audit-service           reorder level           locationId,
                                                                                                        currentQty,
                                                                                                        reorderLevel

             po-sent               store-service    notification-service,     PO status → SENT        poId, poNumber,
                                                        audit-service                                   supplierId,
                                                                                                       supplierEmail,
                                                                                                        totalAmount

           po-received             store-service    notification-service,       GRN recorded          poId, poNumber,
                                                        audit-service                              receivedBy, lines\[\]

        challan-dispatched         store-service    notification-service,  Challan dispatched from       challanId,
                                                        audit-service              source              challanNumber,
                                                                                                     sourceLocationId,
                                                                                                      destLocationId,
                                                                                                         lines\[\]

         challan-received          store-service    notification-service,    Challan received at         challanId,
                                                        audit-service            destination           challanNumber,
                                                                                                        receivedBy,
                                                                                                       shortages\[\]

        payment-completed         account-service   notification-service,     Payment recorded       paymentId, billId,
                                     (PLANNED)          audit-service           against bill           amount, paidBy

    store-production-completed     store-service    notification-service,  Production order status    orderId, bomId,
                                                        audit-service            → COMPLETED           outputItemId,
                                                                                                   outputQty, locationId,
                                                                                                    rawItemsConsumed\[\]

   store-production-transferred    store-service    notification-service,    Semi-finished stock   orderId, outputItemId,
                                                        audit-service          fully moved via        transferredQty,
                                                                              Transfer Challan         destLocationId
                                                                            (is_transferred=TRUE)  
  ------------------------------ ----------------- ----------------------- ----------------------- ----------------------

**7.2 Kafka Configuration**

+-----------------------------------------------------------------+
| \# Producer configuration (all services):                       |
|                                                                 |
| spring.kafka.producer.bootstrap-servers: kafka:9092             |
|                                                                 |
| spring.kafka.producer.key-serializer: StringSerializer          |
|                                                                 |
| spring.kafka.producer.value-serializer: JsonSerializer          |
|                                                                 |
| spring.kafka.producer.acks: all \# Wait for all in-sync         |
| replicas                                                        |
|                                                                 |
| spring.kafka.producer.retries: 3 \# Retry up to 3 times on      |
| transient failures                                              |
|                                                                 |
| \# Consumer configuration (notification-service,                |
| audit-service):                                                 |
|                                                                 |
| spring.kafka.consumer.bootstrap-servers: kafka:9092             |
|                                                                 |
| spring.kafka.consumer.group-id: notification-service \# or:     |
| audit-service                                                   |
|                                                                 |
| spring.kafka.consumer.auto-offset-reset: earliest               |
|                                                                 |
| spring.kafka.consumer.key-deserializer: StringDeserializer      |
|                                                                 |
| spring.kafka.consumer.value-deserializer: JsonDeserializer      |
|                                                                 |
| spring.kafka.consumer.enable-auto-commit: false                 |
|                                                                 |
| \# Topic configuration (auto-created in dev; pre-created in     |
| prod):                                                          |
|                                                                 |
| \# Partitions: 3 \| Replication factor: 3 (production cluster)  |
+-----------------------------------------------------------------+

**7.3 Redis Integration Design**

  ------------------------- ------------ ---------------------------------
    **Redis Key Pattern**     **TTL**           **Purpose & Owner**

         otp:{email}        300 seconds   Stores 6-digit OTP. Created by
                              (5 min)    user-service on login. Deleted on
                                              successful verify-otp.
                                             Auto-expires if not used.

       blacklist:{jti}       Remaining    JWT blacklist entry. Created by
                             token TTL    user-service on logout. Gateway
                                           checks this on every request.
                                           Auto-expires with the token.

   blacklist:user:{userId}      ---         (Optional) Force-logout all
                                          sessions for a user. ROLE_ADMIN
                                         can revoke all tokens for a user.

       rate:login:{ip}       60 seconds      Login rate limit counter.
                              sliding    Incremented per request. Blocked
                                           at 5/min. TTL resets on each
                                                    increment.

      rate:otp:{email}      300 seconds   OTP request rate limit. Blocked
                              sliding       at 3 requests / 5 minutes.

      rate:api:{userId}      60 seconds     General API rate limit per
                              sliding     authenticated user. Blocked at
                                              100 requests / minute.
  ------------------------- ------------ ---------------------------------

**7.4 Spring Cloud Config Integration**

All application configuration (database URLs, Kafka addresses, JWT
secrets, mail credentials) is stored in a private Git repository. The
Config Server (port 8888) serves configuration at startup. Services use
Spring Cloud Config Client and set
spring.config.import=configserver:http://config-server:8888.

+-----------------------------------------------------------------+
| \# Config server bootstrap (config-server/application.yml):     |
|                                                                 |
| spring.cloud.config.server.git.uri:                             |
| https://github.com/cms-org/cms-config.git                       |
|                                                                 |
| spring.cloud.config.server.git.default-label: main              |
|                                                                 |
| spring.cloud.config.server.git.clone-on-start: true             |
|                                                                 |
| \# Each service resolves: /{service-name}/{profile}             |
|                                                                 |
| \# e.g.: GET /user-service/production → returns user-service\'s |
| production config                                               |
|                                                                 |
| \# Secrets (JWT secret, DB passwords) stored as encrypted       |
| values:                                                         |
|                                                                 |
| \# {cipher}AQA8r9K2m\... (encrypted with Config Server\'s       |
| symmetric key)                                                  |
+-----------------------------------------------------------------+

**8. NON-FUNCTIONAL REQUIREMENTS --- ARCHITECTURAL COMPLIANCE**

**8.1 Performance**

  ------------------- --------------------- -------------------------
        **NFR**            **Target**            **Architectural
                                                   Mechanism**

  **API Response Time \< 500ms for all read    HikariCP connection
        (P95)**             endpoints       pooling (max 10/service),
                                             indexed queries, Redis
                                               caching for static
                                                     lookups

  **API Response Time   \< 2 seconds for      Optimistic locking on
        (P95)**       write endpoints with   stock table, indexed FK
                          stock updates         joins, single DB
                                              transaction per write

     **Concurrent      50 concurrent users    Horizontal scaling of
        Users**             (Phase 1)         gateway and services.
                                             Each service stateless
                                            (JWT auth, no server-side
                                                    session).

    **Throughput**     200 API requests /   Spring WebFlux (reactive)
                      second across system   gateway, HikariCP pool,
                                            Kafka async offloading of
                                               notification/audit

   **Database Query     \< 100ms for all    Composite indexes on all
        Time**           indexed queries      FK columns and common
                                            filter patterns. EXPLAIN
                                              ANALYZE reviewed for
                                                critical queries.
  ------------------- --------------------- -------------------------

**8.2 Security**

  -------------------- ----------------------------------------------
  **Security Control**               **Implementation**

   **Authentication**     Two-factor: BCrypt password (cost 12) +
                       6-digit email OTP. JWT HS256, 15-minute access
                                token, 7-day refresh token.

   **Authorization**   Role-based via Spring Security \@PreAuthorize.
                        Six roles with strict permission boundaries.
                               Admin cannot self-modify role.

      **Transport      HTTPS/TLS at Nginx reverse proxy. All internal
       Security**       service communication within private Docker
                             network (plaintext acceptable for
                                      intranet-only).

   **Token Security**      JWT blacklisting on logout via Redis.
                         Force-logout capability. Refresh tokens in
                         httpOnly, Secure, SameSite=Strict cookies.

   **Rate Limiting**        Redis Lua scripts for atomic counter
                        increment. Per-IP login limiting, per-email
                            OTP limiting, per-user API limiting.

  **Input Validation**      Bean Validation (Jakarta Validation)
                       annotations on all DTOs. Custom validators for
                       business constraints (e.g., role values, UUID
                                         formats).

        **Secret         No secrets in source code. All secrets in
      Management**     Spring Cloud Config (encrypted with {cipher}).
                              Env vars for Config Server key.

    **Audit Trail**            Immutable audit log in MongoDB
                           (audit-service). Every state-changing
                       operation publishes a Kafka event captured as
                              audit record. 90-day retention.

        **CORS**         Gateway-level CORS policy: allow only the
                          React app origin (localhost:3000 in dev,
                       cms.org in prod). Disallow all other origins.
  -------------------- ----------------------------------------------

**8.3 Scalability & Availability**

  ------------------- ----------------------------------------------
      **Concern**                  **Design Decision**

     **Horizontal       All microservices are stateless. Scale by
       Scaling**       adding replicas. Eureka performs round-robin
                        load balancing. Redis and Kafka are shared
                                       externally.

      **Database      PgBouncer connection pooler in production (not
       Scaling**         in dev Docker Compose). PostgreSQL read
                        replicas for reporting queries in Phase 2.

       **Circuit           Resilience4j circuit breaker on all
      Breaking**       gateway-to-service routes. 50% failure rate
                            threshold, 30s wait, 503 fallback.

   **Health Checks**   Spring Boot Actuator /actuator/health on all
                       services. Kubernetes liveness and readiness
                      probes configured. Docker Compose healthcheck
                                blocks dependent startup.

    **Availability     99.9% (Phase 1). Achievable with 2 replicas
       Target**         per service and managed DB infrastructure.
                              Outage budget: 8.7 hours/year.
  ------------------- ----------------------------------------------

  ---------------- ---------------- ---------------- ----------------
  **Prepared By**  **Reviewed By**  **Approved By**      **Date**

  CMS Architecture     Solution     Project Sponsor     June 2026
        Team          Architect                      
  ---------------- ---------------- ---------------- ----------------
