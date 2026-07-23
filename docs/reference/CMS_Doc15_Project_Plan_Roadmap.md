**CANTEEN MANAGEMENT SYSTEM (CMS)**

**PROJECT PLAN & FUTURE ROADMAP**

Document No: CMS-PPR-015

Version: 1.0 \| Status: Draft \| Date: June 2026

  ---------------- ---------------- ---------------- -----------------
    **Version**        **Date**        **Author**     **Description**

        1.0           June 2026     CMS Project Team   Initial Draft
  ---------------- ---------------- ---------------- -----------------

**1. PRODUCT ROADMAP**

**1.1 Vision Statement**

The Canteen Management System (CMS) will become the end-to-end digital
backbone for all canteen, kitchen, and store operations --- eliminating
paper-based processes, providing real-time inventory visibility,
enforcing financial accountability, and enabling data-driven decisions
through integrated reporting.

**1.2 Release Timeline**

+-----------------------------------------------------------------+
| 2026 2027                                                       |
|                                                                 |
| Q1 Q2 Q3 Q4 Q1 Q2                                               |
|                                                                 |
| │ │ │ │ │ │                                                     |
|                                                                 |
| ├─────────┤ │ │ │ │                                             |
|                                                                 |
| │ Phase 1 │ │ │ │ │                                             |
|                                                                 |
| │ Core MVP│ │ │ │ │                                             |
|                                                                 |
| │ (Done) ├─────────┤ │ │ │                                      |
|                                                                 |
| │ │Phase 1.5│ │ │ │                                             |
|                                                                 |
| │ │Security+│ │ │ │                                             |
|                                                                 |
| │ │Audit ├─────────┤ │ │                                        |
|                                                                 |
| │ │(Done) │ Phase 2 │ │ │                                       |
|                                                                 |
| │ │ │Account │ │ │                                              |
|                                                                 |
| │ │ │+Reports ├─────────┤ │                                     |
|                                                                 |
| │ │ │ │ Phase 3 │ │                                             |
|                                                                 |
| │ │ │ │Mobile + ├─────────┤                                     |
|                                                                 |
| │ │ │ │Analytics│ Phase 4 │                                     |
|                                                                 |
| │ │ │ │ │AI/ML+ │                                               |
|                                                                 |
| │ │ │ │ │External │                                             |
+-----------------------------------------------------------------+

**1.3 Phase-wise Scope**

  ---------------------- -------------- --------------------------------------------
        **Phase**         **Timeline**                **Deliverables**

    **Phase 1 (MVP)**       Q1 2026     User auth (JWT+OTP), RBAC, Store management
                           (Complete)      (items, categories, suppliers), Stock
                                           tracking (WAP), Purchase Orders (full
                                           lifecycle), Transfer Challans, Kitchen
                                         production orders, Canteen daily reports,
                                         Notifications (email OTP), Audit logging.

       **Phase 1.5          Q2 2026       Security hardening (rate limiting, Redis
      (Hardening)**        (Complete)        blacklist, BCrypt-12, OWASP scan),
                                         Performance tuning (HikariCP, JVM flags),
                                        Full test suite (unit + integration + E2E),
                                        CI/CD pipeline, Documentation (all 14 docs +
                                                      Final Section).

  **Phase 2 (Finance)**     Q3 2026        account-service implementation: budget
                                         tracking, expense categorization, payment
                                          reconciliation, financial reports (P&L,
                                            budget vs actual). Supplier payment
                                          tracking. Advanced dashboard with charts
                                               (Chart.js). Cross-service data
                                                    reconciliation job.

        **Phase 3           Q4 2026      React Native mobile app (Store Manager and
   (Mobile+Analytics)**                   Kitchen Manager roles). Real-time stock
                                         alerts push notifications. Barcode/QR scan
                                         for GRN receiving. Grafana dashboards for
                                        ops team. MongoDB Atlas Search for audit log
                                           queries. Distributed tracing (Zipkin).

        **Phase 4         Q1--Q2 2027   Demand forecasting (ML model for production
      (AI/ML+Ext.)**                       quantities based on historical data).
                                          Automated reorder point calculation per
                                         item. Supplier portal (external-facing API
                                            with separate auth). ERP integration
                                          (SAP/Tally connector). Multi-tenancy for
                                                multiple canteen locations.
  ---------------------- -------------- --------------------------------------------

