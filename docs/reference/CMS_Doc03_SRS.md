**CANTEEN MANAGEMENT SYSTEM (CMS)**

**SOFTWARE REQUIREMENT SPECIFICATION**

Document No: CMS-SRS-003

Version: 1.0

Status: Draft

Date: June 2026

Prepared By: CMS Project Team

  ---------------- ---------------- ---------------- -----------------
  **Version**      **Date**         **Author**       **Description**

  1.0              June 2026        CMS Project Team Initial Draft
  ---------------- ---------------- ---------------- -----------------

**1. INTRODUCTION**

**1.1 Purpose**

This Software Requirement Specification (SRS) document provides a
detailed description of the functional and non-functional requirements
for the Canteen Management System (CMS). This document is intended for
software developers, solution architects, UI/UX designers, quality
assurance engineers, database administrators, and project stakeholders.
It serves as the contractual agreement between the development team and
the project sponsors regarding what the system shall do.

**1.2 Scope**

The Canteen Management System (CMS) is a multi-tier, microservices-based
enterprise web application designed to digitize and automate the
end-to-end operations of institutional canteens, central kitchens, and
store/inventory management within large organizations such as
educational institutions, hospitals, corporate campuses, and government
establishments.

The system encompasses the following primary modules:

- User Management and Authentication Module

- Store and Inventory Management Module

- Kitchen Production Management Module

- Canteen Operations Management Module

- Notification and Alerting Module

- Audit and Compliance Logging Module

- Accounts and Financial Management Module (planned)

**1.3 Definitions, Acronyms, and Abbreviations**

  ---------------- -------------------------------------------------
  **Term /         **Definition**
  Acronym**        

  **CMS**          Canteen Management System --- the software
                   product described in this document

  **SRS**          Software Requirement Specification

  **FR**           Functional Requirement

  **NFR**          Non-Functional Requirement

  **SR**           Security Requirement

  **PR**           Performance Requirement

  **API**          Application Programming Interface

  **JWT**          JSON Web Token --- used for stateless
                   authentication

  **OTP**          One-Time Password --- used for password reset
                   verification

  **PO**           Purchase Order --- formal document to procure
                   goods from suppliers

  **GRN**          Goods Receipt Note --- document acknowledging
                   receipt of ordered goods

  **TC / Challan** Transfer Challan --- document for inter-location
                   stock movement

  **RBAC**         Role-Based Access Control

  **CORS**         Cross-Origin Resource Sharing

  **UI**           User Interface

  **UX**           User Experience

  **DB**           Database

  **ER**           Entity-Relationship (diagram)

  **TTL**          Time-To-Live --- expiry duration for
                   cache/session keys

  **CI/CD**        Continuous Integration / Continuous Deployment

  **DXA**          Document eXtended Attribute --- unit of
                   measurement in OOXML

  **BRD**          Business Requirement Document

  **UAT**          User Acceptance Testing

  **OWASP**        Open Web Application Security Project

  **ELK**          Elasticsearch, Logstash, Kibana --- log
                   aggregation stack
  ---------------- -------------------------------------------------

**1.4 References**

- CMS-PVD-001: Project Vision Document v1.2

- CMS-BRD-002: Business Requirement Document v1.0

- CMS Project Reference Graph --- June 2026

- Spring Boot 3.3.6 Official Documentation

- React 18 Official Documentation

- OWASP Top 10 Security Controls

- IEEE 830-1998: Recommended Practice for SRS

**1.5 Overview**

This SRS is organized into the following major sections:

1.  Introduction --- Purpose, scope, definitions, references

2.  System Overview --- High-level system description and context

3.  Functional Requirements --- Detailed per-module functional
    specifications

4.  Non-Functional Requirements --- Quality attributes covering
    performance, scalability, usability, and maintainability

5.  Security Requirements --- Authentication, authorization, data
    protection controls

6.  Performance Requirements --- Response time, throughput, and load
    targets

7.  Scalability Requirements --- Horizontal and vertical scaling
    specifications

8.  Availability and Reliability Requirements --- Uptime, recovery, and
    redundancy

9.  Interface Requirements --- UI, API, and integration interfaces

10. Constraints and Assumptions

**2. SYSTEM OVERVIEW**

**2.1 System Description**

The CMS is architected as a cloud-ready microservices platform following
the principles of domain-driven design, twelve-factor application
methodology, and reactive systems. The system is composed of
independently deployable services, each owning its data store,
communicating via synchronous REST APIs (for request-response patterns)
and asynchronous Apache Kafka messaging (for event-driven workflows).

The frontend is a single-page application (SPA) built with React 18 and
TypeScript, using Ant Design 5.x as the component library. The frontend
communicates exclusively with the API Gateway, which routes requests to
the appropriate backend microservice based on URL path prefixes.

**2.2 System Architecture Summary**

The system employs a layered microservices architecture with the
following tiers:

  ------------------- ---------------------- ---------------- ----------- --------------------
  **Layer**           **Component**          **Technology**   **Port**    **Responsibility**

  **Presentation**    React SPA              React 18 +       3000/5173   User interface and
                                             TypeScript + Ant             interaction
                                             Design                       

  **API Gateway**     api-gateway            Spring Cloud     8080        Routing, CORS, rate
                                             Gateway                      limiting facade
                                             (WebFlux)                    

  **Service           service-discovery      Netflix Eureka   8761        Service registration
  Discovery**                                                             and discovery

  **Config            config-server          Spring Cloud     8888        Centralized
  Management**                               Config                       configuration

  **Auth & Users**    user-service           Spring Boot      8081        Authentication, user
                                             3.3.6 + JPA                  management

  **Store &           store-service          Spring Boot      8082        Items, stock, PO,
  Inventory**                                3.3.6 + JPA                  challan, ledger

  **Kitchen**         kitchen-service        Spring Boot      8084        Recipes, production,
                                             3.3.6 + JPA                  kitchen stock

  **Canteen**         canteen-service        Spring Boot      8085        Menu, preparation,
                                             3.3.6 + JPA                  consumption, reports

  **Notifications**   notification-service   Spring Boot      8083        Email/push
                                             3.3.6 + MongoDB              notifications via
                                                                          Kafka

  **Audit**           audit-service          Spring Boot      8086        Append-only audit
                                             3.3.6 + MongoDB              trail, 90-day TTL

  **Accounts          account-service        Spring Boot      8087        Bills, payments,
  (planned)**                                3.3.6 + JPA                  vendor ledger
  ------------------- ---------------------- ---------------- ----------- --------------------

