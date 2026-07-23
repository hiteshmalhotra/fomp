**CANTEEN MANAGEMENT SYSTEM (CMS)**

**API DESIGN DOCUMENT**

Document No: CMS-ADD-009

Version: 1.0 \| Status: Draft \| Date: June 2026

  ---------------- ---------------- ---------------- -----------------
    **Version**        **Date**        **Author**     **Description**

        1.0           June 2026       CMS API Team     Initial Draft
  ---------------- ---------------- ---------------- -----------------

**1. API OVERVIEW & CONVENTIONS**

**1.1 Purpose**

This document defines the complete REST API specification for the
Canteen Management System (CMS). It covers all endpoints exposed by the
Spring Cloud Gateway (port 8080), which acts as the single entry point
for all client traffic. Each microservice\'s APIs are grouped by
service, with full endpoint lists, request/response schemas,
authentication requirements, error codes, and example payloads.

**1.2 Architecture Overview**

+-----------------------------------------------------------------+
| React 18 Frontend (port 3000)                                   |
|                                                                 |
| \|                                                              |
|                                                                 |
| \| HTTPS (all API calls to /api/\*)                             |
|                                                                 |
| v                                                               |
|                                                                 |
| Spring Cloud Gateway (port 8080) ← Single entry point           |
|                                                                 |
| \|                                                              |
|                                                                 |
| \| Routes via Eureka service discovery                          |
|                                                                 |
| \|                                                              |
|                                                                 |
| ┌────┴────────────────────────────────────┐                     |
|                                                                 |
| │ │                                                             |
|                                                                 |
| v v                                                             |
|                                                                 |
| user-service:8081 store-service:8082                            |
|                                                                 |
| notification-service:8083 kitchen-service:8084                  |
|                                                                 |
| canteen-service:8085 audit-service:8086                         |
|                                                                 |
| account-service:8087 (PLANNED)                                  |
+-----------------------------------------------------------------+

**1.3 Base URL & Versioning**

  ------------------- ----------------------------------------------
     **Parameter**                      **Value**

      **Base URL                  http://localhost:8080
    (Development)**   

      **Base URL                   https://cms.org/api
    (Production)**    

     **API Version           /api/v1/ (all current endpoints)
       Prefix**       

   **Content-Type**   application/json (all requests and responses)

      **Character                         UTF-8
      Encoding**      

   **API Versioning      URI path versioning: /api/v1/, /api/v2/.
      Strategy**       Breaking changes create a new version. Minor
                        additions are backward compatible within a
                                         version.
  ------------------- ----------------------------------------------

**1.4 Gateway Route Prefixes**

  ---------------------------- --------------------------- --------------------------------
       **Gateway Prefix**             **Routed To**           **Service Name (Eureka)**

       /api/v1/auth/\*\*            user-service:8081                USER-SERVICE

       /api/v1/users/\*\*           user-service:8081                USER-SERVICE

       /api/v1/store/\*\*          store-service:8082               STORE-SERVICE

   /api/v1/notifications/\*\*   notification-service:8083        NOTIFICATION-SERVICE

      /api/v1/kitchen/\*\*        kitchen-service:8084             KITCHEN-SERVICE

      /api/v1/canteen/\*\*        canteen-service:8085             CANTEEN-SERVICE

       /api/v1/audit/\*\*          audit-service:8086               AUDIT-SERVICE

     /api/v1/accounts/\*\*        account-service:8087             ACCOUNT-SERVICE
                                        (PLANNED)          
  ---------------------------- --------------------------- --------------------------------

**1.5 Authentication**

- All endpoints except /api/v1/auth/login and /api/v1/auth/verify-otp
  require a valid JWT in the Authorization header.

- Format: Authorization: Bearer \<access_token\>

- JWT is signed with HS256 algorithm. Secret key is externalized in
  Spring Cloud Config.

- JWT claims: sub (email), userId, role, jti (unique token ID for
  blacklist checking). Expiry: 15 minutes.

- Refresh token: 7-day expiry, stored in httpOnly cookie. Used to
  silently refresh access tokens via /api/v1/auth/refresh.

- JWT blacklisting: On logout, jti is stored in Redis (key:
  blacklist:{jti}, TTL = remaining token expiry). Gateway\'s
  JwtAuthenticationFilter rejects blacklisted tokens.

**1.6 Standard Error Response Format**

+-----------------------------------------------------------------+
| {                                                               |
|                                                                 |
| \"timestamp\": \"2026-06-15T10:30:00Z\",                        |
|                                                                 |
| \"status\": 400,                                                |
|                                                                 |
| \"error\": \"Bad Request\",                                     |
|                                                                 |
| \"message\": \"Validation failed for field \'email\': must not  |
| be blank\",                                                     |
|                                                                 |
| \"path\": \"/api/v1/users\",                                    |
|                                                                 |
| \"correlationId\": \"550e8400-e29b-41d4-a716-446655440000\"     |
|                                                                 |
| }                                                               |
+-----------------------------------------------------------------+

**1.7 Standard HTTP Status Codes**

  ---------- ----------------------- ---------------------------------
   **Code**        **Status**                  **When Used**

   **200**           **OK**             Successful GET, PUT, PATCH
                                      operations returning a response
                                                   body

   **201**         **Created**        Successful POST that creates a
                                       new resource. Location header
                                                 included.

   **204**       **No Content**         Successful DELETE or action
                                       endpoints that return no body

   **400**       **Bad Request**     Request body validation failures
                                      (field missing, invalid format,
                                           constraint violation)

   **401**      **Unauthorized**     Missing, expired, or invalid JWT
                                                   token

   **403**        **Forbidden**         Valid JWT but insufficient
                                     role/permission for the requested
                                                 resource

   **404**        **Not Found**      Requested resource does not exist

   **409**        **Conflict**        Duplicate resource (e.g., email
                                     already registered, duplicate PO
                                                line item)

   **422**       **Unprocessable      Business rule violation (e.g.,
                    Entity**            insufficient stock, invalid
                                            status transition)

   **429**    **Too Many Requests**  Rate limit exceeded. Retry-After
                                             header included.

   **500**      **Internal Server      Unexpected server-side error.
                     Error**             Logged and correlated by
                                             X-Correlation-ID.

   **503**   **Service Unavailable**      Downstream microservice
                                       unavailable (circuit breaker
                                                   open)
  ---------- ----------------------- ---------------------------------

**1.8 Pagination Convention**

+-----------------------------------------------------------------+
| GET /api/v1/store/items?page=0&size=20&sort=name,asc            |
|                                                                 |
| Response:                                                       |
|                                                                 |
| {                                                               |
|                                                                 |
| \"content\": \[ \...items\... \],                               |
|                                                                 |
| \"page\": 0,                                                    |
|                                                                 |
| \"size\": 20,                                                   |
|                                                                 |
| \"totalElements\": 148,                                         |
|                                                                 |
| \"totalPages\": 8,                                              |
|                                                                 |
| \"last\": false                                                 |
|                                                                 |
| }                                                               |
|                                                                 |
| Default: page=0, size=20. Maximum size=100.                     |
|                                                                 |
| Sort: ?sort=fieldName,asc\|desc. Multiple sorts:                |
| ?sort=name,asc&sort=createdAt,desc                              |
+-----------------------------------------------------------------+

**1.9 Rate Limiting**

  ---------------------- --------------------- ---------------------
    **Endpoint Group**         **Limit**       **Redis Key Pattern**

     POST /auth/login      **5 attempts / 1       rate:login:{ip}
                             minute / IP**     

  POST /auth/request-otp   **3 attempts / 5      rate:otp:{email}
                           minutes / email**   

   All other /auth/\*\*     **20 requests /        rate:api:{ip}
        endpoints            minute / IP**     

    All authenticated      **100 requests /      rate:api:{userId}
        endpoints          minute / userId**   
  ---------------------- --------------------- ---------------------

**2. USER-SERVICE APIs --- AUTHENTICATION & USER MANAGEMENT**

**2.1 Base Path: /api/v1/auth**