**2. SPRINT PLAN (PHASE 2 --- ACCOUNT SERVICE)**

**2.1 Sprint Overview**

Phase 2 is planned as 6 two-week sprints (12 weeks total). Each sprint
follows a standard cadence: Sprint Planning (Day 1), Daily Standups,
Sprint Review + Retrospective (Day 10). Definition of Done: code
reviewed, tests written (≥80% coverage), deployed to staging, QA
sign-off.

  ------------ ----------- ----------------------------------------------
   **Sprint**   **Dates**           **Goals & Key User Stories**

  **Sprint 1**   Wk 1--2   account-service scaffold: Maven module, Spring
                           Boot 3.3.6 setup, PostgreSQL accountdb schema
                               (V1 migration: accounts, budget_heads,
                                 expense_categories tables), Eureka
                           registration, Config Server integration, basic
                           CRUD APIs for budget heads. \[8 story points\]

  **Sprint 2**   Wk 3--4      Budget management: Create/update annual
                             budgets per department. Allocate budget to
                               expense categories. Budget utilization
                             tracking. As Store Manager: create expense
                           entry linked to PO payment. As Admin: approve
                                expense entries. \[13 story points\]

  **Sprint 3**   Wk 5--6    Payment reconciliation: Link PO payments to
                            account entries. Challan payment recording.
                            Kafka consumer for payment-completed events.
                            Idempotent event processing. Payment status
                            updates back to store-service via REST. \[13
                                           story points\]

  **Sprint 4**   Wk 7--8    Financial reporting: Monthly expense report
                            (by category/department). Budget vs. Actual
                            comparison report. Supplier payment history
                           report. PDF export via JasperReports or iText.
                           Admin dashboard widget for financial summary.
                                        \[13 story points\]

  **Sprint 5**  Wk 9--10      Frontend integration: Account management
                            screens in React (budget head setup, expense
                             entry, approval workflow). Role-based menu
                            visibility for ROLE_ACCOUNT_MANAGER. Charts
                            (Recharts: budget utilization donut, expense
                                  trend line). \[8 story points\]

  **Sprint 6**  Wk 11--12  Testing + hardening: Unit tests (AuthService,
                            BudgetService, ExpenseService), Integration
                            tests (Testcontainers accountdb), API tests
                           (MockMvc), Playwright E2E for financial flows.
                           Performance test with k6. Security scan (OWASP
                               ZAP). Production deployment. \[8 story
                                              points\]
  ------------ ----------- ----------------------------------------------

**2.2 Velocity & Capacity**

  ---------------------- ---------------------- ----------------------
        **Metric**        **Phase 1 Actuals**    **Phase 2 Forecast**

      **Team size**       3 developers + 1 QA   3 developers + 1 QA +
                                                 1 DevOps (part-time)

   **Sprint velocity**    10--14 story points    12--16 story points
                                                  (team now familiar
                                                     with stack)

      **Story point       1 SP = \~4h focused            Same
       definition**             dev work        

  **Total Phase 2 SPs**           ---             63 story points (6
                                                sprints × avg 10.5 SP)

     **Buffer (20%)**             ---            \~13 SP reserved for
                                                  bug fixes and tech
                                                         debt
  ---------------------- ---------------------- ----------------------

**3. TEAM STRUCTURE**

