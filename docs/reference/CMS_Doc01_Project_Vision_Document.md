**CANTEEN MANAGEMENT SYSTEM**

**PROJECT VISION DOCUMENT**

Version 1.2 \| June 2026 \| Confidential

**Document Control**

  -----------------------------------------------------
  **Project**       Canteen Management System (CMS)
  ----------------- -----------------------------------
  **Document**      Project Vision Document

  **Version**       1.0 (Scalability, Flows, Team,
                    Timeline Added)

  **Author**        CMS Architecture Team

  **Status**        Approved

  **Audience**      Stakeholders, Architecture Board,
                    Development Team
  -----------------------------------------------------

**Revision History**

  ------------------------------------------------------------
  **Version**   **Date**   **Change**        **Author**
  ------------- ---------- ----------------- -----------------
  1.0           Jun 2026   Initial version   Architecture Team

  ------------------------------------------------------------

# Table of Contents

[Table of Contents [2](#table-of-contents)](#table-of-contents)

[1. Executive Summary [4](#executive-summary)](#executive-summary)

[1.1 System at a Glance [4](#system-at-a-glance)](#system-at-a-glance)

[2. Project Background [5](#project-background)](#project-background)

[2.1 Current State (As-Is)
[5](#current-state-as-is)](#current-state-as-is)

[2.2 Desired State (To-Be)
[5](#desired-state-to-be)](#desired-state-to-be)

[3. Business Problem [6](#business-problem)](#business-problem)

[4. Objectives [7](#objectives)](#objectives)

[4.1 Primary Objectives [7](#primary-objectives)](#primary-objectives)

[4.2 Secondary Objectives
[7](#secondary-objectives)](#secondary-objectives)

[5. Expected Benefits [8](#expected-benefits)](#expected-benefits)

[6. Success Metrics [9](#success-metrics)](#success-metrics)

[7. Stakeholders [10](#stakeholders)](#stakeholders)

[8. Project Scope [11](#project-scope)](#project-scope)

[8.1 In Scope [11](#in-scope)](#in-scope)

[8.1.1 User Management (user-service, port 8081)
[11](#user-management-user-service-port-8081)](#user-management-user-service-port-8081)

[8.1.2 Store Management (store-service, port 8082)
[11](#store-management-store-service-port-8082)](#store-management-store-service-port-8082)

[8.1.3 Kitchen Management (kitchen-service, port 8084)
[11](#kitchen-management-kitchen-service-port-8084)](#kitchen-management-kitchen-service-port-8084)

[8.1.4 Canteen Management (canteen-service, port 8085)
[11](#canteen-management-canteen-service-port-8085)](#canteen-management-canteen-service-port-8085)

[8.1.5 Accounts Management (account-service, port 8087)
[12](#accounts-management-account-service-port-8087)](#accounts-management-account-service-port-8087)

[8.1.6 Notification Service (notification-service, port 8083)
[12](#notification-service-notification-service-port-8083)](#notification-service-notification-service-port-8083)

[8.1.7 Audit Service (audit-service, port 8086)
[12](#audit-service-audit-service-port-8086)](#audit-service-audit-service-port-8086)

[8.1.8 Infrastructure Services
[12](#infrastructure-services)](#infrastructure-services)

[8.2 Out of Scope (Phase 1)
[12](#out-of-scope-phase-1)](#out-of-scope-phase-1)

[9. Assumptions [14](#assumptions)](#assumptions)

[10. Constraints [15](#constraints)](#constraints)

[11. Risks [16](#risks)](#risks)

[12. Long-term Vision and Scalability
[17](#long-term-vision-and-scalability)](#long-term-vision-and-scalability)

[12.1 Scalability Architecture Decisions
[17](#scalability-architecture-decisions)](#scalability-architecture-decisions)

[12.2 Growth Projections and Capacity Planning
[17](#growth-projections-and-capacity-planning)](#growth-projections-and-capacity-planning)

[12.3 Phase-wise Evolution Roadmap
[18](#phase-wise-evolution-roadmap)](#phase-wise-evolution-roadmap)

[13. Business Flow Diagrams
[19](#business-flow-diagrams)](#business-flow-diagrams)

[13.1 Procurement Flow (Store + Accounts)
[19](#procurement-flow-store-accounts)](#procurement-flow-store-accounts)

[13.2 Transfer Challan Flow (Store + Canteen)
[20](#transfer-challan-flow-store-canteen)](#transfer-challan-flow-store-canteen)

[13.3 Production Flow (Kitchen)
[20](#production-flow-kitchen)](#production-flow-kitchen)

[13.4 Canteen Daily Operations Flow
[22](#canteen-daily-operations-flow)](#canteen-daily-operations-flow)

[13.5 Accounts and Payment Flow
[22](#accounts-and-payment-flow)](#accounts-and-payment-flow)

[14. Team Structure and Resourcing
[24](#team-structure-and-resourcing)](#team-structure-and-resourcing)

[14.1 Core Team [24](#core-team)](#core-team)

[14.2 Functional Team [24](#functional-team)](#functional-team)

[14.3 Support Team [25](#support-team)](#support-team)

[14.4 RACI Matrix [25](#raci-matrix)](#raci-matrix)

[15. Project Timeline and Resource Dependencies
[27](#project-timeline-and-resource-dependencies)](#project-timeline-and-resource-dependencies)

[15.1 Phase 1 Timeline (Months 1-6)
[27](#phase-1-timeline-months-1-6)](#phase-1-timeline-months-1-6)

[15.2 Critical Path [29](#critical-path)](#critical-path)

[15.3 Resource Dependency Matrix
[29](#resource-dependency-matrix)](#resource-dependency-matrix)

[15.4 Key Milestones [29](#key-milestones)](#key-milestones)

# 1. Executive Summary

The Canteen Management System (CMS) is an enterprise-grade,
microservices-based platform designed to digitise and automate the
complete lifecycle of canteen operations across a multi-location
organisation. The system manages procurement, inventory, production,
distribution, consumption, and financial settlement of food items across
a Central Store, Central Kitchen, and multiple Canteen outlets.

CMS replaces manual, paper-based processes with a real-time digital
platform that provides full traceability from raw material procurement
to final meal serving, including supplier bill verification and payment
tracking. The system handles Purchase Orders, Goods Receipt Notes,
Transfer Challans, Production Orders, Kitchen Transfers, Daily
Consumption Reports, Bill Verification, and Payment Processing with
complete audit trails.

The platform is built on Spring Boot 3.3 microservices architecture with
10 independent services, communicating via REST APIs and Apache Kafka
event streaming, backed by PostgreSQL (5 databases), MongoDB (2
databases), and Redis, with centralised configuration, service
discovery, and API gateway routing.

### 1.1 System at a Glance

  -------------------------------------------------------------------
  **Aspect**        **Detail**
  ----------------- -------------------------------------------------
  Architecture      Microservices (10 services)

  Backend           Java 17, Spring Boot 3.3.6, Spring Cloud 2023.0.3

  Frontend          React 18 + TypeScript + Ant Design 5.x

  Databases         PostgreSQL 16 (5 DBs), MongoDB 7.0 (2 DBs), Redis
                    7.2

  Messaging         Apache Kafka (event-driven inter-service
                    communication)

  Auth              JWT (24h expiry) + Redis blacklist + OTP via
                    Kafka email

  Roles             6 roles: Admin, Store Manager, Kitchen Manager,
                    Canteen Manager, Account Manager, User

  Services          user, store, kitchen, canteen, account,
                    notification, audit + gateway, config, discovery

  Deployment Target AWS (ECS/EKS) with Docker containers
  -------------------------------------------------------------------

# 2. Project Background

Large organisations operating multiple canteen facilities face
significant challenges in managing the food supply chain and associated
financial settlements. Current operations rely on manual record-keeping,
phone-based ordering, paper-based challans, disconnected spreadsheets
for inventory tracking, and manual bill reconciliation with suppliers.

### 2.1 Current State (As-Is)

- Raw material procurement handled via phone calls and handwritten
  Purchase Orders

- Stock tracking done on paper registers or disconnected Excel sheets

- Transfer of materials between Central Store and Canteens tracked via
  carbon-copy challans

- No real-time visibility into stock levels across locations

- Production planning based on experience and guesswork, not data

- Wastage tracking is inconsistent and unreliable

- Daily reports compiled manually by each canteen manager

- Supplier bills verified manually by matching paper POs with paper
  invoices

- Payment tracking done in separate Excel sheets with no link to POs or
  GRNs

- Audit trails are incomplete or non-existent

### 2.2 Desired State (To-Be)

- Fully digital procurement with automated PO generation when stock
  falls below reorder levels

- Real-time inventory visibility across all locations (Central Store,
  Kitchen, Canteens)

- Digital Transfer Challans with complete lifecycle tracking (Draft to
  Verified)

- Recipe-based production planning with automatic ingredient deduction

- Automated daily reports with preparation, serving, and wastage
  analytics

- Digital bill verification linking supplier invoice to PO and GRN
  automatically

- Payment approval workflow with complete vendor ledger and payment
  history

- Role-based access control ensuring each user sees only relevant data

- Complete audit trail for every transaction via event-driven logging

# 3. Business Problem

The organisation operates a Central Store, a Central Kitchen, and
multiple Canteen outlets serving thousands of meals daily. The following
business problems drive the need for CMS:

  ---------------------------------------------------------------------------
  **\#**   **Problem**             **Impact**                  **Severity**
  -------- ----------------------- --------------------------- --------------
  P-001    No real-time stock      Over-ordering or stock-outs Critical
           visibility              leading to waste or meal    
                                   disruption                  

  P-002    Paper-based challans    Items dispatched but not    Critical
           lost or delayed         accounted for at            
                                   destination                 

  P-003    No automated reorder    Store Manager discovers     High
           alerts                  shortage only when stock    
                                   runs out                    

  P-004    Manual daily reports    Management cannot trust     High
           are unreliable          consumption and wastage     
                                   data                        

  P-005    No recipe-based         Inconsistent portions,      High
           production planning     ingredient over-use, higher 
                                   costs                       

  P-006    No audit trail for      Cannot investigate          High
           transactions            discrepancies or shortages  

  P-007    No role-based access    Everyone has access to      Medium
           control                 everything or nothing       

  P-008    Supplier performance    Cannot evaluate delivery    Medium
           not tracked             reliability or quality      

  P-009    No inter-canteen        Surplus at one canteen,     Medium
           transfer tracking       shortage at another         

  P-010    Wastage not             Cannot identify patterns or High
           systematically recorded reduce food waste           

  P-011    Manual bill             Overpayment to suppliers,   Critical
           verification is         undetected billing          
           error-prone             discrepancies               

  P-012    No centralised payment  Duplicate payments, missed  Critical
           tracking                payments, no vendor ledger  

  P-013    Bill-to-PO-to-GRN       Finance team spends 2-3     High
           reconciliation is       days per month reconciling  
           manual                                              
  ---------------------------------------------------------------------------

# 4. Objectives

### 4.1 Primary Objectives

  ----------------------------------------------------------------------
  **ID**    **Objective**                       **Measurable Target**
  --------- ----------------------------------- ------------------------
  OBJ-001   Digitise complete food supply chain 100% digital
            from procurement to consumption     transactions within 3
                                                months of go-live

  OBJ-002   Provide real-time inventory         Stock levels updated
            visibility across all locations     within 5 seconds of any
                                                transaction

  OBJ-003   Automate Purchase Order generation  Zero manual PO creation
            on low stock                        for routine reorders

  OBJ-004   Enable recipe-based production with All production orders
            auto ingredient deduction           linked to recipes with
                                                auto stock deduction

  OBJ-005   Implement complete Transfer Challan 100% digital challans
            lifecycle tracking                  with shortage detection
                                                at receipt

  OBJ-006   Enforce role-based access control   6 distinct roles with
            across the platform                 granular permissions per
                                                screen

  OBJ-007   Generate automated daily            Reports auto-generated
            consumption and wastage reports     by 8 PM daily per
                                                canteen

  OBJ-008   Maintain complete audit trail for   Every create, update,
            all transactions                    status change logged
                                                with user and timestamp

  OBJ-009   Automate supplier bill verification 90% of bills
            against PO and GRN                  auto-matched, manual
                                                review only for
                                                discrepancies

  OBJ-010   Implement payment approval workflow Zero duplicate payments,
            with vendor ledger                  complete payment history
                                                per supplier
  ----------------------------------------------------------------------

### 4.2 Secondary Objectives

- Enable supplier performance tracking based on delivery timeliness and
  quality ratings

- Support inter-canteen material transfers with full tracking

- Provide shelf-life tracking for semi-finished and finished goods

- Enable cost analysis per meal and per canteen

- Generate supplier-wise payment aging reports

- Build foundation for future mobile app

# 5. Expected Benefits

  ------------------------------------------------------------------------
  **Category**   **Benefit**                    **Expected Impact**
  -------------- ------------------------------ --------------------------
  Operational    Real-time stock tracking       80% reduction in
                 eliminates manual counting     stock-take time

  Operational    Digital challans eliminate     100% challan
                 paper loss and disputes        accountability

  Financial      Auto-reorder prevents          15-20% reduction in
                 emergency purchases at premium procurement costs
                 prices                         

  Financial      Wastage tracking enables       10-15% reduction in food
                 targeted reduction initiatives wastage

  Financial      Automated bill verification    Estimated 3-5% savings on
                 prevents overpayment           supplier payments

  Financial      Payment tracking eliminates    Zero duplicate or missed
                 duplicate payments             payments

  Compliance     Complete audit trail for every 100% audit readiness
                 transaction                    

  Compliance     Role-based access prevents     Zero unauthorised
                 unauthorised operations        transactions

  Compliance     Bill-PO-GRN three-way matching Full
                 provides financial controls    procurement-to-payment
                                                traceability

  Efficiency     Recipe-based production        Consistent meal quality
                 standardises portion sizes     across canteens

  Efficiency     Automated daily reports save 2 60+ hours saved per month
                 hours per canteen per day      across canteens

  Efficiency     Auto bill matching saves 2-3   80% reduction in
                 days per month for finance     reconciliation effort
                 team                           

  Strategic      Data-driven decisions replace  Accurate demand
                 guesswork                      forecasting within 6
                                                months

  Strategic      Supplier performance data      5-10% cost reduction via
                 enables better negotiation     vendor consolidation
  ------------------------------------------------------------------------

# 6. Success Metrics

The following KPIs will be tracked post go-live to measure project
success:

  ------------------------------------------------------------------------------
  **Metric**     **Current    **Target (3 **Target (6      **Measurement**
                 Baseline**   months)**   months)**        
  -------------- ------------ ----------- ---------------- ---------------------
  Digital        0%           90%         100%             System transactions
  transaction                                              vs total operations
  rate                                                     

  Stock accuracy \~60%        90%         98%              Physical count vs
                 estimated                                 system stock

  Challan        \~15% of     \<5%        \<2%             Shortage reports vs
  dispute rate   challans                                  total challans

  Daily report   Next day 11  Same day 8  Same day 6 PM    Report timestamp in
  submission     AM           PM                           system

  Wastage        Unknown      Tracked,    \<5%             Wastage records vs
  percentage                  \<8%                         total production

  PO cycle time  3-5 days     Same day    Auto-generated   PO creation to
                 manual       digital                      supplier send

  Bill           3-5 days     Same day    Auto-matched 90% Bill receipt to
  verification   manual                                    verification
  time                                                     

  Payment        7-10 days    3 days      Next day after   Verification to
  processing                              approval         payment
  time                                                     

  User adoption  0%           80%         95%              Active users vs total
  rate                                                     registered

  System uptime  N/A          99.5%       99.9%            Monitoring dashboard
  ------------------------------------------------------------------------------

# 7. Stakeholders

  --------------------------------------------------------------------------
  **Stakeholder**     **Role**      **Interest**             **Influence**
  ------------------- ------------- ------------------------ ---------------
  Organisation        Project       Cost reduction,          High
  Management          Sponsor       operational efficiency,  
                                    compliance               

  Central Store       Primary User  Stock visibility, PO     High
  Manager                           automation, challan      
                                    tracking                 

  Central Kitchen     Primary User  Production planning,     High
  Manager                           recipe management,       
                                    ingredient tracking      

  Canteen Managers    Primary Users Daily operations,        Medium
  (multiple)                        preparation, serving,    
                                    wastage reporting        

  Account Managers    Primary Users Bill verification,       High
                                    payment approval, vendor 
                                    ledger                   

  Procurement         Stakeholder   Supplier management, PO  Medium
  Department                        approvals, cost tracking 

  Finance Department  Stakeholder   Cost control, inventory  High
                                    valuation, payment       
                                    oversight, audit         
                                    compliance               

  IT Department       Technical     Infrastructure,          High
                      Owner         security, integration,   
                                    support                  

  Internal Auditors   Compliance    Transaction audit        Medium
                                    trails, payment audit    
                                    trails, data integrity   

  End Consumers       Indirect      Meal availability,       Low
  (Employees)         Users         quality, variety         
  --------------------------------------------------------------------------

# 8. Project Scope

## 8.1 In Scope

### 8.1.1 User Management (user-service, port 8081)

- User registration with email validation

- JWT-based authentication with 24-hour token expiry

- Role-based access control: Admin, Store Manager, Kitchen Manager,
  Canteen Manager, Account Manager, User

- Admin user management: create, edit role, activate/deactivate users

- Password reset via OTP (Redis-backed, 5-minute TTL, Kafka-driven
  email)

- Rate limiting: 5 login attempts per 15 minutes per IP

- Token blacklisting on logout and role change via Redis

- Service health aggregation endpoint for admin dashboard

### 8.1.2 Store Management (store-service, port 8082)

- Item Master with categories, units, reorder levels, and max stock
  thresholds

- Supplier management with contact, banking, GST, and performance
  tracking

- Purchase Order lifecycle: Draft, Sent, Partially Received, Fully
  Received, Cancelled

- Goods Receipt Note (GRN) processing with bill reconciliation

- Transfer Challan lifecycle: Draft, Submitted, Approved, Packing,
  Dispatched, In Transit, Received, Verified

- Real-time stock tracking per item per location with weighted average
  pricing

- Stock Ledger: append-only transaction log for full audit trail

- Item price history tracking per supplier per PO

- Low stock alerts via Kafka to notification-service

- PO events published to Kafka for account-service bill verification

### 8.1.3 Kitchen Management (kitchen-service, port 8084)

- Recipe management with ingredients, quantities, wastage factors, and
  cost estimation

- Production Order lifecycle: Pending, In Progress, Completed,
  Cancelled, Failed

- Production logging: planned vs actual ingredient consumption with
  variance tracking

- Raw material stock per kitchen location (received from Central Store
  via challans)

- Semi-finished goods stock with shelf-life and expiry tracking

- Production Batch distribution to multiple canteen kitchens

- Inter-kitchen transfers with shortage detection

- Kitchen Ledger: append-only transaction log per item per kitchen

### 8.1.4 Canteen Management (canteen-service, port 8085)

- Menu item management with kitchen item linkage

- Preparation Order lifecycle: Pending, In Progress, Completed,
  Cancelled

- Finished goods stock with daily counter reset and shelf-life tracking

- Consumption recording by type (breakfast, lunch, dinner, snacks)

- Wastage recording with mandatory reason capture

- Daily Report generation with preparation, serving, and wastage summary

- Inter-canteen transfers for surplus redistribution

- Canteen Ledger: append-only transaction log per item per canteen

### 8.1.5 Accounts Management (account-service, port 8087)

- Supplier bill entry linked to Purchase Order and Goods Receipt Note

- Three-way matching: Bill amount vs PO amount vs GRN received quantity

- Bill verification workflow: Pending, Under Review, Verified, Disputed,
  Approved, Rejected

- Payment approval workflow: Pending Approval, Approved, Scheduled,
  Paid, Failed

- Payment tracking with payment mode (NEFT, RTGS, Cheque, UPI) and
  reference number

- Vendor Ledger: per-supplier running balance of invoices and payments

- Payment aging report: overdue amounts by 30/60/90 days

- Partial payment support for large invoices

- Kafka consumer for PO Received events from store-service (auto-creates
  pending bill entry)

- Payment events published to Kafka for audit trail

### 8.1.6 Notification Service (notification-service, port 8083)

- Kafka event consumer for stock alerts, PO events, challan events, OTP
  emails, payment events

- SMTP email delivery via Gmail (configurable per environment)

- MongoDB notification log for delivery tracking

### 8.1.7 Audit Service (audit-service, port 8086)

- Kafka event consumer for all business events across all services

- MongoDB-based append-only audit log

- 90-day TTL with automatic cleanup

### 8.1.8 Infrastructure Services

- Service Discovery via Netflix Eureka (port 8761)

- Centralised Configuration via Spring Cloud Config Server (port 8888)

- API Gateway via Spring Cloud Gateway (port 8080) with CORS, routing,
  and Swagger aggregation

- Docker Compose for local infrastructure: PostgreSQL, MongoDB, Redis,
  Kafka, Zookeeper

- Flyway database migrations for schema version control

## 8.2 Out of Scope (Phase 1)

- Mobile application (iOS/Android)

- Self-service kiosk integration

- Integration with bank payment gateway (payments recorded manually)

- Barcode/QR code scanning for stock

- Multi-tenant support (single organisation deployment)

- AI-based demand forecasting

- Integration with ERP, SAP, or Tally

- Kubernetes deployment (planned for Phase 2)

- GST return filing integration

# 9. Assumptions

  ----------------------------------------------------------------------
  **ID**   **Assumption**                          **Impact if Invalid**
  -------- --------------------------------------- ---------------------
  A-001    Organisation has stable internet        Offline mode would
           connectivity across all locations       need to be developed

  A-002    All users (including account managers)  Additional training
           have basic computer literacy            budget required

  A-003    Gmail SMTP is acceptable for            Enterprise email
           transactional emails in Phase 1         gateway integration
                                                   needed

  A-004    PostgreSQL handles the transaction      Database migration to
           volume (estimated 100-500               clustered setup
           transactions/day)                       

  A-005    Central Kitchen produces items          Architecture may need
           distributed to all canteens             peer-to-peer
                                                   production model

  A-006    Single time zone operation (IST)        Timezone handling
                                                   needed in scheduling

  A-007    Existing item and supplier data can be  Data migration
           migrated via seed scripts               tooling needed

  A-008    AWS is the target production deployment Alternative cloud
           platform                                provider setup needed

  A-009    Up to 50 concurrent users in Phase 1    Load testing and
                                                   horizontal scaling
                                                   needed earlier

  A-010    Browser-based access is sufficient (no  Desktop application
           desktop client needed)                  development

  A-011    Payment is recorded in CMS after actual Bank API integration
           bank transfer (no bank integration)     needed for
                                                   auto-reconciliation

  A-012    Account Manager and Store Manager are   Combined role would
           different people (separation of duties) weaken financial
                                                   controls
  ----------------------------------------------------------------------

# 10. Constraints

  -----------------------------------------------------------------------------
  **ID**   **Constraint**              **Type**         **Mitigation**
  -------- --------------------------- ---------------- -----------------------
  C-001    Java 17 and Spring Boot     Technical        Team training on Spring
           3.3.6 as the backend stack                   Boot 3.x if needed

  C-002    React 18 with TypeScript    Technical        Component library
           and Ant Design 5.x for                       limits custom UI
           frontend                                     

  C-003    Budget limited to           Financial        No commercial databases
           open-source technologies                     or middleware
           only                                         

  C-004    Development team size: 2-3  Resource         Phased delivery,
           developers                                   microservices enable
                                                        parallel work

  C-005    Gmail SMTP rate limits (500 Operational      Batch notifications,
           emails/day)                                  upgrade to SES for
                                                        production

  C-006    No existing API or database Integration      Greenfield advantage
           to integrate with                            but no data to migrate

  C-007    Production deployment on    Infrastructure   Docker-first
           AWS (ECS or EKS)                             development ensures
                                                        portability

  C-008    No bank payment gateway     Financial        Manual payment
           integration in Phase 1                       recording with
                                                        reference numbers
  -----------------------------------------------------------------------------

# 11. Risks

  ------------------------------------------------------------------------------------
  **ID**   **Risk**           **Prob.**   **Impact**   **Mitigation Strategy**
  -------- ------------------ ----------- ------------ -------------------------------
  R-001    User resistance to High        High         Phased rollout, training
           digital process                             sessions, champion users per
                                                       location

  R-002    Kafka message loss Med         High         Dead Letter Topics, manual ack,
           during service                              retry with backoff
           downtime                                    

  R-003    Config Server as   Low         Critical     fail-fast with retry, cached
           single point of                             config fallback
           failure                                     

  R-004    JWT secret         Low         Critical     Env var secret, Vault in prod,
           compromise                                  256-bit minimum

  R-005    Database schema    Med         Med          Flyway migrations, validate
           drift between                               mode, no ddl-auto: update
           environments                                

  R-006    Redis              Low         High         Rate limiter fails open, JWT
           unavailability                              works without Redis
           breaks auth flow                            

  R-007    Scope creep from   High        Med          Strict Phase 1 scope, change
           stakeholder                                 request process
           requests                                    

  R-008    Performance        Med         Med          Indexes, pagination, Redis
           degradation with                            caching
           growing data                                

  R-009    SMTP email         Med         Low          Notification log, retry
           delivery failures                           mechanism, fallback alerts

  R-010    Cross-service data Low         High         Idempotent consumers,
           inconsistency via                           correlation ID, audit replay
           Kafka                                       

  R-011    Duplicate payments Med         High         Unique bill number constraint,
           due to manual                               duplicate detection, approval
           entry error                                 workflow

  R-012    Bill-PO mismatch   Med         High         Auto three-way matching,
           not caught                                  tolerance thresholds, mandatory
                                                       review for discrepancies
  ------------------------------------------------------------------------------------

# 12. Long-term Vision and Scalability

Management envisions CMS as a 10-year strategic platform that evolves
with the organisation. The architecture is designed for horizontal
scalability, modular extensibility, and technology evolution without
full rewrites.

### 12.1 Scalability Architecture Decisions

  -------------------------------------------------------------------
  **Decision**          **Rationale**           **10-Year Benefit**
  --------------------- ----------------------- ---------------------
  Microservices (10     Each service scales     Add new modules
  independent services) independently based on  (e.g., Billing, HR
                        load                    Meal Deduction)
                                                without touching
                                                existing services

  Event-driven via      Services communicate    Replace or upgrade
  Apache Kafka          asynchronously,         any service without
                        decoupled               breaking others;
                                                replay events for new
                                                consumers

  PostgreSQL per        Each service owns its   Individual databases
  service (5 databases) data, no shared DB      can be migrated to
                        bottleneck              clusters or sharded
                                                independently

  MongoDB for audit and Schema-flexible,        90-day TTL
  notifications         handles append-only     auto-prunes; scales
                        write-heavy loads       to millions of events
                                                without manual
                                                cleanup

  Redis for caching and Sub-millisecond reads   Redis Cluster for HA
  session management    for stock queries and   when concurrent users
                        JWT blacklist           exceed 500

  API Gateway as single Centralised routing,    Add load balancing,
  entry point           CORS, rate limiting     circuit breaking, A/B
                                                routing without
                                                changing services

  Docker containers     Consistent deployment   Migrate from ECS to
                        across dev, staging,    EKS to serverless
                        production              containers as needs
                                                evolve

  Flyway migrations     Schema versioning       Safe schema evolution
                        prevents drift          over 10 years of
                                                database changes

  Config Server with    Environment-specific    Same codebase runs on
  env vars              config without code     local, staging,
                        changes                 production, disaster
                                                recovery
  -------------------------------------------------------------------

### 12.2 Growth Projections and Capacity Planning

  ---------------------------------------------------------------------------------
  **Metric**     **Year    **Year    **Year    **Year     **Architecture Response**
                 1**       3**       5**       10**       
  -------------- --------- --------- --------- ---------- -------------------------
  Canteen        3-5       10-15     25-50     100+       Service-per-region
  locations                                               deployment, database
                                                          sharding

  Daily          500       5,000     20,000    100,000+   Kafka partitioning, read
  transactions                                            replicas, connection
                                                          pooling

  Concurrent     50        200       500       2,000+     Horizontal pod scaling,
  users                                                   Redis Cluster, CDN for
                                                          frontend

  Data volume    5 GB      50 GB     200 GB    1 TB+      Table partitioning,
  (PostgreSQL)                                            archive strategy, read
                                                          replicas

  Data volume    2 GB      20 GB     80 GB     500 GB+    TTL indexes, MongoDB
  (MongoDB)                                               sharding, cold storage
                                                          archival

  Kafka          1,000     10,000    50,000    500,000+   Multi-partition topics,
  events/day                                              consumer groups, Kafka
                                                          Connect

  API response   \<200ms   \<200ms   \<300ms   \<500ms    Redis caching, query
  time (p95)                                              optimisation, CDN, edge
                                                          caching
  ---------------------------------------------------------------------------------

### 12.3 Phase-wise Evolution Roadmap

  -------------------------------------------------------------------------------
  **Phase**   **Timeline**   **Scope**                     **Infrastructure**
  ----------- -------------- ----------------------------- ----------------------
  Phase 1     Year 1 (Month  Core 5 services: User, Store, Docker Compose (dev),
  (Current)   1-6)           API Gateway, Config,          AWS ECS (prod), single
                             Discovery                     region

  Phase 2     Year 1 (Month  Core 5 services: Kitchen,     Docker Compose (dev),
              6-12)          Canteen, Accounts,            AWS ECS (prod), single
                             Notification, Audit           region

  Phase 3     Year 2 (Month  Kubernetes migration, CI/CD   AWS EKS, multi-AZ,
              1-3)           pipeline, monitoring stack    automated scaling
                             (ELK + Prometheus + Grafana)  

  Phase 4     Year 2 (Month  Advanced analytics dashboard, Data warehouse
              3-6)           Sale forecasting (ML)         (Redshift/BigQuery),
                                                           ML pipeline

  Phase 5     Year 2 (Month  Mobile app (React Native)     Data warehouse
              6-12)                                        (Redshift/BigQuery),
                                                           ML pipeline
  -------------------------------------------------------------------------------

# 13. Business Flow Diagrams

The following diagrams illustrate the core business processes that CMS
digitise. Each flow shows the actors involved, the system interactions,
and the handoff points between modules.

## 13.1 Procurement Flow (Store + Accounts)

End-to-end flow from stock shortage detection to supplier payment.

  --------------------------------------------------------------------------------------
  **Step**   **Actor**   **Action**               **System**        **Output**
  ---------- ----------- ------------------------ ----------------- --------------------
  1          System      Stock falls below        store-service     Low stock alert
                         reorder level                              published to Kafka

  2          Store       Reviews low stock alerts store-service     Low Stock Alerts
             Manager     on dashboard                               table

  3          Store       Creates Purchase Order   store-service     PO in DRAFT status
             Manager     (or system                                 
                         auto-suggests)                             

  4          Store       Adds line items, selects store-service     PO status: SENT
             Manager     supplier, submits PO                       

  5          System      Publishes PO_SENT event  store-service     Notification email
                         to Kafka                                   to admin

  6          Supplier    Delivers goods with      (External)        Physical delivery +
                         invoice to Central Store                   paper invoice

  7          Store       Records GRN: verifies    store-service     PO status:
             Manager     qty received vs PO                         FULLY_RECEIVED or
                                                                    PARTIALLY_RECEIVED

  8          System      Updates stock, ledger    store-service     Stock increased,
                         entry, price history                       ledger IN entry

  9          System      Publishes PO_RECEIVED    store-service     Event consumed by
                         event to Kafka                             account-service

  10         Account     Receives pending bill    account-service   Bill in PENDING
             Manager     (auto-created from PO                      status
                         event)                                     

  11         Account     Verifies bill: 3-way     account-service   Bill status:
             Manager     match (Bill vs PO vs                       VERIFIED or DISPUTED
                         GRN)                                       

  12         Account     Approves payment         account-service   Payment status:
             Manager                                                APPROVED

  13         Account     Records payment          account-service   Payment status:
             Manager     (NEFT/RTGS/Cheque/UPI)                     PAID, vendor ledger
                                                                    updated

  14         System      Publishes                account-service   Audit trail +
                         PAYMENT_COMPLETED event                    notification
  --------------------------------------------------------------------------------------

## 13.2 Transfer Challan Flow (Store + Canteen)

Material transfer from Central Store to Canteen with full lifecycle
tracking.

  --------------------------------------------------------------------------------
  **Step**   **Actor**    **Action**                **Status**   **System**
  ---------- ------------ ------------------------- ------------ -----------------
  1          Canteen      Raises material request   DRAFT        canteen-service
             Manager      specifying items and                   
                          quantities needed                      

  2          Canteen      Submits request to        SUBMITTED    store-service
             Manager      Central Store                          (visible as
                                                                 Unpacked)

  3          Store        Reviews request, approves APPROVED     store-service
             Manager      quantities (may adjust)                

  4          Store        Packs approved items,     PACKING      store-service
             Manager      records package count                  (visible as
                                                                 Packed)

  5          Store        Dispatches with vehicle   DISPATCHED   store-service,
             Manager      details, stock deducted                ledger OUT entry
                          from CS                                

  6          System       Publishes                 IN_TRANSIT   Notification to
                          CHALLAN_DISPATCHED event               canteen manager

  7          Canteen      Receives goods, records   RECEIVED     store-service
             Manager      received quantities per                
                          item                                   

  8          System       Compares dispatched vs    RECEIVED     Shortage alert if
                          received, flags shortages              mismatch

  9          Canteen      Verifies all items,       VERIFIED     Stock added to
             Manager      closes challan                         canteen, ledger
                                                                 IN entry

  10         System       Publishes                 VERIFIED     Audit trail,
                          CHALLAN_RECEIVED event                 canteen stock
                                                                 updated
  --------------------------------------------------------------------------------

## 13.3 Production Flow (Kitchen)

Recipe-based production from raw materials to semi-finished/finished
goods distribution.

  -----------------------------------------------------------------------------------
  **Step**   **Actor**     **Action**               **System**        **Stock
                                                                      Impact**
  ---------- ------------- ------------------------ ----------------- ---------------
  1          Kitchen       Creates Production Order kitchen-service   Ingredients
             Manager       linked to recipe                           reserved in raw
                                                                      material stock

  2          Kitchen       Starts production,       kitchen-service   Production log:
             Manager       records actual                             planned vs
                           ingredient usage                           actual

  3          System        Deducts ingredients from kitchen-service   Kitchen ledger
                           raw material stock                         OUT entries per
                                                                      ingredient

  4          Kitchen       Records wastage during   kitchen-service   Wastage logged
             Manager       production (if any)                        with reason

  5          Kitchen       Completes production,    kitchen-service   Semi-finished
             Manager       records actual output                      stock increased
                           quantity                                   

  6          Kitchen       Creates Production Batch kitchen-service   Batch allocated
             Manager       for distribution                           to canteen
                                                                      kitchens

  7          Kitchen       Dispatches batch to      kitchen-service   Stock deducted
             Manager       canteen kitchens                           from central
                                                                      kitchen

  8          Canteen       Receives batch, confirms kitchen-service   Semi-finished
             Kitchen       quantities                                 stock added at
                                                                      canteen

  9          System        Logs shortage if         kitchen-service   Kitchen ledger
                           received less than                         IN entry at
                           dispatched                                 canteen
  -----------------------------------------------------------------------------------

## 13.4 Canteen Daily Operations Flow

Daily cycle of preparation, serving, wastage recording, and reporting.

  -----------------------------------------------------------------------------------
  **Step**   **Actor**     **Action**                 **System**        **Output**
  ---------- ------------- -------------------------- ----------------- -------------
  1          Canteen       Creates Preparation Orders canteen-service   Preparation
             Manager       for the day based on menu                    orders in
                                                                        PENDING
                                                                        status

  2          Canteen Staff Starts preparation, system canteen-service   Stock OUT
                           deducts raw materials +                      entries in
                           semi-finished goods                          canteen
                                                                        ledger

  3          Canteen       Completes preparation,     canteen-service   Finished
             Manager       records actual output                        goods stock
                                                                        increased

  4          Canteen Staff Serves meals, records      canteen-service   Consumption
                           consumption by type                          record
                           (breakfast/lunch/dinner)                     created,
                                                                        finished
                                                                        stock
                                                                        decreased

  5          Canteen       Records wastage with       canteen-service   Wastage
             Manager       mandatory reason                             record
                                                                        created,
                                                                        finished
                                                                        stock
                                                                        decreased

  6          System        Detects expired finished   canteen-service   Alert:
                           goods (shelf life                            expired items
                           exceeded)                                    flagged

  7          Canteen       Submits Daily Report:      canteen-service   Report in
             Manager       prepared, served, wasted,                    SUBMITTED
                           remaining                                    status

  8          Admin         Reviews and                canteen-service   Report
                           approves/rejects daily                       APPROVED or
                           report                                       REJECTED
  -----------------------------------------------------------------------------------

## 13.5 Accounts and Payment Flow

Bill verification and payment lifecycle triggered by goods receipt.

  ------------------------------------------------------------------------------
  **Step**   **Actor**   **Action**              **Status**     **Validation**
  ---------- ----------- ----------------------- -------------- ----------------
  1          System      PO_RECEIVED event from  PENDING        Auto-linked to
                         store-service creates                  PO number
                         pending bill                           

  2          Account     Opens pending bill,     UNDER_REVIEW   Bill number,
             Manager     enters supplier invoice                date, amount
                         details                                entered

  3          System      Three-way match: Bill   Auto-check     Tolerance: 2% or
                         amount vs PO amount vs                 manual review
                         Given qty                              

  4a         System      Match passes: bill      VERIFIED       All amounts
                         auto-verified                          within tolerance

  4b         Account     Match fails: bill       DISPUTED       Discrepancy
             Manager     flagged for manual                     details shown
                         review                                 

  5          Account     Resolves dispute or     APPROVED       Approval
             Manager     approves verified bill                 recorded with
                                                                timestamp

  6          Account     Schedules payment       SCHEDULED      Payment date set
             Manager                                            

  7          Account     Records payment: mode,  PAID           Vendor ledger
             Manager     reference number, date                 updated

  8          System      Publishes               CLOSED         Audit trail,
                         PAYMENT_COMPLETED event                notification to
                                                                admin
  ------------------------------------------------------------------------------

# 14. Team Structure and Resourcing

CMS is a complex enterprise platform requiring both technical and
functional expertise. The following team structure ensures all aspects
of delivery are covered: requirements gathering, UI/UX design,
development, testing, and deployment.

### 14.1 Core Team

  ---------------------------------------------------------------------------------
  **Role**       **Count**   **Responsibility**   **Skills         **Engagement**
                                                  Required**       
  -------------- ----------- -------------------- ---------------- ----------------
  Solution       1           Overall              Microservices,   Full-time (Phase
  Architect                  architecture,        Spring Boot,     1), Part-time
                             technology           Kafka, AWS,      (Phase 2+)
                             decisions,           system design    
                             integration design,                   
                             scalability                           
                             planning, code                        
                             reviews                               

  Technical Lead 1           Backend development  Java 17, Spring  Full-time
  / Senior                   lead, code reviews,  Boot 3, Spring   
  Developer                  mentoring, complex   Cloud,           
                             module               PostgreSQL,      
                             implementation       Redis, Kafka     
                             (Accounts, Store)                     

  Full-stack     2           Backend service      Java, Spring     Full-time
  Developer                  development + React  Boot, React,     
                             frontend screens     TypeScript, Ant  
                                                  Design           

  Frontend       1           React UI             React 18,        Full-time
  Developer                  development,         TypeScript, Ant  
                             responsive design,   Design, Zustand, 
                             state management,    Axios            
                             API integration                       
  ---------------------------------------------------------------------------------

### 14.2 Functional Team

  -------------------------------------------------------------------------------------
  **Role**      **Count**   **Responsibility**      **Skills           **Engagement**
                                                    Required**         
  ------------- ----------- ----------------------- ------------------ ----------------
  Business      1           Gather requirements     Domain knowledge   Full-time (Phase
  Analyst                   from stakeholders,      (canteen/food      1), Part-time
                            write user stories,     supply chain),     (Phase 2)
                            define acceptance       requirement        
                            criteria, manage        documentation,     
                            backlog, validate       JIRA, stakeholder  
                            business rules          communication      

  UI/UX         1           Wireframes, mockups,    Figma, design      Full-time (3
  Designer                  design system, user     systems, Ant       months),
                            journey maps,           Design             Part-time
                            accessibility           customisation,     (ongoing)
                            guidelines, responsive  user research,     
                            design specs, handoff   accessibility      
                            to frontend             (WCAG)             

  QA Lead /     1           Test strategy, test     API testing,       Full-time
  Test Engineer             case design, manual     Postman, test case 
                            testing, API testing    design, defect     
                            (Postman), regression   management, JIRA,  
                            testing, UAT            Selenium basics    
                            coordination                               

  QA Automation 1 (Phase 2) Automated test suites:  RestAssured,       Full-time (from
  Engineer                  API (RestAssured), UI   Cypress, CI/CD     Month 4)
                            (Cypress/Playwright),   pipelines, JUnit,  
                            CI/CD integration       test reporting     
  -------------------------------------------------------------------------------------

### 14.3 Support Team

  --------------------------------------------------------------------------------
  **Role**          **Count**   **Responsibility**                **Engagement**
  ----------------- ----------- --------------------------------- ----------------
  DevOps Engineer   1           Docker, AWS ECS/EKS setup, CI/CD  Part-time (Phase
                                pipeline (GitHub Actions),        1), Full-time
                                monitoring (Prometheus +          (Phase 2)
                                Grafana), log management (ELK)    

  Database          0.5         PostgreSQL tuning, MongoDB        Part-time
  Administrator                 maintenance, backup strategy,     (on-call)
                                disaster recovery, index          
                                optimisation                      

  Project Manager / 1           Sprint planning, daily standups,  Full-time
  Scrum Master                  stakeholder updates, risk         
                                tracking, timeline management,    
                                resource allocation               
  --------------------------------------------------------------------------------

### 14.4 RACI Matrix

R = Responsible, A = Accountable, C = Consulted, I = Informed

  --------------------------------------------------------------------------------------------
  **Activity**    **Architect**   **Tech   **BA**   **UI/UX**   **QA**   **DevOps**   **PM**
                                  Lead**                                              
  --------------- --------------- -------- -------- ----------- -------- ------------ --------
  Requirements    C               C        R/A      C           C        I            I
  gathering                                                                           

  Architecture    R/A             C        I        I           I        C            I
  design                                                                              

  UI/UX           C               I        C        R/A         C        I            I
  wireframes                                                                          

  Backend         C               R/A      C        I           I        I            I
  development                                                                         

  Frontend        I               R/A      C        C           I        I            I
  development                                                                         

  Test case       I               C        C        I           R/A      I            I
  design                                                                              

  Testing         I               C        C        I           R/A      I            I
  execution                                                                           

  CI/CD pipeline  C               C        I        I           I        R/A          I

  Deployment      C               C        I        I           C        R/A          I

  UAT             I               C        R        I           A        I            C
  coordination                                                                        

  Sprint planning C               C        C        C           C        I            R/A

  Stakeholder     C               I        C        I           I        I            R/A
  reporting                                                                           
  --------------------------------------------------------------------------------------------

# 15. Project Timeline and Resource Dependencies

The following timeline assumes a 2-week sprint cycle with the team
structure defined in Section 14. Critical path items and resource
dependencies are explicitly called out.

### 15.1 Phase 1 Timeline (Months 1-6)

  ----------------------------------------------------------------------------------------------------------
  **Sprint**   **Weeks**   **Backend          **Frontend           **QA/BA Deliverables** **Dependencies**
                           Deliverables**     Deliverables**                              
  ------------ ----------- ------------------ -------------------- ---------------------- ------------------
  Sprint 1-2   Wk 1-4      Infrastructure:    Project setup: React BRD finalisation, test BA must complete
                           Docker, Config     scaffolding,         strategy, environment  requirements
                           Server, Gateway,   routing, auth store, setup                  before Sprint 3
                           Eureka,            design system setup                         
                           common-security,                                               
                           Flyway migrations                                              

  Sprint 3-4   Wk 5-8      user-service: Auth Login, Register,     Auth test cases, API   UI/UX wireframes
                           APIs, Admin APIs,  Forgot Password,     testing (Postman       must be ready by
                           OTP via Kafka,     Reset Password,      collection), UAT for   Sprint 3
                           rate limiting, JWT Admin Dashboard,     login flow             
                           blacklist          User Management                             
                                              screens                                     

  Sprint 5-6   Wk 9-12     store-service:     Store Dashboard,     Store module test      Store BA
                           Items, Suppliers,  Items Master,        cases, integration     requirements by
                           PO lifecycle, GRN, Suppliers, PO        testing PO-to-Stock    Sprint 4
                           Stock, Ledger APIs Creation, GRN, Stock flow                   
                                              views                                       

  Sprint 7-8   Wk 13-16    store-service:     Challan screens:     Challan lifecycle      Challan UI depends
                           Transfer Challan   Received             testing, shortage      on store API
                           lifecycle (full    (Packed/Unpacked),   scenario testing       completion
                           8-status flow),    dispatch, receipt,                          
                           inter-location     verification                                
                           transfers                                                      

  Sprint 9-10  Wk 17-20    kitchen-service:   Kitchen Dashboard,   Kitchen module test    Kitchen BA
                           Recipes,           Recipe management,   cases,                 requirements by
                           Production Orders, Production screens   recipe-to-production   Sprint 7
                           Production Logs,                        flow testing           
                           Batch                                                          
                           distribution,                                                  
                           Kitchen transfers                                              

  Sprint 11-12 Wk 21-24    canteen-service:   Canteen Dashboard,   Canteen module test    Canteen BA
                           Menu items,        Preparation,         cases, end-to-end flow requirements by
                           Preparation,       Serving, Wastage,    testing                Sprint 9
                           Consumption,       Daily Report screens                        
                           Wastage, Daily                                                 
                           Reports, Canteen                                               
                           transfers                                                      

  Sprint 13-14 Wk 25-28    account-service:   Accounts Dashboard,  Accounts test cases,   Account BA
                           Bill verification, Pending Bills, Bill  PO-to-payment          requirements by
                           3-way matching,    Verification,        end-to-end testing     Sprint 11, store
                           Payment workflow,  Payment screens,                            APIs stable
                           Vendor ledger      Vendor Ledger                               

  Sprint 15    Wk 29-30    Bug fixes,         UI polish,           Regression testing,    All modules
                           performance        responsive testing,  UAT execution, defect  feature-complete
                           tuning, security   accessibility fixes  resolution             
                           hardening, staging                                             
                           deployment                                                     

  Sprint 16    Wk 31-32    Production         Production build,    Production             DevOps must
                           deployment,        CDN setup            verification testing,  complete AWS setup
                           monitoring setup,                       go-live checklist      by Sprint 14
                           go-live support                                                
  ----------------------------------------------------------------------------------------------------------

### 15.2 Critical Path

The following items are on the critical path. Delay in any of these
directly delays go-live:

  --------------------------------------------------------------------------------
  **\#**   **Critical Item**        **Owner**     **Deadline**   **Blocks**
  -------- ------------------------ ------------- -------------- -----------------
  CP-1     BA completes Store       Business      End of Sprint  Sprint 5-6
           module requirements      Analyst       4 (Week 8)     backend +
                                                                 frontend

  CP-2     UI/UX delivers           UI/UX         End of Sprint  All frontend
           wireframes for all       Designer      2 (Week 4)     development
           screens                                               

  CP-3     store-service APIs       Tech Lead     End of Sprint  account-service
           stable and tested                      8 (Week 16)    development

  CP-4     AWS infrastructure ready DevOps        End of Sprint  Staging and
           (ECS, RDS, ElastiCache)  Engineer      14 (Week 28)   production
                                                                 deployment

  CP-5     QA regression suite      QA Lead       End of Sprint  Go-live approval
           complete                               14 (Week 28)   

  CP-6     UAT sign-off from all    PM + BA       End of Sprint  Production
           role owners                            15 (Week 30)   go-live
  --------------------------------------------------------------------------------

### 15.3 Resource Dependency Matrix

Shows when each role must be available. Shaded cells indicate full-time
engagement required.

  ---------------------------------------------------------------------------------------
  **Role**         **M1**   **M2**   **M3**   **M4**   **M5**   **M6**   **M7-12**
  ---------------- -------- -------- -------- -------- -------- -------- ----------------
  Solution         FT       FT       FT       PT       PT       PT       PT
  Architect                                                              

  Technical Lead   FT       FT       FT       FT       FT       FT       FT

  Full-stack Dev   FT       FT       FT       FT       FT       FT       FT
  (x2)                                                                   

  Frontend         \-       FT       FT       FT       FT       FT       PT
  Developer                                                              

  Business Analyst FT       FT       FT       FT       PT       PT       PT

  UI/UX Designer   FT       FT       FT       PT       PT       \-       On-call

  QA Lead          PT       FT       FT       FT       FT       FT       FT

  QA Automation    \-       \-       \-       FT       FT       FT       FT

  DevOps Engineer  PT       PT       PT       PT       FT       FT       FT

  DBA              \-       PT       \-       PT       \-       PT       On-call

  Project Manager  FT       FT       FT       FT       FT       FT       FT
  ---------------------------------------------------------------------------------------

FT = Full-time, PT = Part-time, - = Not required

### 15.4 Key Milestones

  ----------------------------------------------------------------------
  **Milestone**    **Target   **Criteria**             **Sign-off By**
                   Date**                              
  ---------------- ---------- ------------------------ -----------------
  M1:              Week 4     All Docker services      Tech Lead +
  Infrastructure              running, Config Server,  DevOps
  Ready                       Gateway, Eureka, CI/CD   
                              skeleton                 

  M2: Auth Module  Week 8     Login, Register, Forgot  BA + QA + Tech
  Go                          Password, Admin User     Lead
                              Management fully         
                              functional               

  M3: Store Module Week 16    Complete PO + Challan    BA + QA + Store
  Go                          lifecycle, stock         Manager
                              tracking, ledger working 

  M4: Kitchen +    Week 24    Production,              BA + QA +
  Canteen Go                  distribution,            Kitchen/Canteen
                              preparation,             Managers
                              consumption, daily       
                              reports working          

  M5: Accounts     Week 28    Bill verification,       BA + QA + Account
  Module Go                   payment workflow, vendor Manager
                              ledger working           

  M6: UAT Complete Week 30    All user roles tested,   PM + all
                              defects resolved,        stakeholders
                              performance acceptable   

  M7: Production   Week 32    Production deployed,     Project Sponsor +
  Go-Live                     monitoring active,       PM
                              support handover         
                              complete                 
  ----------------------------------------------------------------------

*End of Project Vision Document \| CMS App v1.2 \| June 2026 \|
Confidential*