**2.3 System Context**

The CMS operates within the following external context:

- Organizational users (Admin, Store Manager, Kitchen Manager, Canteen
  Manager, Account Manager) access the system via web browsers.

- The system sends email notifications via an SMTP-compatible mail
  server (e.g., Gmail SMTP, SendGrid).

- The system integrates with Docker-hosted infrastructure: PostgreSQL
  16, MongoDB 7.0, Redis 7.2, Apache Kafka 7.6.0.

- The account-service (planned) will integrate with external payment or
  ERP systems in future phases.

**2.4 User Classes**

  -------------------------- ------------------------ ------------------------
  **User Class**             **Description**          **Primary Module
                                                      Access**

  **ROLE_ADMIN (Super        System administrator     All modules
  Admin)**                   with unrestricted access 
                             to all modules, user     
                             management, and system   
                             health monitoring.       

  **ROLE_STORE_MANAGER**     Manages the central      Store Module
                             store: item master,      
                             supplier management,     
                             purchase orders, stock,  
                             and transfer challans.   

  **ROLE_KITCHEN_MANAGER**   Manages central kitchen: Kitchen Module
                             recipes, production      
                             orders, raw material     
                             stock, and inter-kitchen 
                             transfers.               

  **ROLE_CANTEEN_MANAGER**   Manages canteen outlet:  Canteen Module
                             menus, preparation       
                             orders, finished goods,  
                             consumption, wastage,    
                             and daily reports.       

  **ROLE_ACCOUNT_MANAGER**   Manages financial        Accounts Module
                             operations: supplier     (planned)
                             bills, payment           
                             approvals, and vendor    
                             ledger (planned).        

  **ROLE_USER**              Basic authenticated user Profile Only
                             with access to own       
                             profile only.            
  -------------------------- ------------------------ ------------------------

**3. FUNCTIONAL REQUIREMENTS**

**3.1 Authentication and Authorization Module**

**3.1.1 User Registration**

  ---------- ----------------- -----------------------------------------
  **Req ID** **Attribute**     **Specification**

  FR-001     **Requirement**   The system shall allow new users to
                               self-register with a first name, last
                               name, email address, and password.

  FR-001     **Role Assigned** Self-registered users are automatically
                               assigned ROLE_USER. Admin must separately
                               elevate the role.

  FR-001     **Email           The system shall enforce unique email
             Uniqueness**      addresses across all user accounts.
                               Duplicate registration attempts shall
                               return HTTP 409 Conflict.

  FR-001     **Password        Passwords shall be a minimum of 8
             Policy**          characters. Passwords are stored as
                               BCrypt hashed values; plain-text
                               passwords are never persisted.

  FR-001     **Response**      On successful registration, the system
                               returns an AuthResponse containing the
                               JWT token, user ID, email, first name,
                               last name, and role.
  ---------- ----------------- -----------------------------------------

**3.1.2 User Login**

  ---------- ----------------- -----------------------------------------
  **Req ID** **Attribute**     **Specification**

  FR-002     **Requirement**   The system shall authenticate users using
                               email and password credentials via POST
                               /api/auth/login.

  FR-002     **JWT Issuance**  Upon successful authentication, the
                               system shall issue a signed JWT (HS256
                               algorithm) containing user ID, email,
                               role, issued-at, and expiry claims.

  FR-002     **Token Expiry**  JWT tokens shall expire after 24 hours
                               from issuance. Token expiry is enforced
                               server-side on every protected API call.

  FR-002     **lastLoginAt**   The system shall update the user\'s
                               lastLoginAt timestamp in the database on
                               each successful login.

  FR-002     **Rate Limiting** Login attempts are rate-limited to 5 per
                               IP address per 15-minute window, enforced
                               via Redis Lua script. Exceeding the limit
                               returns HTTP 429 with retryAfterSeconds.

  FR-002     **Role Redirect** The frontend decodes the JWT and
                               redirects the user to the appropriate
                               role-based dashboard after login.

  FR-002     **Inactive User** Login attempts by inactive/disabled users
                               shall return HTTP 401 Unauthorized with
                               an appropriate error message.
  ---------- ----------------- -----------------------------------------

**3.1.3 User Logout**

  ---------- ----------------- -----------------------------------------
  **Req ID** **Attribute**     **Specification**

  FR-003     **Requirement**   The system shall support explicit logout
                               by blacklisting the current JWT token via
                               POST /api/auth/logout.

  FR-003     **Blacklist       The blacklisted token\'s JTI (JWT ID) is
             Storage**         stored in Redis with a TTL equal to the
                               token\'s remaining lifetime.

  FR-003     **Subsequent      Any request bearing a blacklisted token
             Requests**        shall be rejected with HTTP 401
                               Unauthorized.

  FR-003     **Frontend        Upon logout, the frontend clears the
             Behaviour**       Zustand auth store and redirects the user
                               to the login page.
  ---------- ----------------- -----------------------------------------

**3.1.4 Password Reset via OTP**

  ---------- ---------------- -----------------------------------------
  **Req ID** **Attribute**    **Specification**

  FR-004     **Forgot         The system shall allow users to initiate
             Password**       password reset by submitting their email
                              via POST /api/auth/forgot-password.

  FR-004     **OTP            The system shall generate a 6-digit
             Generation**     numeric OTP, store it in Redis (key:
                              otp:{email}) with a 5-minute TTL, and
                              publish an OtpEvent to the otp-generated
                              Kafka topic.

  FR-004     **Email          The notification-service shall consume
             Delivery**       the OTP event and send the OTP to the
                              user\'s registered email address.

  FR-004     **OTP Rate       OTP requests are limited to 3 per email
             Limit**          per 60-minute window to prevent abuse.

  FR-004     **Reset          The system shall allow password reset via
             Password**       POST /api/auth/reset-password accepting
                              email, OTP, and new password. The OTP is
                              validated from Redis; on success the
                              password is updated and all existing
                              tokens for the user are invalidated.

  FR-004     **Token          On successful password reset, the Redis
             Invalidation**   key blacklist:user:{userId} is set with a
                              24-hour TTL, invalidating all previously
                              issued tokens.
  ---------- ---------------- -----------------------------------------