**3.1 Project Team**

  -------------- --------------- ---------------- -----------------------
     **Role**       **Name /      **Allocation**         **Primary
                     Count**                        Responsibilities**

    **Project    CTN Management     Part-time        Budget approval,
    Sponsor**                     (reviews only)  go/no-go for production
                                                    releases, strategic
                                                        direction.

    **Project       1 person           50%           Sprint planning,
    Manager /                                           stakeholder
  Scrum Master**                                    communication, risk
                                                         tracking,
                                                      retrospectives.

    **Solution      1 person     75% Phase 1, 25% Architecture decisions,
   Architect**      (current         Phase 2+          code review,
                     author)                        documentation, tech
                                                    spike resolutions.

    **Backend       1 person           100%          Core microservice
    Developer                                           development
    (Senior)**                                        (user-service,
                                                   store-service). Kafka
                                                   integration. Security
                                                      implementation.

    **Backend       1 person           100%          kitchen-service,
    Developer                                        canteen-service,
     (Mid)**                                       notification-service,
                                                   audit-service. Flyway
                                                        migrations.

    **Frontend      1 person           100%       React 18 + TypeScript.
   Developer**                                    Ant Design 5.x screens.
                                                       Zustand state
                                                     management. Axios
                                                       interceptors.

       **QA         1 person           100%        Test case authoring,
    Engineer**                                        manual testing,
                                                  Playwright E2E scripts,
                                                   k6 performance tests,
                                                     OWASP ZAP scans.

     **DevOps       1 person      50% Phase 1.5+   Docker Compose setup,
    Engineer**     (part-time)                    CI/CD pipeline (GitHub
                                                   Actions), monitoring
                                                       (ELK), backup
                                                        automation.

    **Business      1 person           50%             Requirements
    Analyst**                                        elicitation, UAT
                                                    coordination, user
                                                      story writing,
                                                   acceptance criteria.
  -------------- --------------- ---------------- -----------------------

**3.2 RACI Matrix (Key Decisions)**

  -------------------- ------------- --------- --------------- -------- -----------------
      **Decision /      **Sponsor**   **PM**    **Architect**   **Dev        **QA**
       Activity**                                               Lead**  

     **Architecture        **I**       **C**       **R/A**      **C**         **I**
      decisions**                                                       

  **Sprint planning**      **I**      **R/A**       **C**       **C**         **C**

      **Production         **A**       **R**        **C**       **I**         **C**
       deployment                                                       
       approval**                                                       

    **Test sign-off        **I**       **I**        **C**       **I**        **R/A**
      (staging)**                                                       

     **Scope change        **A**       **R**        **C**       **I**         **I**
       approval**                                                       

       **Security          **I**       **I**       **R/A**      **C**         **C**
     vulnerability                                                      
        triage**                                                        

    **Documentation        **I**       **I**       **R/A**      **C**         **I**
      ownership**                                                       
  -------------------- ------------- --------- --------------- -------- -----------------

R = Responsible \| A = Accountable \| C = Consulted \| I = Informed

**4. EFFORT ESTIMATION**

**4.1 Phase 1 + 1.5 Actual Effort**

  ------------------------ ------------- ----------- ---------------------
       **Component**        **Estimated   **Actual         **Notes**
                             (days)**     (days)**   

   **Infrastructure setup      **5**        **6**      Kafka + Zookeeper
   (Docker, Kafka, Redis,                             config more complex
         Config)**                                      than estimated.

  **common-security (JWT,      **8**       **10**     Redis Lua scripting
    OTP, rate limiting,                                for rate limiting
        blacklist)**                                   took extra time.

   **user-service (auth,      **12**       **14**     2FA flow edge cases
  OTP, RBAC, user mgmt)**                                added 2 days.

  **store-service (items,     **18**       **20**    WAP recalculation and
  PO, challan, GRN, WAP)**                             PO state machine
                                                          complexity.

     **kitchen-service        **10**        **9**        Simpler than
    (production orders,                                   estimated.
         recipes)**                                  

  **canteen-service (daily     **8**        **8**          On track.
      reports, menu)**                               

   **notification-service      **5**        **4**      Straightforward.
      (Kafka consumer,                               
          email)**                                   

   **audit-service (Kafka      **4**        **4**          On track.
  consumer, MongoDB TTL)**                           

   **React frontend (all      **20**       **22**       Ant Design 5.x
     screens, Zustand,                               learning curve added
         routing)**                                         2 days.

   **Spring Cloud Gateway      **5**        **6**      Reactive WebFlux
     (routes, filters,                                 filter debugging
     circuit breaker)**                                  added 1 day.

     **Testing (unit +        **15**       **18**    Playwright E2E script
    integration + E2E +                               maintenance harder
       performance)**                                   than expected.

  **CI/CD + DevOps (GitHub     **5**        **6**      OWASP dependency
      Actions, Docker                                  check integration
         builds)**                                     took extra time.

    **Documentation (14       **10**       **12**      Enterprise-level
          docs)**                                       detail exceeded
                                                       initial estimate.

         **TOTAL**         **125 days**     **139    11.2% over estimate.
                                           days**       Primary driver:
                                                     security and testing
                                                            depth.
  ------------------------ ------------- ----------- ---------------------