The authentication APIs implement a two-factor login flow: password
verification followed by email OTP. JWT tokens are issued after
successful OTP verification. These endpoints are handled by user-service
(port 8081) routed through the gateway.

  ------------ ------------------------------ ---------- -------------- -------------------
   **Method**             **Path**             **Auth**    **Roles**      **Description**

    **POST**         /api/v1/auth/login           No         Public      Step 1: Validate
                                                                         email + password.
                                                                          Returns partial
                                                                        auth token for OTP
                                                                               step.

    **POST**      /api/v1/auth/request-otp        No         Public     Request OTP resend
                                                                         for given email.
                                                                          Rate-limited to
                                                                              3/5min.

    **POST**      /api/v1/auth/verify-otp         No         Public     Step 2: Submit OTP.
                                                                        Returns JWT access
                                                                           token + sets
                                                                          refresh cookie.

    **POST**        /api/v1/auth/refresh          No         Public       Exchange valid
                                                                        refresh cookie for
                                                                         new access token.

    **POST**        /api/v1/auth/logout          JWT       All roles    Blacklists current
                                                                          JWT jti. Clears
                                                                          refresh cookie.

    **POST**    /api/v1/auth/change-password     JWT       All roles          Change
                                                                           authenticated
                                                                            user\'s own
                                                                        password (requires
                                                                        current password).
  ------------ ------------------------------ ---------- -------------- -------------------

**2.1.1 POST /api/v1/auth/login --- Request Body**

  ------------ ---------- -------------- -------------------------------------
   **Field**    **Type**   **Required**      **Description / Validation**

     email       String      **Yes**      Valid email format. Max 255 chars.
                                              Must be a registered user.

    password     String      **Yes**       Plain text password. Min 8 chars.
                                             Compared against BCrypt hash.
  ------------ ---------- -------------- -------------------------------------

**2.1.2 POST /api/v1/auth/login --- Response (200 OK)**