**3.2 Admin User Management Module**

  ---------- ----------------- -----------------------------------------
  **Req ID** **Requirement**   **Specification**

  FR-005     **List Users**    Admins shall be able to retrieve a
                               paginated list of all users via GET
                               /api/admin/users, supporting query
                               parameters: search (name/email), role,
                               status, page, size.

  FR-006     **User Count**    Admins shall be able to retrieve user
                               count metrics via GET
                               /api/admin/users/count, returning total,
                               active, and inactive counts.

  FR-007     **User Detail**   Admins shall be able to retrieve complete
                               details of any user via GET
                               /api/admin/users/{id}. The response uses
                               UserResponse DTO (password is never
                               exposed).

  FR-008     **Create User**   Admins shall be able to create a new user
                               with a specified role via POST
                               /api/admin/users/create. The created user
                               receives a system-generated temporary
                               password.

  FR-009     **Change Role**   Admins shall be able to change a user\'s
                               role via PATCH
                               /api/admin/users/{id}/role. On role
                               change, all existing tokens for the user
                               are immediately invalidated via Redis.

  FR-010     **Toggle Status** Admins shall be able to activate or
                               deactivate a user account via PATCH
                               /api/admin/users/{id}/status. Inactive
                               users cannot log in.

  FR-011     **Soft Delete**   Admins shall be able to soft-delete a
                               user via DELETE /api/admin/users/{id}.
                               Soft-deleted users are not removed from
                               the database; their is_enabled flag is
                               set to false.

  FR-012     **Service         Admins shall be able to view aggregated
             Health**          health status of all microservices via
                               GET /api/admin/services/health, returning
                               per-service UP/DOWN status.
  ---------- ----------------- -----------------------------------------

**3.3 User Profile Module**

  ---------- ----------------- -----------------------------------------
  **Req ID** **Requirement**   **Specification**

  FR-013     **View Profile**  All authenticated users shall be able to
                               retrieve their own profile via GET
                               /api/user/profile. The response is a
                               UserResponse DTO.

  FR-014     **Update          All authenticated users shall be able to
             Profile**         update their own name via PATCH
                               /api/user/profile. Email and role cannot
                               be changed by the user themselves.
  ---------- ----------------- -----------------------------------------

**3.4 Store and Inventory Management Module**

**3.4.1 Item and Category Management**

  ---------- ----------------- -----------------------------------------
  **Req ID** **Requirement**   **Specification**

  FR-015     **Item            The system shall support creation,
             Categories**      retrieval, update, and deactivation of
                               item categories (e.g., Vegetables,
                               Grains, Dairy).

  FR-016     **Item Master**   The system shall maintain an item master
                               with attributes: item name, item code
                               (unique), category, unit of measure (kg,
                               liter, piece), reorder level, maximum
                               stock level, and current stock status.

  FR-017     **Item Price      The system shall maintain an immutable
             History**         price history for each item, tracking
                               weighted average price updates triggered
                               by goods receipt.

  FR-018     **Store           The system shall support multiple store
             Locations**       locations, each with a unique location
                               code and name.
  ---------- ----------------- -----------------------------------------

**3.4.2 Supplier Management**

  ---------- ----------------- -----------------------------------------
  **Req ID** **Requirement**   **Specification**

  FR-019     **Supplier CRUD** The system shall support creating,
                               listing, updating, and deactivating
                               suppliers with attributes: supplier name,
                               contact person, contact number, email,
                               address, and GST number.

  FR-020     **Supplier        The system shall support associating
             Items**           items with specific suppliers including
                               negotiated unit price. A supplier can
                               supply multiple items; an item can be
                               sourced from multiple suppliers.
  ---------- ----------------- -----------------------------------------

**3.4.3 Purchase Order Management**

  ---------- ------------------- -----------------------------------------
  **Req ID** **Requirement**     **Specification**

  FR-021     **PO Creation**     The system shall allow Store Managers to
                                 create Purchase Orders (POs) in DRAFT
                                 status with one or more line items, each
                                 specifying item, quantity, unit price,
                                 and expected delivery date.

  FR-022     **PO Lifecycle**    POs shall follow the status workflow:
                                 DRAFT → SENT → PARTIALLY_RECEIVED →
                                 FULLY_RECEIVED → CANCELLED. Status
                                 transitions are validated by the system;
                                 invalid transitions are rejected.

  FR-023     **PO Send**         When a PO is sent (status = SENT), the
                                 system shall publish a po-sent event to
                                 Kafka, triggering email notification to
                                 the store manager.

  FR-024     **Goods Receipt**   The system shall support recording goods
                                 receipt against a PO, updating stock
                                 quantities, triggering weighted average
                                 price recalculation, and publishing a
                                 po-received event to Kafka.

  FR-025     **Low Stock Alert** When stock of any item falls below its
                                 reorder_level after consumption, the
                                 system shall publish a stock-low event to
                                 Kafka, triggering an email alert.

  FR-064     **Days-of-Stock**   The system shall compute a 7-day rolling
                                 average daily consumption per item and
                                 display Days_Left = Current_Qty /
                                 Avg_7Day_Consumption on Store Dashboard
                                 and Stock View. Recalculated daily.

  FR-065     **Day Book**        The system shall provide an item-wise Day
                                 Book for a selected date with columns:
                                 Opening, Receipt (PO/Langar/CTN/Other),
                                 Return (Purchase/Other), Transfer
                                 (CTN/LGR/Pusa), Production Consumption,
                                 Production Receipt, Wastage, Closing.
                                 Closing = Opening + Receipt + Return +
                                 Production Receipt - Transfer -
                                 Production Consumption - Wastage.

  FR-066     **Store             The system shall allow Store Managers to
             Production - BOM**  define a Bill of Materials (BOM) mapping
                                 raw items (e.g. Saunf, Cardamom) to a
                                 semi-finished output item (e.g. Tea
                                 Masala) with consumption ratios, as a
                                 module separate from Kitchen recipes.

  FR-067     **Store Production  The system shall allow creation of Store
             Order**             Production Orders that, on completion,
                                 deduct raw item stock immediately and
                                 create semi-finished item stock flagged
                                 as untransferred.

  FR-068     **Store Production  The system shall allow semi-finished
             Transfer**          Store-produced items to be transferred to
                                 CTN/LGR/Pusa via the standard Transfer
                                 Challan workflow, clearing the
                                 untransferred flag on dispatch.

  FR-069     **Consolidated      The system shall provide a toggle
             Stock Toggle**      \'Include Work-in-Store\' on Stock View:
                                 OFF shows raw stock in hand only
                                 (default); ON shows consolidated stock =
                                 raw stock in hand + locked quantity
                                 (untransferred semi-finished stock x BOM
                                 ratio for that raw item). This toggle is
                                 not provided on Day Book, which remains a
                                 date-bound transactional report.
  ---------- ------------------- -----------------------------------------