**4.2 Phase 2 Effort Forecast**

  ------------------------- ------------- ---------------------------
        **Component**        **Estimated        **Assumptions**
                              (days)**    

      **account-service        **12**        Reuses patterns from
   (backend: schema, CRUD,                   store-service. Kafka
      Kafka consumer)**                    consumer template already
                                                    exists.

     **Budget & expense        **10**     State machine simpler than
      management APIs**                   PO/challan. No file upload
                                                   required.

  **Payment reconciliation      **8**     REST call to store-service.
      (cross-service)**                   Idempotent event processing
                                                pattern reused.

    **Financial reporting      **10**       JasperReports or iText
       (PDF export)**                        integration. 4 report
                                                  templates.

     **Frontend: account       **12**      4 screens: budget heads,
    management screens**                   expense entry, approval,
                                                 reports page.

     **Frontend: charts         **5**     Donut chart + line chart +
  (Recharts integration)**                        bar chart.

      **Testing (unit +        **10**       Standard test pyramid.
    integration + E2E)**                   Testcontainers accountdb
                                              integration tests.

  **Production deployment +     **3**        Rolling deploy. Smoke
      runbook update**                       tests. Documentation
                                                    update.

     **TOTAL (Phase 2)**     **70 days**  3 developers over 12 weeks
                                            (\~3.9 dev-weeks each).
                                          Fits within Q3 2026 target.
  ------------------------- ------------- ---------------------------

**5. RISK REGISTER**

**5.1 Risk Assessment Matrix**