+-----------------------------------------------------------------+
| {                                                               |
|                                                                 |
| \"message\": \"OTP sent to your registered email. Please        |
| verify.\",                                                      |
|                                                                 |
| \"email\": \"admin@cms.org\",                                   |
|                                                                 |
| \"otpExpiresInSeconds\": 300                                    |
|                                                                 |
| }                                                               |
|                                                                 |
| Error Responses:                                                |
|                                                                 |
| 401: { \"message\": \"Invalid email or password\" }             |
|                                                                 |
| 401: { \"message\": \"Account is disabled. Contact              |
| administrator.\" }                                              |
|                                                                 |
| 429: { \"message\": \"Too many login attempts. Try again after  |
| 60 seconds.\",                                                  |
|                                                                 |
| \"retryAfterSeconds\": 60 }                                     |
+-----------------------------------------------------------------+

**2.1.3 POST /api/v1/auth/verify-otp --- Request & Response**

  ------------ ---------- -------------- -------------------------------------
   **Field**    **Type**   **Required**      **Description / Validation**

     email       String      **Yes**     Email address for which OTP was sent

      otp        String      **Yes**      6-digit OTP code received via email
  ------------ ---------- -------------- -------------------------------------

+-----------------------------------------------------------------+
| Response (200 OK):                                              |
|                                                                 |
| {                                                               |
|                                                                 |
| \"accessToken\": \"eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9\...\",  |
|                                                                 |
| \"tokenType\": \"Bearer\",                                      |
|                                                                 |
| \"expiresIn\": 900,                                             |
|                                                                 |
| \"user\": {                                                     |
|                                                                 |
| \"id\": \"550e8400-e29b-41d4-a716-446655440000\",               |
|                                                                 |
| \"firstName\": \"Rajesh\",                                      |
|                                                                 |
| \"lastName\": \"Kumar\",                                        |
|                                                                 |
| \"email\": \"admin@cms.org\",                                   |
|                                                                 |
| \"role\": \"ROLE_ADMIN\"                                        |
|                                                                 |
| }                                                               |
|                                                                 |
| }                                                               |
|                                                                 |
| Set-Cookie: refreshToken=\<token\>; HttpOnly; Secure;           |
| SameSite=Strict; Max-Age=604800                                 |
|                                                                 |
| Error Responses:                                                |
|                                                                 |
| 401: { \"message\": \"Invalid or expired OTP\" }                |
+-----------------------------------------------------------------+

**2.2 Base Path: /api/v1/users**

User management endpoints for admin user CRUD and self-service profile
viewing. All endpoints require JWT authentication.

  ------------ ---------------------------------- ---------- -------------- -------------------
   **Method**               **Path**               **Auth**    **Roles**      **Description**

    **GET**              /api/v1/users               JWT       ROLE_ADMIN   List all users with
                                                                              pagination and
                                                                               optional role
                                                                                  filter.

    **POST**             /api/v1/users               JWT       ROLE_ADMIN    Create a new user
                                                                             account. Returns
                                                                              201 + Location
                                                                                  header.

    **GET**            /api/v1/users/{id}            JWT       ROLE_ADMIN     Get user by ID.

    **PUT**            /api/v1/users/{id}            JWT       ROLE_ADMIN   Update user details
                                                                               (name, role).
                                                                             Cannot update own
                                                                                   role.

   **PATCH**    /api/v1/users/{id}/toggle-status     JWT       ROLE_ADMIN   Enable or disable a
                                                                               user account.
                                                                              Returns updated
                                                                                  status.

   **DELETE**          /api/v1/users/{id}            JWT       ROLE_ADMIN    Soft-delete: sets
                                                                             is_enabled=false.
                                                                             Cannot delete own
                                                                                 account.

    **GET**             /api/v1/users/me             JWT       All roles       Get own user
                                                                             profile from JWT
                                                                                  claims.
  ------------ ---------------------------------- ---------- -------------- -------------------

**2.2.1 POST /api/v1/users --- Request Body**

  ------------ ---------- -------------- -------------------------------------
   **Field**    **Type**   **Required**      **Description / Validation**

   firstName     String      **Yes**      1--100 characters. Letters, spaces,
                                                     hyphens only.

    lastName     String      **Yes**      1--100 characters. Letters, spaces,
                                                     hyphens only.

     email       String      **Yes**        Valid email. Must be unique in
                                                system. Max 255 chars.

    password     String      **Yes**         8--64 chars. Must contain: 1
                                          uppercase, 1 lowercase, 1 digit, 1
                                                     special char.

      role       String      **Yes**              One of: ROLE_ADMIN,
                                                  ROLE_STORE_MANAGER,
                                                 ROLE_KITCHEN_MANAGER,
                                                 ROLE_CANTEEN_MANAGER,
                                            ROLE_ACCOUNT_MANAGER, ROLE_USER
  ------------ ---------- -------------- -------------------------------------

+-----------------------------------------------------------------+
| Response (201 Created):                                         |
|                                                                 |
| Location: /api/v1/users/550e8400-e29b-41d4-a716-446655440001    |
|                                                                 |
| {                                                               |
|                                                                 |
| \"id\": \"550e8400-e29b-41d4-a716-446655440001\",               |
|                                                                 |
| \"firstName\": \"Sunita\",                                      |
|                                                                 |
| \"lastName\": \"Sharma\",                                       |
|                                                                 |
| \"email\": \"store@cms.org\",                                   |
|                                                                 |
| \"role\": \"ROLE_STORE_MANAGER\",                               |
|                                                                 |
| \"isEnabled\": true,                                            |
|                                                                 |
| \"createdAt\": \"2026-06-15T10:30:00Z\"                         |
|                                                                 |
| }                                                               |
|                                                                 |
| Error Responses:                                                |
|                                                                 |
| 409: { \"message\": \"User with email store@cms.org already     |
| exists\" }                                                      |
|                                                                 |
| 400: { \"message\": \"Validation failed: password must be at    |
| least 8 characters\" }                                          |
+-----------------------------------------------------------------+

**3. STORE-SERVICE APIs**

**3.1 Overview**

The store-service (port 8082) manages item master data, supplier master
data, stock levels, purchase orders, transfer challans, and the stock
ledger. All endpoints require JWT authentication with appropriate
role-based access control.

**3.2 Item Category APIs --- /api/v1/store/categories**

  ------------ --------------------------------------------- ---------- -------------------- -------------------
   **Method**                    **Path**                     **Auth**       **Roles**         **Description**

    **GET**              /api/v1/store/categories               JWT          All roles         List all active
                                                                                             item categories. No
                                                                                              pagination (small
                                                                                                  dataset).

    **POST**             /api/v1/store/categories               JWT         ROLE_ADMIN,       Create a new item
                                                                         ROLE_STORE_MANAGER       category.

    **GET**            /api/v1/store/categories/{id}            JWT          All roles       Get category by ID.

    **PUT**            /api/v1/store/categories/{id}            JWT         ROLE_ADMIN,        Update category
                                                                         ROLE_STORE_MANAGER    name, code, or
                                                                                                description.

   **PATCH**    /api/v1/store/categories/{id}/toggle-status     JWT          ROLE_ADMIN          Activate or
                                                                                                deactivate a
                                                                                                  category.
  ------------ --------------------------------------------- ---------- -------------------- -------------------

**3.3 Store Location APIs --- /api/v1/store/locations**

  ------------ -------------------------------------------- ---------- -------------- -------------------
   **Method**                    **Path**                    **Auth**    **Roles**      **Description**

    **GET**              /api/v1/store/locations               JWT       All roles      List all active
                                                                                       store locations.

    **POST**             /api/v1/store/locations               JWT       ROLE_ADMIN   Create a new store
                                                                                           location.

    **GET**            /api/v1/store/locations/{id}            JWT       All roles    Get location by ID.

    **PUT**            /api/v1/store/locations/{id}            JWT       ROLE_ADMIN     Update location
                                                                                        name, code, or
                                                                                           address.

   **PATCH**    /api/v1/store/locations/{id}/toggle-status     JWT       ROLE_ADMIN       Activate or
                                                                                      deactivate a store
                                                                                           location.
  ------------ -------------------------------------------- ---------- -------------- -------------------

**3.4 Item Master APIs --- /api/v1/store/items**

  ------------ ---------------------------------------- ---------- -------------------- -------------------
   **Method**                  **Path**                  **Auth**       **Roles**         **Description**

    **GET**              /api/v1/store/items               JWT          All roles         List items with
                                                                                        pagination. Filter:
                                                                                           ?categoryId=,
                                                                                            ?isActive=,
                                                                                             ?search=

    **POST**             /api/v1/store/items               JWT         ROLE_ADMIN,      Create a new item.
                                                                    ROLE_STORE_MANAGER     Returns 201 +
                                                                                             Location.

    **GET**            /api/v1/store/items/{id}            JWT          All roles       Get item by ID with
                                                                                           full details
                                                                                         including current
                                                                                        weighted avg price.

    **PUT**            /api/v1/store/items/{id}            JWT         ROLE_ADMIN,          Update item
                                                                    ROLE_STORE_MANAGER    details. Cannot
                                                                                         change item code.

   **PATCH**    /api/v1/store/items/{id}/toggle-status     JWT         ROLE_ADMIN,          Activate or
                                                                    ROLE_STORE_MANAGER  deactivate an item.

    **GET**     /api/v1/store/items/{id}/price-history     JWT         ROLE_ADMIN,       Get price history
                                                                    ROLE_STORE_MANAGER   for an item with
                                                                                            pagination.

    **GET**         /api/v1/store/items/low-stock          JWT         ROLE_ADMIN,       List items where
                                                                    ROLE_STORE_MANAGER   current stock \<
                                                                                           reorder_level
                                                                                            across any
                                                                                             location.
  ------------ ---------------------------------------- ---------- -------------------- -------------------

**3.4.1 POST /api/v1/store/items --- Request Body**

  --------------- ---------- -------------- -------------------------------------
     **Field**     **Type**   **Required**      **Description / Validation**

    categoryId       UUID       **Yes**      Must reference an active category.

       name         String      **Yes**        1--200 characters. Unique name
                                                        recommended.

       code         String      **Yes**          1--50 chars. Alphanumeric +
                                             dash/underscore. Unique. Immutable
                                                       after creation.

       unit         String      **Yes**       One of: kg, litre, piece, packet,
                                                          box, gram

   reorderLevel     Number      **Yes**        Non-negative decimal. Quantity
                                                trigger for low-stock alerts.

   maxStockLevel    Number      **Yes**       Non-negative decimal. Must be \>=
                                                        reorderLevel.
  --------------- ---------- -------------- -------------------------------------

**3.5 Supplier APIs --- /api/v1/store/suppliers**

  ------------ --------------------------------------------- ---------- -------------------- -------------------
   **Method**                    **Path**                     **Auth**       **Roles**         **Description**

    **GET**               /api/v1/store/suppliers               JWT         ROLE_ADMIN,      List all suppliers
                                                                         ROLE_STORE_MANAGER   with pagination.
                                                                                             Filter: ?isActive=

    **POST**              /api/v1/store/suppliers               JWT         ROLE_ADMIN,         Create a new
                                                                         ROLE_STORE_MANAGER       supplier.

    **GET**            /api/v1/store/suppliers/{id}             JWT         ROLE_ADMIN,      Get supplier by ID.
                                                                         ROLE_STORE_MANAGER  

    **PUT**            /api/v1/store/suppliers/{id}             JWT         ROLE_ADMIN,        Update supplier
                                                                         ROLE_STORE_MANAGER       details.

   **PATCH**    /api/v1/store/suppliers/{id}/toggle-status      JWT          ROLE_ADMIN          Activate or
                                                                                                deactivate a
                                                                                                  supplier.

    **GET**         /api/v1/store/suppliers/{id}/items          JWT         ROLE_ADMIN,       List items linked
                                                                         ROLE_STORE_MANAGER   to this supplier
                                                                                               with negotiated
                                                                                                   prices.

    **POST**        /api/v1/store/suppliers/{id}/items          JWT         ROLE_ADMIN,       Link an item to a
                                                                         ROLE_STORE_MANAGER    supplier with a
                                                                                              negotiated price.

    **PUT**     /api/v1/store/suppliers/{id}/items/{itemId}     JWT         ROLE_ADMIN,       Update negotiated
                                                                         ROLE_STORE_MANAGER      price for a
                                                                                                supplier-item
                                                                                                  mapping.
  ------------ --------------------------------------------- ---------- -------------------- -------------------

**3.6 Stock APIs --- /api/v1/store/stock**

  ------------ ------------------------------------------- ---------- ---------------------- --------------------------
   **Method**                   **Path**                    **Auth**        **Roles**             **Description**

    **GET**                /api/v1/store/stock                JWT          ROLE_ADMIN,       Get current stock levels.
                                                                        ROLE_STORE_MANAGER     Filter: ?locationId=,
                                                                                                     ?itemId=,
                                                                                                 ?belowReorder=true

    **GET**     /api/v1/store/stock/{itemId}/{locationId}     JWT          ROLE_ADMIN,        Get stock for a specific
                                                                        ROLE_STORE_MANAGER       item at a specific
                                                                                                     location.

    **GET**            /api/v1/store/stock/ledger             JWT          ROLE_ADMIN,       Query ledger entries with
                                                                        ROLE_STORE_MANAGER       filter: ?itemId=,
                                                                                               ?locationId=, ?from=,
                                                                                                ?to=, ?movementType=

    **POST**           /api/v1/store/stock/adjust             JWT           ROLE_ADMIN        Manual stock adjustment
                                                                                             (opening balance, physical
                                                                                               verification). Creates
                                                                                              MANUAL_ADJUSTMENT ledger
                                                                                                       entry.

    **GET**                /api/v1/store/stock                JWT          ROLE_ADMIN,       Get current stock levels.
                                                                        ROLE_STORE_MANAGER     Filter: ?locationId=,
                                                                                                     ?itemId=,
                                                                                                ?belowReorder=true,
                                                                                              ?includeWorkInStore=true
                                                                                              (adds consolidated qty =
                                                                                                raw + locked qty in
                                                                                                   untransferred
                                                                                              semi-finished stock, per
                                                                                                     BOM ratio)

    **GET**        /api/v1/store/stock/days-remaining         JWT          ROLE_ADMIN,         Get days-of-stock per
                                                                        ROLE_STORE_MANAGER   item: Days_Left = current
                                                                                                qty / 7-day rolling
                                                                                             average daily consumption.
                                                                                               Filter: ?locationId=,
                                                                                                      ?itemId=

    **GET**               /api/v1/store/daybook               JWT          ROLE_ADMIN,       Get item-wise Day Book for
                                                                       ROLE_STORE_MANAGER,    a date: Opening, Receipt
                                                                       ROLE_ACCOUNT_MANAGER    (PO/Langar/CTN/Other),
                                                                                              Return (Purchase/Other),
                                                                                              Transfer (CTN/LGR/Pusa),
                                                                                              Production Consumption,
                                                                                                Production Receipt,
                                                                                             Wastage, Closing. Params:
                                                                                                ?locationId=, date=
                                                                                                     (required)
  ------------ ------------------------------------------- ---------- ---------------------- --------------------------

**3.7 Purchase Order APIs --- /api/v1/store/purchase-orders**

  ------------ --------------------------------------------------- ---------- -------------------- -----------------------
   **Method**                       **Path**                        **Auth**       **Roles**           **Description**

    **GET**               /api/v1/store/purchase-orders               JWT         ROLE_ADMIN,           List POs with
                                                                               ROLE_STORE_MANAGER    pagination. Filter:
                                                                                                   ?status=, ?supplierId=,
                                                                                                    ?locationId=, ?from=,
                                                                                                            ?to=

    **POST**              /api/v1/store/purchase-orders               JWT      ROLE_STORE_MANAGER  Create new PO in DRAFT
                                                                                                   status. Auto-generates
                                                                                                         PO number.

    **GET**            /api/v1/store/purchase-orders/{id}             JWT         ROLE_ADMIN,       Get full PO with all
                                                                               ROLE_STORE_MANAGER        line items.

    **PUT**            /api/v1/store/purchase-orders/{id}             JWT      ROLE_STORE_MANAGER     Update PO header
                                                                                                    details. Only allowed
                                                                                                      in DRAFT status.

    **POST**        /api/v1/store/purchase-orders/{id}/lines          JWT      ROLE_STORE_MANAGER   Add a line item to a
                                                                                                          DRAFT PO.

    **PUT**     /api/v1/store/purchase-orders/{id}/lines/{lineId}     JWT      ROLE_STORE_MANAGER  Update an existing line
                                                                                                     item. Only in DRAFT
                                                                                                           status.

   **DELETE**   /api/v1/store/purchase-orders/{id}/lines/{lineId}     JWT      ROLE_STORE_MANAGER  Remove a line item from
                                                                                                         a DRAFT PO.

   **PATCH**         /api/v1/store/purchase-orders/{id}/send          JWT      ROLE_STORE_MANAGER  Transition PO: DRAFT →
                                                                                                    SENT. Publishes Kafka
                                                                                                     event \'po-sent\'.
                                                                                                   Sends email to supplier
                                                                                                             via
                                                                                                    notification-service.

   **PATCH**       /api/v1/store/purchase-orders/{id}/receive         JWT      ROLE_STORE_MANAGER    Record full/partial
                                                                                                     GRN. Updates stock,
                                                                                                    ledger, weighted avg
                                                                                                      price. Publishes
                                                                                                    \'po-received\' Kafka
                                                                                                           event.

   **PATCH**        /api/v1/store/purchase-orders/{id}/cancel         JWT         ROLE_ADMIN,      Cancel a PO. Only DRAFT
                                                                               ROLE_STORE_MANAGER   or SENT status can be
                                                                                                         cancelled.
  ------------ --------------------------------------------------- ---------- -------------------- -----------------------

**3.7.1 POST /api/v1/store/purchase-orders --- Request Body**

  --------------------------- ---------- -------------- -------------------------------------
           **Field**           **Type**   **Required**      **Description / Validation**

          supplierId             UUID       **Yes**      Must reference an active supplier.

          locationId             UUID       **Yes**      Destination store location. Must be
                                                                       active.

     expectedDeliveryDate        Date        **No**      ISO 8601 date (YYYY-MM-DD). Must be
                                                                    future date.

             notes              String       **No**          Free text. Max 1000 chars.

             lines              Array       **Yes**        At least 1 line item required.

       lines\[\].itemId          UUID       **Yes**        Must reference an active item.

   lines\[\].orderedQuantity    Number      **Yes**     Positive decimal. Cannot exceed item
                                                                  max stock level.

      lines\[\].unitPrice       Number      **Yes**      Positive decimal with max 4 decimal
                                                                       places.
  --------------------------- ---------- -------------- -------------------------------------

**3.7.2 PATCH /api/v1/store/purchase-orders/{id}/receive --- Request
Body**

  ------------------------------------ ---------- -------------- -------------------------------------
               **Field**                **Type**   **Required**      **Description / Validation**

             receivedLines               Array       **Yes**       Array of line-level GRN entries.

        receivedLines\[\].lineId          UUID       **Yes**            ID of the PO line item.

   receivedLines\[\].receivedQuantity    Number      **Yes**        Quantity received. Must be \<=
                                                                   (ordered - previously received).

     receivedLines\[\].receivedDate     DateTime      **No**       ISO 8601. Defaults to NOW if not
                                                                               provided.

                 notes                   String       **No**          GRN remarks. Max 500 chars.
  ------------------------------------ ---------- -------------- -------------------------------------

**3.8 Transfer Challan APIs --- /api/v1/store/challans**

  ------------ -------------------------------------- ---------- -------------------- -------------------------
   **Method**                 **Path**                 **Auth**       **Roles**            **Description**

    **GET**            /api/v1/store/challans            JWT         ROLE_ADMIN,         List challans with
                                                                  ROLE_STORE_MANAGER     pagination. Filter:
                                                                                              ?status=,
                                                                                         ?sourceLocationId=,
                                                                                          ?destLocationId=

    **POST**           /api/v1/store/challans            JWT      ROLE_STORE_MANAGER    Create new challan in
                                                                                            DRAFT status.
                                                                                       Auto-generates challan
                                                                                               number.

    **GET**         /api/v1/store/challans/{id}          JWT         ROLE_ADMIN,      Get full challan with all
                                                                  ROLE_STORE_MANAGER    line items and status
                                                                                              history.

    **PUT**         /api/v1/store/challans/{id}          JWT      ROLE_STORE_MANAGER  Update challan header or
                                                                                           lines. Only in
                                                                                       DRAFT/SUBMITTED status.

   **PATCH**     /api/v1/store/challans/{id}/submit      JWT      ROLE_STORE_MANAGER     DRAFT → SUBMITTED.
                                                                                       Challan is now awaiting
                                                                                              approval.

   **PATCH**    /api/v1/store/challans/{id}/approve      JWT         ROLE_ADMIN,        SUBMITTED → APPROVED.
                                                                  ROLE_STORE_MANAGER     Signals OK to pack.

   **PATCH**    /api/v1/store/challans/{id}/dispatch     JWT      ROLE_STORE_MANAGER   APPROVED → DISPATCHED.
                                                                                         Deducts stock from
                                                                                          source. Publishes
                                                                                       \'challan-dispatched\'.

   **PATCH**    /api/v1/store/challans/{id}/receive      JWT      ROLE_STORE_MANAGER   DISPATCHED → RECEIVED.
                                                                                          Credits stock at
                                                                                       destination. Publishes
                                                                                        \'challan-received\'.

   **PATCH**     /api/v1/store/challans/{id}/cancel      JWT         ROLE_ADMIN,        Cancel challan. Only
                                                                  ROLE_STORE_MANAGER  DRAFT or SUBMITTED can be
                                                                                             cancelled.
  ------------ -------------------------------------- ---------- -------------------- -------------------------

**3.9 Store Production APIs --- /api/v1/store/production**

  ------------ --------------------------------------------------- ---------- ------------------------ ---------------------------
   **Method**                       **Path**                        **Auth**         **Roles**               **Description**

    **GET**             **/api/v1/store/production/bom**            **JWT**        **ROLE_ADMIN,         **List Store Production
                                                                                ROLE_STORE_MANAGER**    BOMs. Filter: ?isActive=,
                                                                                                            ?outputItemId=**

    **POST**            **/api/v1/store/production/bom**            **JWT**        **ROLE_ADMIN,         **Create a BOM: output
                                                                                ROLE_STORE_MANAGER**       item + list of raw
                                                                                                       ingredients with ratios.**

    **GET**           **/api/v1/store/production/bom/{id}**         **JWT**        **ROLE_ADMIN,          **Get BOM detail with
                                                                                ROLE_STORE_MANAGER**       ingredient list.**

    **PUT**           **/api/v1/store/production/bom/{id}**         **JWT**        **ROLE_ADMIN,              **Update BOM
                                                                                ROLE_STORE_MANAGER**    ingredients/ratios/output
                                                                                                               quantity.**

    **GET**            **/api/v1/store/production/orders**          **JWT**        **ROLE_ADMIN,         **List Store Production
                                                                                ROLE_STORE_MANAGER**    Orders. Filter: ?status=,
                                                                                                         ?bomId=, ?locationId=,
                                                                                                             ?from=, ?to=**

    **POST**           **/api/v1/store/production/orders**          **JWT**    **ROLE_STORE_MANAGER**  **Create a production order
                                                                                                          referencing a BOM and
                                                                                                         target output quantity.
                                                                                                           Validates raw stock
                                                                                                             availability.**

    **GET**         **/api/v1/store/production/orders/{id}**        **JWT**        **ROLE_ADMIN,         **Get production order
                                                                                ROLE_STORE_MANAGER**            detail.**

   **PATCH**    **/api/v1/store/production/orders/{id}/complete**   **JWT**    **ROLE_STORE_MANAGER**    **Mark order COMPLETED:
                                                                                                       deducts raw item stock per
                                                                                                          BOM ratio (Production
                                                                                                          Consumption), creates
                                                                                                       semi-finished stock flagged
                                                                                                          is_transferred=FALSE
                                                                                                         (Production Receipt).**

   **PATCH**     **/api/v1/store/production/orders/{id}/cancel**    **JWT**        **ROLE_ADMIN,           **Cancel a PENDING
                                                                                ROLE_STORE_MANAGER**   production order. No stock
                                                                                                                impact.**
  ------------ --------------------------------------------------- ---------- ------------------------ ---------------------------

**4. KITCHEN-SERVICE APIs**

**4.1 Overview**

The kitchen-service (port 8084) manages recipes, production orders, raw
material and semi-finished stock in kitchens, kitchen-to-kitchen
transfers, and the kitchen ledger.

**4.2 Kitchen Location APIs --- /api/v1/kitchen/locations**

  ------------ ---------------------------------------------- ---------- -------------- -------------------
   **Method**                     **Path**                     **Auth**    **Roles**      **Description**

    **GET**              /api/v1/kitchen/locations               JWT       All roles      List all active
                                                                                        kitchen locations.

    **POST**             /api/v1/kitchen/locations               JWT       ROLE_ADMIN      Create a new
                                                                                         kitchen location.

    **GET**            /api/v1/kitchen/locations/{id}            JWT       All roles        Get kitchen
                                                                                          location by ID.

    **PUT**            /api/v1/kitchen/locations/{id}            JWT       ROLE_ADMIN     Update location
                                                                                          name, code, or
                                                                                             capacity.

   **PATCH**    /api/v1/kitchen/locations/{id}/toggle-status     JWT       ROLE_ADMIN       Activate or
                                                                                           deactivate a
                                                                                         kitchen location.
  ------------ ---------------------------------------------- ---------- -------------- -------------------

**4.3 Recipe Item APIs --- /api/v1/kitchen/recipe-items**

  ------------ ------------------------------------------------- ---------- ---------------------- -------------------
   **Method**                      **Path**                       **Auth**        **Roles**          **Description**

    **GET**              /api/v1/kitchen/recipe-items               JWT           All roles          List all recipe
                                                                                                     items. Filter:
                                                                                                       ?itemType=,
                                                                                                       ?isActive=,
                                                                                                        ?search=

    **POST**             /api/v1/kitchen/recipe-items               JWT          ROLE_ADMIN,       Create a new recipe
                                                                             ROLE_KITCHEN_MANAGER         item.

    **GET**            /api/v1/kitchen/recipe-items/{id}            JWT           All roles        Get recipe item by
                                                                                                           ID.

    **PUT**            /api/v1/kitchen/recipe-items/{id}            JWT          ROLE_ADMIN,       Update recipe item
                                                                             ROLE_KITCHEN_MANAGER       details.

   **PATCH**    /api/v1/kitchen/recipe-items/{id}/toggle-status     JWT          ROLE_ADMIN,           Activate or
                                                                             ROLE_KITCHEN_MANAGER  deactivate a recipe
                                                                                                          item.
  ------------ ------------------------------------------------- ---------- ---------------------- -------------------

**4.4 Recipe APIs --- /api/v1/kitchen/recipes**

  ------------ --------------------------------------------- ---------- ---------------------- -------------------
   **Method**                    **Path**                     **Auth**        **Roles**          **Description**

    **GET**               /api/v1/kitchen/recipes               JWT           All roles         List recipes with
                                                                                               pagination. Filter:
                                                                                                   ?isActive=,
                                                                                                    ?search=

    **POST**              /api/v1/kitchen/recipes               JWT          ROLE_ADMIN,       Create a new recipe
                                                                         ROLE_KITCHEN_MANAGER    with ingredient
                                                                                                     lines.

    **GET**            /api/v1/kitchen/recipes/{id}             JWT           All roles          Get full recipe
                                                                                                 with ingredient
                                                                                               breakdown, wastage
                                                                                               factors, estimated
                                                                                                      cost.

    **PUT**            /api/v1/kitchen/recipes/{id}             JWT          ROLE_ADMIN,          Update recipe
                                                                         ROLE_KITCHEN_MANAGER      details and
                                                                                                ingredients. Full
                                                                                                   replace of
                                                                                                ingredient list.

   **PATCH**    /api/v1/kitchen/recipes/{id}/toggle-status      JWT          ROLE_ADMIN,           Activate or
                                                                         ROLE_KITCHEN_MANAGER     deactivate a
                                                                                                     recipe.

    **GET**     /api/v1/kitchen/recipes/{id}/cost-breakdown     JWT          ROLE_ADMIN,          Detailed cost
                                                                         ROLE_KITCHEN_MANAGER     breakdown per
                                                                                                  ingredient at
                                                                                                current weighted
                                                                                                   avg price.
  ------------ --------------------------------------------- ---------- ---------------------- -------------------

**4.4.1 POST /api/v1/kitchen/recipes --- Request Body**

  ---------------------------------- ---------- -------------- -------------------------------------
              **Field**               **Type**   **Required**      **Description / Validation**

                 name                  String      **Yes**              1--200 characters.

             outputItemId               UUID       **Yes**      Must be a SEMI_FINISHED or FINISHED
                                                                           recipe item.

              batchSize                Number      **Yes**      Positive decimal. Quantity produced
                                                                            per batch.

              batchUnit                String      **Yes**     Unit of the batch output (kg, litre,
                                                                      piece, portion, batch).

        preparationTimeMinutes        Integer       **No**          Positive integer. Expected
                                                                         preparation time.

             instructions              String       **No**      SOP or preparation notes. Max 5000
                                                                              chars.

             ingredients               Array       **Yes**        At least 1 ingredient required.

   ingredients\[\].ingredientItemId     UUID       **Yes**           Must be a RAW_MATERIAL or
                                                                    SEMI_FINISHED recipe item.

   ingredients\[\].quantityPerBatch    Number      **Yes**     Positive decimal. Quantity needed per
                                                                       batch before wastage.

   ingredients\[\].wastageFactorPct    Number       **No**         0.00--100.00. Defaults to 0.

         ingredients\[\].unit          String      **Yes**         Unit of measurement for this
                                                                            ingredient.
  ---------------------------------- ---------- -------------- -------------------------------------

**4.5 Production Order APIs --- /api/v1/kitchen/production-orders**

  ------------ --------------------------------------------------- ---------- ---------------------- -------------------
   **Method**                       **Path**                        **Auth**        **Roles**          **Description**

    **GET**             /api/v1/kitchen/production-orders             JWT          ROLE_ADMIN,         List production
                                                                               ROLE_KITCHEN_MANAGER    orders. Filter:
                                                                                                          ?status=,
                                                                                                        ?kitchenId=,
                                                                                                     ?recipeId=, ?from=,
                                                                                                            ?to=

    **POST**            /api/v1/kitchen/production-orders             JWT      ROLE_KITCHEN_MANAGER   Create production
                                                                                                      order. Validates
                                                                                                       sufficient raw
                                                                                                       material stock.

    **GET**          /api/v1/kitchen/production-orders/{id}           JWT          ROLE_ADMIN,       Get full production
                                                                               ROLE_KITCHEN_MANAGER  order with logs and
                                                                                                            batch
                                                                                                       distributions.

   **PATCH**      /api/v1/kitchen/production-orders/{id}/start        JWT      ROLE_KITCHEN_MANAGER       PENDING →
                                                                                                        IN_PROGRESS.
                                                                                                      Reserves required
                                                                                                       raw materials.

   **PATCH**     /api/v1/kitchen/production-orders/{id}/complete      JWT      ROLE_KITCHEN_MANAGER     IN_PROGRESS →
                                                                                                     COMPLETED. Records
                                                                                                     actual yield, logs
                                                                                                         ingredient
                                                                                                        consumption,
                                                                                                       updates stock.

   **PATCH**       /api/v1/kitchen/production-orders/{id}/fail        JWT      ROLE_KITCHEN_MANAGER  Mark production as
                                                                                                      FAILED. Releases
                                                                                                     reserved materials.

   **PATCH**      /api/v1/kitchen/production-orders/{id}/cancel       JWT          ROLE_ADMIN,        Cancel a PENDING
                                                                               ROLE_KITCHEN_MANAGER   production order.

    **POST**    /api/v1/kitchen/production-orders/{id}/distribute     JWT      ROLE_KITCHEN_MANAGER     Record batch
                                                                                                       distribution to
                                                                                                      canteen locations
                                                                                                      after COMPLETED.
  ------------ --------------------------------------------------- ---------- ---------------------- -------------------

**4.5.1 PATCH /api/v1/kitchen/production-orders/{id}/complete ---
Request Body**

  ---------------------------------- ---------- -------------- -------------------------------------
              **Field**               **Type**   **Required**      **Description / Validation**

             actualYield               Number      **Yes**      Actual quantity produced. Positive
                                                                             decimal.

             ingredients               Array       **Yes**          Actual consumption log per
                                                                            ingredient.

   ingredients\[\].ingredientItemId     UUID       **Yes**         The ingredient item consumed.

    ingredients\[\].actualConsumed     Number      **Yes**          Quantity actually consumed.

       ingredients\[\].wastage         Number       **No**       Recorded wastage. Defaults to 0.

                notes                  String       **No**       Production notes. Max 500 chars.
  ---------------------------------- ---------- -------------- -------------------------------------

**4.6 Kitchen Stock APIs --- /api/v1/kitchen/stock**

  ------------ ------------------------------------- ---------- ---------------------- --------------------
   **Method**                **Path**                 **Auth**        **Roles**          **Description**

    **GET**     /api/v1/kitchen/stock/raw-materials     JWT          ROLE_ADMIN,       Current raw material
                                                                 ROLE_KITCHEN_MANAGER     stock. Filter:
                                                                                           ?kitchenId=,
                                                                                        ?belowReorder=true

    **GET**     /api/v1/kitchen/stock/semi-finished     JWT          ROLE_ADMIN,             Current
                                                                 ROLE_KITCHEN_MANAGER  semi-finished goods
                                                                                        stock per kitchen.

    **GET**        /api/v1/kitchen/stock/ledger         JWT          ROLE_ADMIN,          Kitchen ledger
                                                                 ROLE_KITCHEN_MANAGER    entries. Filter:
                                                                                           ?kitchenId=,
                                                                                            ?itemId=,
                                                                                         ?movementType=,
                                                                                           ?from=, ?to=
  ------------ ------------------------------------- ---------- ---------------------- --------------------

**4.7 Kitchen Transfer APIs --- /api/v1/kitchen/transfers**

  ------------ ----------------------------------------- ---------- ---------------------- --------------------
   **Method**                  **Path**                   **Auth**        **Roles**          **Description**

    **GET**            /api/v1/kitchen/transfers            JWT          ROLE_ADMIN,           List kitchen
                                                                     ROLE_KITCHEN_MANAGER     transfers with
                                                                                              pagination and
                                                                                              status filter.

    **POST**           /api/v1/kitchen/transfers            JWT      ROLE_KITCHEN_MANAGER        Create a
                                                                                            kitchen-to-kitchen
                                                                                                transfer.

    **GET**         /api/v1/kitchen/transfers/{id}          JWT          ROLE_ADMIN,       Get transfer details
                                                                     ROLE_KITCHEN_MANAGER    with line items.

   **PATCH**    /api/v1/kitchen/transfers/{id}/dispatch     JWT      ROLE_KITCHEN_MANAGER      Dispatch the
                                                                                            transfer. Deducts
                                                                                            stock from source
                                                                                                 kitchen.

   **PATCH**    /api/v1/kitchen/transfers/{id}/receive      JWT      ROLE_KITCHEN_MANAGER      Receive the
                                                                                            transfer. Credits
                                                                                           stock at destination
                                                                                                 kitchen.
  ------------ ----------------------------------------- ---------- ---------------------- --------------------

**5. CANTEEN-SERVICE APIs**

**5.1 Overview**

The canteen-service (port 8085) manages menu items, preparation orders,
consumption and wastage recording, canteen transfers, and daily report
submission/approval workflow.

**5.2 Canteen Location APIs --- /api/v1/canteen/locations**

  ------------ ---------------------------------------------- ---------- -------------- -------------------
   **Method**                     **Path**                     **Auth**    **Roles**      **Description**

    **GET**              /api/v1/canteen/locations               JWT       All roles      List all active
                                                                                        canteen locations.

    **POST**             /api/v1/canteen/locations               JWT       ROLE_ADMIN      Create a new
                                                                                         canteen location.

    **GET**            /api/v1/canteen/locations/{id}            JWT       All roles        Get canteen
                                                                                          location by ID.

    **PUT**            /api/v1/canteen/locations/{id}            JWT       ROLE_ADMIN     Update canteen
                                                                                         location details.

   **PATCH**    /api/v1/canteen/locations/{id}/toggle-status     JWT       ROLE_ADMIN       Activate or
                                                                                           deactivate a
                                                                                         canteen location.
  ------------ ---------------------------------------------- ---------- -------------- -------------------

**5.3 Menu Item APIs --- /api/v1/canteen/menu-items**

  ------------ ----------------------------------------------- ---------- ---------------------- -------------------
   **Method**                     **Path**                      **Auth**        **Roles**          **Description**

    **GET**              /api/v1/canteen/menu-items               JWT           All roles         List menu items.
                                                                                                 Filter: ?category=,
                                                                                                     ?isActive=,
                                                                                                      ?search=

    **POST**             /api/v1/canteen/menu-items               JWT          ROLE_ADMIN,        Create a new menu
                                                                           ROLE_CANTEEN_MANAGER   item linked to a
                                                                                                   kitchen recipe
                                                                                                        item.

    **GET**            /api/v1/canteen/menu-items/{id}            JWT           All roles         Get menu item by
                                                                                                         ID.

    **PUT**            /api/v1/canteen/menu-items/{id}            JWT          ROLE_ADMIN,        Update menu item
                                                                           ROLE_CANTEEN_MANAGER       details.

   **PATCH**    /api/v1/canteen/menu-items/{id}/toggle-status     JWT          ROLE_ADMIN,           Activate or
                                                                           ROLE_CANTEEN_MANAGER   deactivate a menu
                                                                                                        item.
  ------------ ----------------------------------------------- ---------- ---------------------- -------------------

**5.4 Preparation Order APIs --- /api/v1/canteen/preparation-orders**

  ------------ -------------------------------------------------- ---------- ---------------------- -------------------
   **Method**                       **Path**                       **Auth**        **Roles**          **Description**

    **GET**            /api/v1/canteen/preparation-orders            JWT          ROLE_ADMIN,        List preparation
                                                                              ROLE_CANTEEN_MANAGER    orders. Filter:
                                                                                                       ?canteenId=,
                                                                                                     ?status=, ?from=,
                                                                                                           ?to=

    **POST**           /api/v1/canteen/preparation-orders            JWT      ROLE_CANTEEN_MANAGER       Create a
                                                                                                     preparation order
                                                                                                     for a menu item.

    **GET**         /api/v1/canteen/preparation-orders/{id}          JWT          ROLE_ADMIN,         Get preparation
                                                                              ROLE_CANTEEN_MANAGER    order details.

   **PATCH**     /api/v1/canteen/preparation-orders/{id}/start       JWT      ROLE_CANTEEN_MANAGER       PENDING →
                                                                                                       IN_PROGRESS.

   **PATCH**    /api/v1/canteen/preparation-orders/{id}/complete     JWT      ROLE_CANTEEN_MANAGER     IN_PROGRESS →
                                                                                                    COMPLETED. Records
                                                                                                       actual yield,
                                                                                                     updates finished
                                                                                                       goods stock.

   **PATCH**     /api/v1/canteen/preparation-orders/{id}/cancel      JWT          ROLE_ADMIN,        Cancel a PENDING
                                                                              ROLE_CANTEEN_MANAGER  preparation order.
  ------------ -------------------------------------------------- ---------- ---------------------- -------------------

**5.5 Finished Goods Stock APIs --- /api/v1/canteen/stock**

  ------------ ------------------------------ ---------- ---------------------- -------------------
   **Method**             **Path**             **Auth**        **Roles**          **Description**

    **GET**        /api/v1/canteen/stock         JWT          ROLE_ADMIN,           Get current
                                                          ROLE_CANTEEN_MANAGER    finished goods
                                                                                stock per canteen.
                                                                                      Filter:
                                                                                   ?canteenId=,
                                                                                   ?menuItemId=

    **GET**     /api/v1/canteen/stock/ledger     JWT          ROLE_ADMIN,         Canteen ledger
                                                          ROLE_CANTEEN_MANAGER     entries with
                                                                                      filter.
  ------------ ------------------------------ ---------- ---------------------- -------------------

**5.6 Consumption & Wastage APIs**

  ------------ ----------------------------- ---------- ---------------------- -----------------------
   **Method**            **Path**             **Auth**        **Roles**            **Description**

    **GET**     /api/v1/canteen/consumption     JWT          ROLE_ADMIN,          List consumption
                                                         ROLE_CANTEEN_MANAGER     records. Filter:
                                                                                    ?canteenId=,
                                                                                ?menuItemId=, ?from=,
                                                                                    ?to=, ?shift=

    **POST**    /api/v1/canteen/consumption     JWT      ROLE_CANTEEN_MANAGER  Record consumption of a
                                                                               finished good. Deducts
                                                                                        from
                                                                                finished_goods_stock.

    **GET**       /api/v1/canteen/wastage       JWT          ROLE_ADMIN,        List wastage records.
                                                         ROLE_CANTEEN_MANAGER   Filter: ?canteenId=,
                                                                                    ?from=, ?to=,
                                                                                    ?reasonCode=

    **POST**      /api/v1/canteen/wastage       JWT      ROLE_CANTEEN_MANAGER   Record food wastage.
                                                                                    Deducts from
                                                                                finished_goods_stock.
  ------------ ----------------------------- ---------- ---------------------- -----------------------

**5.6.1 POST /api/v1/canteen/consumption --- Request Body**

  ------------ ---------- -------------- -------------------------------------
   **Field**    **Type**   **Required**      **Description / Validation**

   canteenId      UUID       **Yes**       Must reference an active canteen
                                            location that the user manages.

   menuItemId     UUID       **Yes**      Must reference an active menu item
                                                 with available stock.

    quantity     Number      **Yes**        Positive decimal. Cannot exceed
                                                   available stock.

     shift       String       **No**     BREAKFAST, LUNCH, SNACKS, or DINNER.
  ------------ ---------- -------------- -------------------------------------

**5.6.2 POST /api/v1/canteen/wastage --- Request Body**

  ------------ ---------- -------------- -------------------------------------
   **Field**    **Type**   **Required**      **Description / Validation**

   canteenId      UUID       **Yes**           Active canteen location.

   menuItemId     UUID       **Yes**        Active menu item with available
                                                        stock.

    quantity     Number      **Yes**        Positive decimal. Cannot exceed
                                                   available stock.

   reasonCode    String      **Yes**        One of: OVER_PREPARED, EXPIRED,
                                            QUALITY_ISSUE, SPILLAGE, OTHER

     notes       String       **No**        Explanation of wastage. Max 500
                                                        chars.
  ------------ ---------- -------------- -------------------------------------

**5.7 Daily Report APIs --- /api/v1/canteen/daily-reports**

  ------------ -------------------------------------------- ---------- ---------------------- ---------------------
   **Method**                    **Path**                    **Auth**        **Roles**           **Description**

    **GET**           /api/v1/canteen/daily-reports            JWT          ROLE_ADMIN,        List daily reports.
                                                                        ROLE_CANTEEN_MANAGER  Filter: ?canteenId=,
                                                                                                ?status=, ?from=,
                                                                                                      ?to=

    **POST**      /api/v1/canteen/daily-reports/generate       JWT      ROLE_CANTEEN_MANAGER   Auto-generate daily
                                                                                              report for today for
                                                                                               a specific canteen.
                                                                                                   Aggregates
                                                                                               consumption/wastage
                                                                                                      data.

    **GET**         /api/v1/canteen/daily-reports/{id}         JWT          ROLE_ADMIN,       Get full daily report
                                                                        ROLE_CANTEEN_MANAGER  with all line items.

    **PUT**         /api/v1/canteen/daily-reports/{id}         JWT      ROLE_CANTEEN_MANAGER   Update remarks on a
                                                                                                  DRAFT report.

   **PATCH**    /api/v1/canteen/daily-reports/{id}/submit      JWT      ROLE_CANTEEN_MANAGER   DRAFT → SUBMITTED.
                                                                                                Report locked for
                                                                                                editing. Sent for
                                                                                                  admin review.

   **PATCH**    /api/v1/canteen/daily-reports/{id}/approve     JWT           ROLE_ADMIN       SUBMITTED → APPROVED.
                                                                                                Report finalized.

   **PATCH**    /api/v1/canteen/daily-reports/{id}/reject      JWT           ROLE_ADMIN       SUBMITTED → REJECTED.
                                                                                                  Must include
                                                                                                rejectionReason.
                                                                                               Manager can revise
                                                                                                  and resubmit.
  ------------ -------------------------------------------- ---------- ---------------------- ---------------------

**5.8 Canteen Transfer APIs --- /api/v1/canteen/transfers**

  ------------ ----------------------------------------- ---------- ---------------------- --------------------
   **Method**                  **Path**                   **Auth**        **Roles**          **Description**

    **GET**            /api/v1/canteen/transfers            JWT          ROLE_ADMIN,           List canteen
                                                                     ROLE_CANTEEN_MANAGER     transfers with
                                                                                                 filter.

    **POST**           /api/v1/canteen/transfers            JWT      ROLE_CANTEEN_MANAGER        Create a
                                                                                            canteen-to-canteen
                                                                                                transfer.

   **PATCH**    /api/v1/canteen/transfers/{id}/dispatch     JWT      ROLE_CANTEEN_MANAGER   Dispatch transfer.
                                                                                           Deducts from source
                                                                                              canteen stock.

   **PATCH**    /api/v1/canteen/transfers/{id}/receive      JWT      ROLE_CANTEEN_MANAGER   Receive transfer.
                                                                                           Credits destination
                                                                                              canteen stock.
  ------------ ----------------------------------------- ---------- ---------------------- --------------------

**6. NOTIFICATION-SERVICE & AUDIT-SERVICE APIs**

**6.1 Notification-Service APIs --- /api/v1/notifications**

The notification-service (port 8083) is primarily event-driven: it
consumes Kafka events and sends emails. The following REST endpoints are
exposed for administrators to monitor notification delivery status.

  ------------ ---------------------------------- ---------- -------------- -------------------
   **Method**               **Path**               **Auth**    **Roles**      **Description**

    **GET**          /api/v1/notifications           JWT       ROLE_ADMIN        List all
                                                                             notification logs
                                                                             with pagination.
                                                                                  Filter:
                                                                               ?eventType=,
                                                                                 ?status=,
                                                                               ?recipient=,
                                                                               ?from=, ?to=

    **GET**        /api/v1/notifications/{id}        JWT       ROLE_ADMIN     Get a specific
                                                                            notification record
                                                                            with full payload.

    **POST**    /api/v1/notifications/{id}/retry     JWT       ROLE_ADMIN    Manually retry a
                                                                            FAILED notification
                                                                                 delivery.

    **GET**       /api/v1/notifications/stats        JWT       ROLE_ADMIN    Get notification
                                                                            delivery statistics
                                                                               (success/fail
                                                                             counts per event
                                                                                  type).
  ------------ ---------------------------------- ---------- -------------- -------------------

**6.2 Kafka-Triggered Events (Not REST APIs)**

These are the Kafka events consumed by notification-service. Each event
triggers an email notification:

  -------------------- ---------------- ---------------------------------
    **Kafka Topic**      **Producer**          **Email Triggered**

     otp-generated       user-service     OTP verification email to the
                                               authenticating user

       stock-low        store-service     Low stock alert email to all
                                            ROLE_STORE_MANAGER users

        po-sent         store-service   Purchase order confirmation email
                                          to the supplier contact email

      po-received       store-service   GRN recorded email to ROLE_ADMIN
                                                 and originating
                                               ROLE_STORE_MANAGER

   challan-dispatched   store-service       Dispatch notification to
                                          destination location manager

    challan-received    store-service    Receipt confirmation to source
                                         location manager and ROLE_ADMIN
  -------------------- ---------------- ---------------------------------

**6.3 Audit-Service APIs --- /api/v1/audit**

The audit-service (port 8086) exposes read-only APIs to query the
immutable audit trail. Admin-only access.

  ------------ --------------------------------------------------- ---------- -------------- ---------------------
   **Method**                       **Path**                        **Auth**    **Roles**       **Description**

    **GET**                    /api/v1/audit/logs                     JWT       ROLE_ADMIN     Query audit log.
                                                                                               Filter: ?userId=,
                                                                                                   ?action=,
                                                                                                 ?entityType=,
                                                                                              ?entityId=, ?from=,
                                                                                               ?to=. Pagination
                                                                                                   required.

    **GET**                  /api/v1/audit/logs/{id}                  JWT       ROLE_ADMIN    Get a single audit
                                                                                             log record with full
                                                                                              oldValues/newValues
                                                                                                     diff.

    **GET**             /api/v1/audit/logs/user/{userId}              JWT       ROLE_ADMIN   All audit events by a
                                                                                                specific user.
                                                                                                  Paginated.

    **GET**     /api/v1/audit/logs/entity/{entityType}/{entityId}     JWT       ROLE_ADMIN      Complete audit
                                                                                                 history for a
                                                                                                specific entity
                                                                                               (e.g., a specific
                                                                                                PO). Paginated.

    **GET**                    /api/v1/audit/stats                    JWT       ROLE_ADMIN   Audit log statistics:
                                                                                              action counts, most
                                                                                             active users, events
                                                                                                   per day.
  ------------ --------------------------------------------------- ---------- -------------- ---------------------

**6.4 Audit Log Response Schema**

+-----------------------------------------------------------------+
| {                                                               |
|                                                                 |
| \"id\": \"ObjectId\...\",                                       |
|                                                                 |
| \"userId\": \"550e8400-\...\",                                  |
|                                                                 |
| \"userName\": \"Rajesh Kumar\",                                 |
|                                                                 |
| \"userRole\": \"ROLE_ADMIN\",                                   |
|                                                                 |
| \"action\": \"STATUS_CHANGE\",                                  |
|                                                                 |
| \"entityType\": \"PURCHASE_ORDER\",                             |
|                                                                 |
| \"entityId\": \"660e8400-\...\",                                |
|                                                                 |
| \"entityRef\": \"PO-2026-00042\",                               |
|                                                                 |
| \"description\": \"Purchase order status changed from DRAFT to  |
| SENT\",                                                         |
|                                                                 |
| \"oldValues\": { \"status\": \"DRAFT\" },                       |
|                                                                 |
| \"newValues\": { \"status\": \"SENT\" },                        |
|                                                                 |
| \"ipAddress\": \"192.168.1.100\",                               |
|                                                                 |
| \"correlationId\": \"770e8400-e29b-41d4-a716-446655440000\",    |
|                                                                 |
| \"service\": \"store-service\",                                 |
|                                                                 |
| \"createdAt\": \"2026-06-15T10:45:00Z\"                         |
|                                                                 |
| }                                                               |
+-----------------------------------------------------------------+

**7. GATEWAY CONFIGURATION & CROSS-CUTTING CONCERNS**

**7.1 Request Headers**

  ------------------ --------------- ------------------------------------
      **Header**      **Direction**            **Description**

    Authorization       Client →         Bearer \<JWT access token\>.
                         Gateway          Required for all protected
                                                  endpoints.

     Content-Type       Client →      application/json. Required for all
                         Gateway      POST/PUT/PATCH requests with body.

   X-Correlation-ID     Gateway →          Generated by gateway\'s
                        Services         CorrelationIdFilter (UUID).
                                         Propagated to all downstream
                                       services and included in all log
                                          entries. Returned in error
                                                  responses.

      X-User-Id         Gateway →       User UUID extracted from JWT.
                        Services          Injected by gateway after
                                     authentication. Services trust this
                                     header (they are inside the internal
                                                  network).

     X-User-Role        Gateway →       User role extracted from JWT.
                        Services             Injected by gateway.

     X-User-Email       Gateway →       User email extracted from JWT.
                        Services             Injected by gateway.

     Retry-After        Gateway →       Seconds to wait before retry.
                         Client      Returned with 429 Too Many Requests
                                                  responses.
  ------------------ --------------- ------------------------------------

**7.2 Gateway Filters**

  ----------------------------- ----------------------------------------------
           **Filter**                            **Behavior**

   **JwtAuthenticationFilter**   Validates JWT signature and expiry on every
                                request (except auth whitelist). Checks Redis
                                 blacklist for jti. Extracts claims and adds
                                              X-User-\* headers.

     **CorrelationIdFilter**    Reads X-Correlation-ID from incoming request;
                                if absent, generates a new UUID. Propagates to
                                           all downstream requests.

      **RateLimiterFilter**     Enforces per-IP and per-user rate limits using
                                     Redis Lua scripts. Returns 429 with
                                          Retry-After on violation.

   **GlobalExceptionHandler**      Catches all unhandled exceptions in the
                                  gateway layer. Returns standardized error
                                                    JSON.

    **RequestLoggingFilter**     Logs method, path, correlation ID, user ID,
                                 and response status for every request. Does
                                     NOT log request/response bodies (PII
                                                 protection).
  ----------------------------- ----------------------------------------------

**7.3 Public Endpoints (No Auth Required)**

+-----------------------------------------------------------------+
| \# Whitelist in JwtAuthenticationFilter:                        |
|                                                                 |
| POST /api/v1/auth/login                                         |
|                                                                 |
| POST /api/v1/auth/request-otp                                   |
|                                                                 |
| POST /api/v1/auth/verify-otp                                    |
|                                                                 |
| POST /api/v1/auth/refresh                                       |
|                                                                 |
| \# Actuator health (not exposed publicly in production ---      |
| internal only):                                                 |
|                                                                 |
| GET /actuator/health                                            |
|                                                                 |
| GET /actuator/info                                              |
+-----------------------------------------------------------------+

**7.4 Circuit Breaker Configuration**

  -------------------- ----------------------------------------------
     **Parameter**                       **Value**

   **Implementation**   Resilience4j CircuitBreaker via Spring Cloud
                                          Gateway

     **Failure Rate    50% --- circuit opens if 50% of last 10 calls
      Threshold**                           fail

    **Slow Call Rate     80% --- slow calls count as near-failures
      Threshold**      

  **Slow Call Duration                   3 seconds
      Threshold**      

   **Wait Duration in   30 seconds before transitioning to HALF_OPEN
      Open State**     

  **Permitted Calls in         5 test calls to probe recovery
      Half-Open**      

       **Fallback        HTTP 503 Service Unavailable with message:
       Response**      \'Service temporarily unavailable. Please try
                                          again.\'
  -------------------- ----------------------------------------------

**7.5 API Endpoint Summary Count**

  ---------------------- --------- ---------- --------- ----------- ------------ ----------- ---
       **Service**        **GET**   **POST**   **PUT**   **PATCH**   **DELETE**   **Total**  

   user-service (auth +      2         4          1          1           1          **9**    
          users)                                                                             

      store-service         14         8          5          9           1         **37**    

     kitchen-service        14         6          3          5           0         **28**    

     canteen-service        14         7          2          6           0         **29**    

   notification-service      3         1          0          0           0          **4**    

      audit-service          5         0          0          0           0          **5**    

        **TOTAL**           52         26        11         21           2         **112**   
  ---------------------- --------- ---------- --------- ----------- ------------ ----------- ---

  ---------------- ---------------- ---------------- ----------------
  **Prepared By**  **Reviewed By**  **Approved By**      **Date**

    CMS API Team       Solution     Project Sponsor     June 2026
                      Architect                      
  ---------------- ---------------- ---------------- ----------------