**3.4.4 Transfer Challan Management**

  ---------- ----------------- -----------------------------------------
  **Req ID** **Requirement**   **Specification**

  FR-026     **Challan         The system shall allow creation of
             Creation**        Transfer Challans to move stock between
                               locations. A challan includes source
                               location, destination location, one or
                               more line items with quantities.

  FR-027     **Challan         Transfer Challans shall follow the status
             Lifecycle**       workflow: DRAFT → SUBMITTED → APPROVED →
                               PACKING → DISPATCHED → IN_TRANSIT →
                               RECEIVED → VERIFIED.

  FR-028     **Challan         On DISPATCHED status, the system
             Events**          publishes challan-dispatched to Kafka. On
                               RECEIVED status, the system publishes
                               challan-received to Kafka. Shortage
                               detection is performed on receipt.

  FR-029     **Stock           Stock is deducted from the source
             Deduction**       location when the challan is dispatched
                               and credited to the destination location
                               when the challan is received and
                               verified.
  ---------- ----------------- -----------------------------------------

**3.4.5 Ledger Management**

  ---------- ----------------- -----------------------------------------
  **Req ID** **Requirement**   **Specification**

  FR-030     **Ledger          The system shall maintain an append-only
             Entries**         stock ledger for each item at each
                               location, recording every IN/OUT movement
                               with timestamp, reference document,
                               quantity, and running balance_after.

  FR-031     **Day Book**      The system shall provide a Day Book view
                               showing all stock movements for a
                               selected date, filterable by location and
                               item.

  FR-032     **Ledger Export** The system shall allow export of ledger
                               data as CSV or PDF for audit and
                               reporting purposes.
  ---------- ----------------- -----------------------------------------

**3.5 Kitchen Management Module**

  ---------- ----------------- -----------------------------------------
  **Req ID** **Requirement**   **Specification**

  FR-033     **Kitchen         The system shall support multiple kitchen
             Locations**       locations with defined transfer routes
                               between them.

  FR-034     **Recipe Item     The system shall maintain a recipe item
             Master**          master classifying items as RAW_MATERIAL,
                               SEMI_FINISHED, or FINISHED GOOD.

  FR-035     **Recipe          Kitchen Managers shall be able to create
             Management**      and maintain recipes with ingredients,
                               quantities, wastage factors, and
                               estimated cost per batch.

  FR-036     **Production      Kitchen Managers shall be able to create
             Orders**          production orders referencing a recipe
                               and target quantity. Production orders
                               follow the lifecycle: PENDING →
                               IN_PROGRESS → COMPLETED / FAILED /
                               CANCELLED.

  FR-037     **Production      The system shall support logging actual
             Logging**         raw material consumption, wastage, and
                               yield for each production batch.

  FR-038     **Batch           Completed production batches can be
             Distribution**    distributed to multiple destinations
                               (canteens), with quantities tracked per
                               destination.

  FR-039     **Kitchen         The system shall support inter-kitchen
             Transfers**       stock transfers via kitchen transfer
                               documents with line items, status
                               workflow, and ledger impact.

  FR-040     **Kitchen         An append-only kitchen ledger shall track
             Ledger**          all stock movements per item per kitchen
                               location.
  ---------- ----------------- -----------------------------------------

**3.6 Canteen Management Module**

  ---------- ----------------- -----------------------------------------
  **Req ID** **Requirement**   **Specification**

  FR-041     **Canteen         The system shall support multiple canteen
             Locations**       outlet locations with defined transfer
                               routes from kitchen locations.

  FR-042     **Menu Item       Canteen Managers shall be able to define
             Management**      menu items linked to kitchen RecipeItems,
                               establishing the supply chain
                               relationship.

  FR-043     **Preparation     Canteen Managers shall be able to create
             Orders**          preparation orders for menu items.
                               Lifecycle: PENDING → IN_PROGRESS →
                               COMPLETED / CANCELLED.

  FR-044     **Finished Goods  The system shall track finished goods
             Stock**           stock with daily counter reset and shelf
                               life management. Expired items are
                               flagged automatically.

  FR-045     **Consumption     The system shall allow recording of
             Records**         counter-wise consumption of finished
                               goods, reducing finished goods stock
                               accordingly.

  FR-046     **Wastage         The system shall allow recording of food
             Records**         wastage with reason codes, contributing
                               to wastage analysis in daily reports.

  FR-047     **Canteen         The system shall support material
             Transfers**       transfer requests from canteen to kitchen
                               and between canteen locations via
                               transfer documents.

  FR-048     **Daily Reports** The system shall support daily report
                               generation per canteen per date, unique
                               per day. Reports include consumption,
                               wastage, production summary, and stock
                               closing balance. Reports follow a
                               submit/approve workflow.

  FR-049     **Canteen         An append-only canteen ledger shall track
             Ledger**          all material movements per item per
                               canteen location.
  ---------- ----------------- -----------------------------------------