Risks are assessed on a 1--5 scale for Probability (P) and Impact (I).
Risk Score = P × I. Scores ≥ 15 are HIGH, 8--14 are MEDIUM, \< 8 are
LOW.

  --------- ------------------ ---------- ---------- ----------- ----------------------- --------------
   **\#**         **Risk          **P        **I      **Score**      **Mitigation**        **Owner**
              Description**     (1--5)**   (1--5)**                                      

   **R01**   account-service     **4**      **4**      **16**     Maintain strict scope   PM / Sponsor
               scope creep:                                         document. All new    
               finance team                                      requests go to Phase 3  
                 requests                                        backlog. PM to enforce  
            additional reports                                        scope gates.       
            / integrations not                                                           
            in Phase 2 scope.                                                            

   **R02**    Data migration     **3**      **5**      **15**     Allocate 2 weeks for   BA + Dev Lead
              risk: existing                                      data cleaning before   
              manual records                                        migration. Write     
              (spreadsheets,                                       validation scripts.   
             paper) may have                                       Parallel-run for 1    
             inconsistencies                                             month.          
             when migrated to                                                            
                   CMS.                                                                  

   **R03**    Key developer      **3**      **4**      **12**      Document all design         PM
              unavailability                                     decisions (architecture 
                (illness,                                          docs). Cross-train    
            attrition) during                                       developers on all    
             critical sprint.                                      services. No single   
                                                                   point of knowledge.   

   **R04**     Performance       **2**      **4**       **8**     k6 performance tests    Architect +
            degradation under                                      already established       DevOps
             peak load (e.g.,                                       baseline. Set up     
             month-end report                                     autoscaling triggers.  
            generation + daily                                    Cache monthly report   
            report submission                                       results in Redis.    
                happening                                                                
             simultaneously).                                                            

   **R05**       Security        **2**      **5**      **10**    OWASP Dependency Check     DevOps +
              vulnerability                                         in CI/CD (fail on      Architect
                discovered                                       HIGH/CRITICAL). Weekly  
             post-launch (CVE                                      Dependabot alerts.    
             in dependency).                                      Patch SLA: CRITICAL =  
                                                                   24h, HIGH = 7 days.   

   **R06**     Kafka broker      **2**      **4**       **8**    3-broker Kafka cluster     DevOps +
             failure causing                                          in production       Backend Dev
              missed events                                       (replicated topics).   
               (OTP, audit,                                      Consumer retry logic (3 
               stock-low).                                        retries + dead-letter  
                                                                  topic). OTP fallback:  
                                                                       re-request.       

   **R07**    User adoption      **3**      **3**       **9**     UAT with actual staff     BA + PM
              risk: canteen                                          before go-live.     
             staff unfamiliar                                    Role-specific training  
               with digital                                      sessions (1 hour each). 
                workflows.                                        Quick-reference guide  
                                                                  per role. Friendly UI  
                                                                      (Ant Design).      

   **R08**      PostgreSQL       **2**      **3**       **6**      HikariCP pool-size     Architect +
             connection pool                                        tuned. PgBouncer         DevOps
             exhaustion under                                    planned for production. 
            concurrent users.                                       Alert at 80% pool    
                                                                      utilization.       
                                                                   Load-tested in k6.    

   **R09**    Frontend state     **4**      **2**       **8**    Documented known issue.  Frontend Dev
               loss on page                                       Httponly-cookie-based  
             refresh (Zustand                                    silent refresh on page  
            in-memory store).                                        load (Phase 1.5     
                                                                  backlog). Acceptable   
                                                                      for Phase 1.       

   **R10**    Config Server      **2**      **3**       **6**        Services cache          DevOps
             single point of                                       last-known config.    
                failure at                                          Config Server has    
                 startup.                                             health check.      
                                                                 Kubernetes: 2 replicas. 
                                                                 Dev: no issue (local).  
  --------- ------------------ ---------- ---------- ----------- ----------------------- --------------

Legend: RED (Score ≥ 15) = HIGH risk --- active mitigation required
immediately. ORANGE (Score 8--14) = MEDIUM risk --- monitor and
mitigate. GREEN (Score \< 8) = LOW risk --- accept and monitor.

**6. FUTURE ENHANCEMENTS**

**6.1 Phase 3 --- Mobile App & Advanced Analytics**

  --------------------- -------------- ---------------------------------
       **Feature**       **Priority**           **Description**

  **React Native Mobile    **P1 ---       Native mobile app for Store
          App**           Critical**   Manager and Kitchen Manager. Key
                                         features: GRN receiving with
                                       camera (barcode/QR), stock check
                                          on-the-go, production order
                                       status update, push notifications
                                        for low-stock and PO approvals.

   **Barcode / QR Code     **P1 ---      Integrate ZXing or ML Kit for
       Scanning**         Critical**      barcode scanning during GRN
                                         receiving and stock counting.
                                       Reduces manual data entry errors.

    **Real-time Push       **P1 ---     Firebase Cloud Messaging (FCM)
     Notifications**      Critical**            integration via
                                        notification-service. Push for:
                                         stock-low alert, PO approved,
                                        challan received, daily report
                                                     due.

       **Grafana +         **P2 ---      Replace manual Kibana queries
       Prometheus           High**     with Grafana dashboards: request
      Dashboards**                       rate per service, error rate,
                                          Kafka consumer lag, DB pool
                                           utilization, JVM metrics.
                                        Prometheus scraping via Spring
                                                   Actuator.

  **Distributed Tracing    **P2 ---       Micrometer Tracing + Zipkin
       (Zipkin)**           High**     integration. Trace a single user
                                           request across Gateway →
                                         user-service → store-service.
                                         Visualize latency breakdown.

     **MongoDB Atlas       **P3 ---     Full-text search on audit logs
        Search**           Medium**       (currently limited to field
                                        equality queries). Atlas Search
                                       enables: search by partial event
                                       description, fuzzy match on user
                                        name, date-range + role-filter
                                                 combinations.
  --------------------- -------------- ---------------------------------

**6.2 Phase 4 --- AI/ML & External Integration**

  --------------------- -------------- ---------------------------------
       **Feature**       **Priority**           **Description**

  **Demand Forecasting     **P1 ---     Python ML service (scikit-learn
         (ML)**           Critical**     or Prophet) that analyzes 12+
                                          months of production order
                                           history to forecast daily
                                        production quantities per item.
                                        Exposed as REST API consumed by
                                           kitchen-service. Reduces
                                             overproduction waste.

   **Automated Reorder     **P1 ---     Algorithm in store-service that
         Point**          Critical**      calculates reorder point =
                                              (avg_daily_usage ×
                                        lead_time_days) + safety_stock.
                                       Auto-creates Draft PO when stock
                                          drops below reorder point.
                                          Reduces manual monitoring.

   **Supplier Portal**     **P2 ---     External-facing React app with
                            High**     separate auth (PKCE OAuth2 flow).
                                         Suppliers can view their POs,
                                          acknowledge receipt, upload
                                         delivery challans, and raise
                                         invoices digitally. Replaces
                                          email/phone communication.

    **ERP Integration      **P2 ---      Bidirectional connector: push
     (SAP / Tally)**        High**           payment entries from
                                         account-service to Tally/SAP.
                                       Pull vendor master data from SAP
                                       into CMS supplier list. Uses REST
                                        API or SFTP-based file exchange
                                                  (fallback).

    **Multi-tenancy**      **P3 ---        Support multiple canteen
                           Medium**    locations under one CMS instance.
                                          Each location is a separate
                                         \'tenant\' with its own data
                                           isolation. Admin can view
                                          cross-location consolidated
                                          reports. Schema-per-tenant
                                       approach with PostgreSQL schemas.

   **Natural Language      **P3 ---      LLM-powered query interface:
    Report Queries**       Medium**    Admin types \'Show me top 5 items
                                            by usage last month\' →
                                       translates to MongoDB aggregation
                                        / SQL query → returns formatted
                                       results. Integration with Claude
                                                API or OpenAI.
  --------------------- -------------- ---------------------------------

**6.3 Technical Debt Backlog**

  ---------- ------------------------ ----------- ---------------------------
    **\#**   **Technical Debt Item**   **Target   **Impact if Not Addressed**
                                        Phase**   

   **TD01**   Frontend: Zustand auth  **Phase 2**    Degraded UX (frequent
              store persists tokens                 re-login). Mitigated by
             in-memory only --- users               httpOnly cookie silent
               lose session on page                        refresh.
                     refresh.                     

   **TD02**    Cross-DB foreign key   **Phase 3** Risk of orphaned records if
                references are not                     application-level
             enforced at DB level ---             validation fails. Quarterly
              only application-level              reconciliation job planned.
                   validation.                    

   **TD03**   No distributed tracing  **Phase 3**    Hard to debug latency
                --- correlationId                    issues in production.
              propagated manually in                Manual log searching is
                 headers but not                             slow.
                   visualized.                    

   **TD04**    notification-service   **Phase 2**  OTP emails may be lost if
              does not retry failed                 SMTP server is briefly
                 email sends with                   unavailable. User must
               exponential backoff.                    request new OTP.

   **TD05**    store-service has no   **Phase 2**   Add is_deleted flag and
              soft-delete for items                filter deleted items from
                  --- items are                    active views. Historical
              hard-deleted, breaking                  records preserved.
             historical PO line item              
                   references.                    

   **TD06**  Gateway circuit breaker  **Phase 3**   Confusing error for end
             fallback returns generic               users when a service is
             503 --- no user-friendly                  temporarily down.
                  error message.                  
  ---------- ------------------------ ----------- ---------------------------