**3.7 Notification Module**

  ---------- -------------------- --------------- ---------------------------
  **Req ID** **Kafka Topic**      **Trigger**     **Action**

  FR-050     otp-generated        User requests   Send OTP email to user
                                  password reset  

  FR-051     stock-low            Stock falls     Send low stock alert email
                                  below reorder   to Store Manager
                                  level           

  FR-052     po-sent              Purchase Order  Send PO notification email
                                  status = SENT   

  FR-053     po-received          Goods receipt   Send GRN notification email
                                  recorded        
                                  against PO      

  FR-054     challan-dispatched   Challan status  Send dispatch notification
                                  = DISPATCHED    to destination

  FR-055     challan-received     Challan         Send shortage alert email
                                  received with   
                                  shortage        
  ---------- -------------------- --------------- ---------------------------

**3.8 Audit Module**

  ---------- ----------------- -----------------------------------------
  **Req ID** **Requirement**   **Specification**

  FR-056     **Audit Log       The audit-service shall consume business
             Capture**         events from all services via Kafka and
                               persist immutable audit log records in
                               MongoDB.

  FR-057     **TTL             Audit records shall be automatically
             Auto-Cleanup**    purged after 90 days using MongoDB TTL
                               indexes to manage storage growth.

  FR-058     **Audit Query**   Admins shall be able to query the audit
                               log by user, action type, entity, and
                               date range.
  ---------- ----------------- -----------------------------------------

**3.9 Account Management Module (Planned)**

  ---------- ----------------- -----------------------------------------
  **Req ID** **Requirement**   **Specification**

  FR-059     **Bill            The account-service shall automatically
             Auto-Creation**   create a pending supplier bill when a
                               po-received Kafka event is consumed.

  FR-060     **Bill            Account Managers shall be able to verify
             Verification**    supplier bills against PO and GRN
                               records.

  FR-061     **Payment         Account Managers shall be able to record
             Approval**        payment against a verified bill, updating
                               the vendor ledger.

  FR-062     **Vendor Ledger** The system shall maintain a vendor ledger
                               tracking all payables and payments per
                               supplier.

  FR-063     **Payment         On payment completion, the system shall
             Notification**    publish a payment-completed event to
                               Kafka for notification and audit
                               processing.
  ---------- ----------------- -----------------------------------------

**4. NON-FUNCTIONAL REQUIREMENTS**