**7. CMS DOCUMENT INDEX**

**7.1 Complete Document Suite**

The following table lists all 15 documents produced for the CMS project.
All documents are stored in the CMS SharePoint/iCloud project folder and
version-controlled.

  -------- ----------------- ------------- -----------------------------------------------------
   **Doc      **Document      **Doc ID**                      **Description**
   No.**        Title**                    

   **01**     **Business      CMS-BRD-001  Project objectives, stakeholder analysis, functional
             Requirements                    and non-functional requirements, business rules,
              Document**                                     success criteria.

   **02**    **Feasibility    CMS-FSP-002   Technical, operational, and financial feasibility.
            Study & Project                  Make-vs-buy analysis. Technology stack selection
             Initiation**                                     justification.

   **03**     **Software      CMS-SRS-003    Detailed use cases, user stories with acceptance
             Requirements                  criteria, system interfaces, constraints, and quality
            Specification**                                     attributes.

   **04**   **User Roles &    CMS-URP-004  RBAC matrix for all 6 roles across 100+ actions. JWT
              Permissions                    claims structure. Spring Security \@PreAuthorize
               Matrix**                                        annotations.

   **05**   **User Journey    CMS-UJD-005    Journey maps for all 6 roles: touchpoints, steps,
              Document**                              pain points, and CMS solutions.

   **06**      **Screen       CMS-SCI-006    Complete catalogue of all 45+ screens: screen ID,
              Inventory**                    route, role access, description, key components.

   **07**       **UI/UX       CMS-UUX-007    Design system (Ant Design 5.x tokens, typography,
            Specification**                 color palette, spacing), component patterns, screen
                                            wireframe descriptions, accessibility requirements.

   **08**  **Database Design  CMS-DDD-008  Schema for all 7 databases (4 PostgreSQL, 2 MongoDB,
              Document**                   1 planned). 42+ tables. ER diagrams. Flyway migration
                                                           strategy. Index plan.

   **09**    **API Design     CMS-ADD-009    112 endpoints across 6 services. Request/response
              Document**                    schemas. Gateway routing config. Error format. Rate
                                                        limiting. Circuit breaker.

   **10**    **High Level     CMS-HLD-010    System context, component architecture, data flow
               Design**                         diagrams, deployment topology (Dev + Prod),
                                                 integration architecture, NFR compliance.

   **11**     **Low Level     CMS-LLD-011  Package structure, class designs with Java/TypeScript
               Design**                     code, 12 design patterns, state machines, sequence
                                                     diagrams, frontend architecture.

   **12**  **Security Design  CMS-SDD-012      Two-factor auth, JWT architecture, RBAC, rate
              Document**                        limiting, input validation, TLS/CSP, secret
                                            management, audit events, OWASP Top 10 mitigation.

   **13**   **Test Strategy   CMS-TSD-013                      7 test levels
              Document**                    (unit/integration/API/UI/performance/security/UAT).
                                            40+ test cases. Playwright, k6, OWASP ZAP scripts.
                                                            Defect management.

   **14**   **Deployment &    CMS-DOG-014        Environment setup, CI/CD pipeline, Docker
              Operations                    configuration, monitoring/alerting, backup/DR plan,
                Guide**                              ops runbooks, performance tuning.

   **15**  **Project Plan &   CMS-PPR-015    This document. Product roadmap (4 phases), sprint
           Future Roadmap**                 plan, team structure, RACI, effort estimation, risk
                                             register, future enhancements, tech debt backlog.
  -------- ----------------- ------------- -----------------------------------------------------

  ---------------- ---------------- ---------------- ----------------
  **Prepared By**  **Reviewed By**  **Approved By**      **Date**

  CMS Project Team     Solution     Project Sponsor     June 2026
                      Architect                      
  ---------------- ---------------- ---------------- ----------------