**4.1 Usability Requirements**

  ---------- ------------------- -----------------------------------------
  **Req ID** **Attribute**       **Specification**

  NFR-001    **Learnability**    A new user with basic computer literacy
                                 shall be able to complete primary
                                 workflows (login, create PO, record
                                 receipt) within 30 minutes of first use,
                                 without formal training.

  NFR-002    **Consistency**     All screens shall use a consistent
                                 component library (Ant Design 5.x)
                                 ensuring uniform button styles, table
                                 layouts, form patterns, and typography
                                 throughout the application.

  NFR-003    **Error Messages**  All form validation errors and API error
                                 responses shall display human-readable
                                 messages indicating the field in error
                                 and the corrective action required.
                                 Generic error messages (e.g., \'Error
                                 500\') are not acceptable in production.

  NFR-004    **Responsive        The UI shall be functional on screens
             Design**            with a minimum viewport width of 1024px.
                                 Mobile responsiveness is desirable but
                                 not a phase 1 requirement.

  NFR-005    **Accessibility**   The application shall comply with WCAG
                                 2.1 Level AA standards including keyboard
                                 navigation, ARIA labels, and sufficient
                                 color contrast ratios (minimum 4.5:1).

  NFR-006    **Loading           All asynchronous operations shall display
             Feedback**          a loading spinner or skeleton loader. The
                                 system shall never leave the user with a
                                 blank screen or unresponsive UI during
                                 data fetching.
  ---------- ------------------- -----------------------------------------

**4.2 Reliability Requirements**

  ---------- ----------------- -----------------------------------------
  **Req ID** **Attribute**     **Specification**

  NFR-007    **Data            All financial and stock ledger
             Integrity**       transactions shall be executed within
                               database transactions. Partial writes are
                               not acceptable. Rollback shall be
                               triggered on any failure within a
                               transaction boundary.

  NFR-008    **Idempotency**   Kafka consumer operations (stock updates,
                               bill creation) shall be idempotent to
                               handle duplicate message delivery without
                               causing double-counting.

  NFR-009    **Graceful        If the notification-service is
             Degradation**     unavailable, core business operations (PO
                               creation, stock movement) shall continue
                               uninterrupted. Notifications are
                               non-blocking.

  NFR-010    **Audit           Audit records shall be written for every
             Completeness**    state-changing operation. Failure to
                               write an audit record shall not block the
                               primary business operation but shall be
                               logged as a critical error.
  ---------- ----------------- -----------------------------------------

**4.3 Maintainability Requirements**

  ---------- ------------------- -----------------------------------------
  **Req ID** **Attribute**       **Specification**

  NFR-011    **Code Standards**  All Java code shall follow Google Java
                                 Style Guide. All TypeScript code shall
                                 follow Airbnb TypeScript Style Guide.
                                 Linting shall be enforced via pre-commit
                                 hooks.

  NFR-012    **API               All API endpoints shall be documented via
             Documentation**     SpringDoc OpenAPI 2.3.0. Swagger UI shall
                                 be accessible via the API gateway
                                 aggregation endpoint for all services.

  NFR-013    **Database          All database schema changes shall be
             Migrations**        managed via Flyway migrations. No ad-hoc
                                 schema changes are permitted in any
                                 environment. Migrations shall be
                                 sequential and versioned.

  NFR-014    **Configuration     All environment-specific configuration
             Externalization**   (DB credentials, JWT secret, Kafka
                                 brokers, SMTP credentials) shall be
                                 externalized via environment variables
                                 and the Spring Cloud Config Server. No
                                 credentials shall be hardcoded.

  NFR-015    **Logging**         All services shall log at INFO level in
                                 development and WARN level in production.
                                 Logs shall include correlation IDs
                                 (X-Correlation-ID) for request tracing
                                 across services. Structured JSON logging
                                 is required for production.
  ---------- ------------------- -----------------------------------------

**4.4 Portability Requirements**

  ---------- ---------------------- -----------------------------------------
  **Req ID** **Attribute**          **Specification**

  NFR-016    **Containerization**   All backend services and infrastructure
                                    dependencies shall be containerized using
                                    Docker. The development environment shall
                                    be fully bootstrapped via a single
                                    docker-compose up -d command.

  NFR-017    **Browser Support**    The frontend application shall support
                                    the latest two versions of Google Chrome,
                                    Mozilla Firefox, Microsoft Edge, and
                                    Apple Safari.

  NFR-018    **Database             The JPA/Hibernate abstraction layer shall
             Agnosticism**          be used for all database interactions.
                                    The system shall be portable between
                                    PostgreSQL and other ANSI SQL-compliant
                                    databases with minimal configuration
                                    changes.
  ---------- ---------------------- -----------------------------------------

**5. SECURITY REQUIREMENTS**

  ---------- -------------------- ----------------------------------------
  **Req ID** **Control Area**     **Specification**

  SR-001     **Authentication**   All API endpoints (except
                                  /api/auth/register, /api/auth/login,
                                  /api/auth/forgot-password,
                                  /api/auth/reset-password, and Swagger
                                  UI) shall require a valid, non-expired,
                                  non-blacklisted JWT in the
                                  Authorization: Bearer header.

  SR-002     **Authorization**    Role-based access control (RBAC) shall
                                  be enforced at the method level using
                                  Spring Security \@PreAuthorize
                                  annotations. A ROLE_CANTEEN_MANAGER
                                  cannot access store or kitchen
                                  endpoints.

  SR-003     **Password           User passwords shall be hashed using
             Security**           BCrypt with a cost factor of 12.
                                  Plain-text passwords shall never be
                                  logged, stored, or transmitted.

  SR-004     **JWT Security**     JWT tokens shall be signed using HS256
                                  (HMAC-SHA256). The JWT secret shall be a
                                  minimum of 256 bits (32 bytes). The
                                  secret shall be validated for length at
                                  application startup. Token expiry is
                                  enforced on every request.

  SR-005     **Token              Logout and role-change operations shall
             Blacklisting**       immediately invalidate existing tokens
                                  via the Redis blacklist mechanism.
                                  Blacklisted tokens are rejected on every
                                  subsequent request.

  SR-006     **Rate Limiting**    Login attempts: 5 per IP per 15 minutes.
                                  OTP requests: 3 per email per 60
                                  minutes. General API: 100 calls per user
                                  per minute. Rate limits are enforced via
                                  Redis Lua atomic scripts.

  SR-007     **CORS Policy**      CORS is enforced exclusively at the API
                                  Gateway level. Allowed origins are
                                  configurable via environment variables
                                  (CORS_ORIGIN_1, CORS_ORIGIN_2). The
                                  wildcard \'\*\' origin is prohibited in
                                  production. All services have CORS
                                  disabled internally.

  SR-008     **Input Validation** All incoming request bodies shall be
                                  validated using Bean Validation (@Valid,
                                  \@NotBlank, \@Email, \@Size). Invalid
                                  input returns HTTP 400 Bad Request with
                                  field-level error details.

  SR-009     **SQL Injection      All database queries shall use
             Prevention**         JPA/Hibernate parameterized queries.
                                  Native SQL queries, if used, shall use
                                  parameterized bind variables. String
                                  concatenation in SQL is prohibited.

  SR-010     **Sensitive Data     The UserResponse DTO shall never include
             Exposure**           the password field. API responses shall
                                  not expose internal stack traces to
                                  clients. Exception handlers return
                                  structured error responses.

  SR-011     **Audit Logging**    All authentication events (login,
                                  logout, failed login, password reset),
                                  role changes, user creation/deletion,
                                  and all state-changing business
                                  transactions shall be recorded in the
                                  audit log.

  SR-012     **Transport          In production, all communication shall
             Security**           be over HTTPS/TLS 1.2 or higher. HTTP
                                  shall be redirected to HTTPS. Internal
                                  service-to-service communication shall
                                  also be TLS-encrypted in production.

  SR-013     **Dependency         All third-party dependencies shall be
             Security**           scanned for known CVEs using OWASP
                                  Dependency Check as part of the CI/CD
                                  pipeline. High-severity vulnerabilities
                                  shall block deployment.

  SR-014     **Actuator           Spring Boot Actuator endpoints
             Security**           (/actuator/\*\*) shall be restricted to
                                  internal network access only or
                                  protected by a separate admin security
                                  configuration. Public exposure of
                                  actuator endpoints is not permitted in
                                  production.
  ---------- -------------------- ----------------------------------------

**6. PERFORMANCE REQUIREMENTS**

  ---------- ---------------- ------------------- -------------------
  **Req ID** **Metric**       **Target (Normal    **Target (Peak
                              Load)**             Load)**

  PR-001     **API Login      \< 500ms (P95)      \< 1000ms (P99)
             Response Time**                      

  PR-002     **Standard API   \< 300ms (P95)      \< 800ms (P99)
             Response Time**                      

  PR-003     **Paginated List \< 500ms (P95)      \< 1000ms (P99)
             API (100                             
             records)**                           

  PR-004     **Report         \< 3 seconds        \< 8 seconds
             Generation**                         

  PR-005     **Concurrent     500 concurrent      1000 concurrent
             Users (Active    users               users
             Sessions)**                          

  PR-006     **Kafka Event    \< 2 seconds        \< 5 seconds
             Processing       end-to-end          end-to-end
             Latency**                            

  PR-007     **Frontend       \< 2.5 seconds on   \< 4 seconds on 3G
             Initial Load     4G connection       connection
             (LCP)**                              

  PR-008     **Database Query \< 100ms (P95)      \< 300ms (P99)
             Time (indexed)**                     

  PR-009     **Redis Cache    \> 90% for          Minimum 85% hit
             Hit Ratio**      blacklist/OTP       ratio
                              checks              

  PR-010     **Notification   Within 30 seconds   Within 2 minutes of
             Email Delivery** of event            event
  ---------- ---------------- ------------------- -------------------

Performance requirements shall be validated via JMeter load testing in
the QA environment prior to UAT sign-off. Load tests shall simulate
realistic user behavior including think time and variable load ramp-up
patterns.

**7. SCALABILITY REQUIREMENTS**

  ---------- ---------------- ----------------------------------------
  **Req ID** **Attribute**    **Specification**

  SCR-001    **Horizontal     Each microservice shall be stateless
             Scaling**        (session state in Redis, not in-memory)
                              to support horizontal scaling via
                              multiple instances behind a load
                              balancer. Adding instances shall not
                              require code changes.

  SCR-002    **Database       PostgreSQL databases shall support read
             Scalability**    replicas for reporting queries in
                              production. Write operations target the
                              primary; read operations (reports,
                              ledger queries) target replicas.

  SCR-003    **Kafka          Kafka topics shall be configured with a
             Partitioning**   minimum of 3 partitions to support
                              parallel consumer processing as consumer
                              group instances scale out.

  SCR-004    **Redis          Redis shall be configured in cluster
             Scaling**        mode in production to support horizontal
                              partitioning of cache data across
                              multiple nodes.

  SCR-005    **API Gateway**  The API Gateway (Spring Cloud Gateway
                              WebFlux) is non-blocking and event-loop
                              based, capable of handling 10,000+
                              concurrent connections per instance
                              without thread exhaustion.

  SCR-006    **Data Volume**  The system shall support up to 1 million
                              ledger entries per year without
                              performance degradation. Archival
                              strategy shall be defined after 3 years
                              of production use.

  SCR-007    **Tenant         The location-based architecture (store
             Expansion**      locations, kitchen locations, canteen
                              locations) shall support adding new
                              locations without schema changes or
                              service restarts.
  ---------- ---------------- ----------------------------------------

**8. AVAILABILITY AND RELIABILITY REQUIREMENTS**

  ---------- --------------- ----------------------------------------
  **Req ID** **Attribute**   **Specification**

  AVR-001    **System Uptime The production system shall target 99.5%
             SLA**           uptime per calendar month, equating to a
                             maximum of 3.65 hours of unplanned
                             downtime per month.

  AVR-002    **Planned       Planned maintenance windows shall be
             Maintenance**   scheduled outside core operational hours
                             (06:00--22:00 local time). Advance
                             notice of minimum 24 hours shall be
                             provided to users.

  AVR-003    **Recovery Time Following an unplanned outage, the
             Objective       system shall be restored within 2 hours.
             (RTO)**         The Runbook shall contain step-by-step
                             recovery procedures.

  AVR-004    **Recovery      The maximum acceptable data loss in the
             Point Objective event of a catastrophic failure is 1
             (RPO)**         hour, achieved through hourly PostgreSQL
                             and MongoDB backups.

  AVR-005    **Health        All services shall expose
             Monitoring**    /actuator/health endpoints. The Admin
                             Dashboard shall display real-time
                             service health status via the aggregated
                             health endpoint.

  AVR-006    **Circuit       In production, services shall implement
             Breaking**      circuit breaker patterns (Resilience4j)
                             for inter-service HTTP calls to prevent
                             cascade failures.

  AVR-007    **Kafka         Kafka consumers shall implement retry
             Resilience**    logic with exponential backoff for
                             transient failures. Dead Letter Topics
                             (DLT) shall be configured for persistent
                             failures.
  ---------- --------------- ----------------------------------------

**9. INTERFACE REQUIREMENTS**

**9.1 User Interface Requirements**

  ---------- ---------------- ----------------------------------------
  **Req ID** **Attribute**    **Specification**

  UIR-001    **Framework**    The frontend shall be built using React
                              18 with TypeScript (strict mode). Ant
                              Design 5.x shall be the primary
                              component library. No mixing of other UI
                              frameworks.

  UIR-002    **State          Application state (authenticated user,
             Management**     JWT token) shall be managed using
                              Zustand. JWT tokens shall be stored in
                              Zustand memory (not localStorage) to
                              mitigate XSS risks.

  UIR-003    **Routing**      Client-side routing shall use React
                              Router v6. Protected routes shall
                              validate JWT token presence and role
                              authorization before rendering.

  UIR-004    **API Client**   All API calls from the frontend shall
                              use an Axios instance configured with
                              base URL pointing to the API Gateway
                              (localhost:3000 in dev). Axios
                              interceptors shall attach the JWT
                              Authorization header to all requests and
                              handle 401 responses by clearing state
                              and redirecting to login.

  UIR-005    **Navigation**   The main navigation menu shall be
                              role-aware, rendering only the menu
                              sections accessible to the authenticated
                              user\'s role.

  UIR-006    **Tables**       All data tables shall support
                              client-side or server-side pagination,
                              column sorting, and search/filter
                              capabilities using Ant Design Table
                              component.
  ---------- ---------------- ----------------------------------------

**9.2 API Interface Requirements**

  ---------- ------------------- ----------------------------------------
  **Req ID** **Attribute**       **Specification**

  AIR-001    **API Standard**    All APIs shall follow RESTful
                                 principles. URLs shall use nouns (not
                                 verbs). HTTP methods (GET, POST, PUT,
                                 PATCH, DELETE) shall be used per their
                                 semantic meaning.

  AIR-002    **Response          All API responses (success and error)
             Envelope**          shall be wrapped in the standard
                                 ApiResponse envelope: {success: boolean,
                                 data: object\|null, message: string,
                                 timestamp: ISO8601}.

  AIR-003    **HTTP Status       Standard HTTP status codes shall be
             Codes**             used: 200 OK, 201 Created, 204 No
                                 Content, 400 Bad Request, 401
                                 Unauthorized, 403 Forbidden, 404 Not
                                 Found, 409 Conflict, 429 Too Many
                                 Requests, 500 Internal Server Error.

  AIR-004    **Versioning**      API versioning shall use URL path
                                 versioning (/api/v1/\...) for future
                                 major changes. Current phase uses
                                 unversioned paths.

  AIR-005    **Documentation**   All APIs shall be documented via
                                 SpringDoc OpenAPI annotations. Swagger
                                 UI shall be aggregated at the gateway
                                 level for developer access.

  AIR-006    **Content Type**    All API request and response bodies
                                 shall use application/json content type.
                                 Date/time values shall use ISO 8601
                                 format (UTC).
  ---------- ------------------- ----------------------------------------

**9.3 External Integration Requirements**

  ---------- ------------------- ----------------------------------------
  **Req ID** **System**          **Integration Specification**

  EIR-001    **SMTP Mail         The notification-service shall integrate
             Server**            with an SMTP-compatible email server
                                 (configured via MAIL_USERNAME and
                                 MAIL_PASSWORD environment variables) to
                                 deliver transactional emails.

  EIR-002    **Apache Kafka**    Kafka integration uses Confluent Kafka
                                 7.6.0. Topics shall be pre-created in
                                 production environments. Dead Letter
                                 Topics shall be configured for all
                                 consumer groups.

  EIR-003    **Redis**           Redis 7.2 is used for JWT blacklisting,
                                 OTP storage, and rate limiting. In
                                 production, Redis Cluster mode shall be
                                 used.

  EIR-004    **Account-Service   The account-service is planned to
             ERP (Future)**      integrate with an external ERP or
                                 payment gateway. Integration
                                 specifications will be defined in the
                                 Account Module SRS addendum.
  ---------- ------------------- ----------------------------------------

**10. CONSTRAINTS AND ASSUMPTIONS**

**10.1 Technical Constraints**

  ---------- -------------------------------------------------------
  **ID**     **Constraint**

  TC-001     The system must use Java 17 LTS as the backend
             language. Upgrading to Java 21 is a future phase
             consideration.

  TC-002     Spring Boot 3.3.6 and Spring Cloud 2023.0.3 are the
             mandated framework versions for all backend services.

  TC-003     The API Gateway uses Spring Cloud Gateway WebFlux
             (reactive/non-blocking). Spring MVC patterns are not
             compatible with the gateway.

  TC-004     CORS is handled exclusively at the gateway layer. No
             service-level CORS configuration is permitted.

  TC-005     The common-security module is a JAR library dependency,
             not a deployable service. It must not register with
             Eureka or have its own application.yml.

  TC-006     All database schema migrations must use Flyway. Manual
             DDL changes in any environment are prohibited.

  TC-007     The account-service is not yet built. No functionality
             dependent on account-service can be delivered in the
             current sprint.

  TC-008     Docker Desktop is the supported development
             environment. Kubernetes deployment is a future phase
             consideration.

  TC-009     Kafka Dead Letter Topics are not yet configured. This
             is a known risk for message loss in the current phase.

  TC-010     baseline-on-migrate: true is set for the initial
             deployment only and must be removed after the first run
             to prevent schema drift.
  ---------- -------------------------------------------------------

**10.2 Assumptions**

  ---------- -------------------------------------------------------
  **ID**     **Assumption**

  A-001      All users will access the system via modern web
             browsers. Mobile app development is not in scope for
             Phase 1.

  A-002      A valid SMTP email account will be provided by the
             client for notification email delivery.

  A-003      The organization operates a single instance of the
             system (no multi-tenancy). Multi-tenancy is a future
             enhancement.

  A-004      Store locations, kitchen locations, and canteen
             locations are pre-configured in the system by the
             Admin. Location onboarding is not a self-service
             feature.

  A-005      All users have a reliable internet connection with
             minimum 5 Mbps bandwidth.

  A-006      The Docker infrastructure (PostgreSQL, MongoDB, Redis,
             Kafka) is provisioned and operational before service
             startup.

  A-007      The client will provide timely feedback during UAT. UAT
             sign-off is required before production deployment.

  A-008      Flyway migrations are sequential and non-destructive.
             No migration script will perform irreversible data
             transformations without explicit approval.

  A-009      The JWT secret is managed as a secret and rotated as
             part of the security operations playbook. The system
             will handle token re-issuance on secret rotation.

  A-010      Kafka topics are created prior to service startup in
             production. Auto-topic creation is acceptable only in
             development and QA environments.
  ---------- -------------------------------------------------------

**11. REQUIREMENTS TRACEABILITY MATRIX**

The following table maps each Functional Requirement to its
corresponding Business Requirement from the BRD (CMS-BRD-002), ensuring
complete traceability from business needs to system specifications.

  ---------- -------------------------------- ----------- --------------
  **FR ID**  **Requirement Summary**          **BR Ref**  **Module**

  FR-001     User Registration                BR-001      Auth

  FR-002     User Login with JWT              BR-001      Auth

  FR-003     User Logout / Token Blacklist    BR-001      Auth

  FR-004     Password Reset via OTP           BR-001      Auth

  FR-005 --  Admin User Management            BR-002      Admin
  FR-012                                                  

  FR-013 --  User Profile Management          BR-002      Auth
  FR-014                                                  

  FR-015 --  Item/Category/Location Master    BR-003      Store
  FR-018                                                  

  FR-019 --  Supplier Management              BR-003      Store
  FR-020                                                  

  FR-021 --  Purchase Order Management        BR-004      Store
  FR-025                                                  

  FR-026 --  Transfer Challan Management      BR-005      Store
  FR-029                                                  

  FR-030 --  Ledger and Day Book              BR-006      Store
  FR-032                                                  

  FR-033 --  Kitchen Management               BR-007      Kitchen
  FR-040                                                  

  FR-041 --  Canteen Management               BR-008      Canteen
  FR-049                                                  

  FR-050 --  Notification Events              BR-009      Notification
  FR-055                                                  

  FR-056 --  Audit Logging                    BR-010      Audit
  FR-058                                                  

  FR-059 --  Account Management (Planned)     BR-011      Accounts
  FR-063                                                  

  FR-064     Days-of-Stock Indicator          BR-213      Store

  FR-065     Day Book v2 (item-wise, dept     BR-214      Store
             split)                                       

  FR-066 --  Store Production Module (BOM +   BR-215      Store
  FR-067     Orders)                                      

  FR-068     Store Production Transfer to     BR-216      Store
             CTN/LGR/Pusa                                 

  FR-069     Consolidated Stock Toggle (Stock BR-217      Store
             View)                                        
  ---------- -------------------------------- ----------- --------------

This SRS document is version controlled. Any changes to requirements
after initial sign-off must follow the Change Request process defined in
the Project Management Plan. All changes require impact assessment
across design, code, and test artifacts.

  ---------------- ---------------- ---------------- ----------------
  **Prepared By**  **Reviewed By**  **Approved By**  **Date**

  CMS Project Team Solution         Project Sponsor  June 2026
                   Architect                         
  ---------------- ---------------- ---------------- ----------------
