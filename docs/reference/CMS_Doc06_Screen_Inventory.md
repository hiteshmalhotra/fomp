**CANTEEN MANAGEMENT SYSTEM (CMS)**

**SCREEN INVENTORY DOCUMENT**

Document No: CMS-SID-006

Version: 1.0 \| Status: Draft \| Date: June 2026

  ---------------- ---------------- ---------------- -----------------
    **Version**        **Date**        **Author**     **Description**

        1.0           June 2026     CMS Project Team   Initial Draft
  ---------------- ---------------- ---------------- -----------------

**1. INTRODUCTION**

**1.1 Purpose**

This Screen Inventory Document (SID) provides a comprehensive catalogue
of every screen in the Canteen Management System (CMS). For each screen
it records the screen ID, name, purpose, owning user role, entry point,
exit points, key UI components, API dependencies, and applicable
business rules. This document is the primary reference for UI/UX
designers creating wireframes, frontend developers building React
components, and QA engineers writing test plans.

**1.2 Screen Naming Convention**

Screen IDs follow the pattern: \[MODULE\]-\[NUMBER\]. Modules are: AUTH
(Authentication), ADMIN (Administration), STORE (Store Management),
KTCHN (Kitchen Management), CNTN (Canteen Management), ACCT (Accounts
--- planned).

**1.3 Screen Hierarchy Overview**

  ------------ ---------------- --------------------------------------
   **Module**  **Screen Count**          **Primary Screens**

    **AUTH**      5 screens       Login, Register, Forgot Password,
                                       Reset Password, Profile

   **ADMIN**      6 screens        Admin Dashboard, User List, User
                                 Detail, Create User, Service Health,
                                              Audit Log

   **STORE**      18 screens    Store Dashboard, Item Categories, Item
                                Master, Suppliers, Supplier Items, PO
                                  List, PO Create, PO Detail (GRN),
                                Challan List, Challan Create, Challan
                                Detail, Stock View, Ledger, Day Book,
                                  BOM Master, BOM Detail, Production
                                 Order List, Create Production Order

   **KTCHN**      10 screens       Kitchen Dashboard, Recipe Items,
                                  Recipes, Recipe Detail, Production
                                Orders, Production Create, Production
                                  Detail, Kitchen Transfers, Kitchen
                                      Ledger, Raw Material Stock

    **CNTN**      12 screens        Canteen Dashboard, Menu Items,
                                   Preparation Orders, Preparation
                                 Create, Preparation Detail, Finished
                                  Goods Stock, Consumption Records,
                                 Wastage Records, Canteen Transfers,
                                 Canteen Ledger, Daily Report, Daily
                                            Report Detail

    **ACCT**      5 screens       Accounts Dashboard, Pending Bills,
                  (planned)     Bill Detail, Payment Approval, Vendor
                                                Ledger
  ------------ ---------------- --------------------------------------

Total screens in scope: 52 screens (47 built + 5 planned for Accounts
module).

**2. AUTHENTICATION MODULE SCREENS**

**Screen AUTH-001 --- Login Page**

  ---------------- --------------------------------------------------
  **Screen ID**    AUTH-001

  **Screen Name**  Login Page

  **Purpose**      Allows registered users to authenticate into the
                   CMS system using their email and password. Serves
                   as the application entry point for all user roles.

  **User Role(s)** All roles (unauthenticated users)

  **Entry Point**  Application root URL (/login). Redirected here
                   from any protected route when no valid JWT is
                   found in Zustand store.

  **Exit Points**  Successful login → role-specific dashboard (Admin
                   → /dashboard/admin, Store Mgr → /dashboard/store,
                   etc.) \| Forgot Password link → AUTH-002

  **Key            Email input field (validated format), Password
  Components**     input field (masked), Login button (primary),
                   Forgot Password link, Application logo/branding
                   header, Error toast for invalid credentials

  **API            POST /api/auth/login
  Dependencies**   

  **Business       BR-001: Max 5 login attempts per IP per 15 minutes
  Rules**          (rate limiter). BR-002: Inactive accounts return
                   401. BR-003: JWT decoded client-side to extract
                   role for redirect. BR-004: No auto-remember (token
                   is in-memory only).

  **Validation**   Email: required, valid email format. Password:
                   required, min 1 character (server validates
                   further). Form submission disabled while API call
                   is in-flight.

  **Error States** Invalid credentials → toast \'Invalid email or
                   password\'. Rate limit exceeded → toast with
                   retry-after countdown. Server error → toast
                   \'Service temporarily unavailable\'.
  ---------------- --------------------------------------------------

**Screen AUTH-002 --- Forgot Password Page**

  ---------------- --------------------------------------------------
  **Screen ID**    AUTH-002

  **Screen Name**  Forgot Password Page

  **Purpose**      Allows users to initiate a password reset by
                   submitting their registered email address. An OTP
                   is sent to the email.

  **User Role(s)** All roles (unauthenticated)

  **Entry Point**  AUTH-001 (Forgot Password link)

  **Exit Points**  On submit success → AUTH-003 (Reset Password).
                   Back link → AUTH-001.

  **Key            Email input field, Submit button, Back to Login
  Components**     link, Success message after submission

  **API            POST /api/auth/forgot-password
  Dependencies**   

  **Business       BR-001: Maximum 3 OTP requests per email per 60
  Rules**          minutes. BR-002: System does not reveal whether
                   email exists (always returns success to prevent
                   enumeration). BR-003: OTP expires in 5 minutes.

  **Validation**   Email: required, valid email format. Submit
                   disabled during API call.

  **Error States** Rate limit exceeded → \'Too many requests. Please
                   wait X minutes before trying again.\' Server error
                   → generic error toast.
  ---------------- --------------------------------------------------

**Screen AUTH-003 --- Reset Password Page**

  ---------------- --------------------------------------------------
  **Screen ID**    AUTH-003

  **Screen Name**  Reset Password Page

  **Purpose**      Allows users to enter the OTP received via email
                   and set a new password.

  **User Role(s)** All roles (unauthenticated)

  **Entry Point**  AUTH-002 (after OTP email sent). May also be
                   accessed via direct link in OTP email.

  **Exit Points**  Successful reset → AUTH-001 (Login page). Back
                   link → AUTH-002.

  **Key            Email field (pre-filled if coming from AUTH-002),
  Components**     OTP input (6 digits), New Password input (masked),
                   Confirm Password input (masked), Submit button,
                   Timer showing OTP expiry countdown

  **API            POST /api/auth/reset-password
  Dependencies**   

  **Business       BR-001: OTP valid for 5 minutes. BR-002: New
  Rules**          password must be minimum 8 characters. BR-003: On
                   success, all existing tokens for the user are
                   invalidated. BR-004: OTP is single-use.

  **Validation**   Email: required. OTP: required, exactly 6 numeric
                   digits. New Password: required, min 8 chars.
                   Confirm Password: must match New Password.

  **Error States** Invalid/expired OTP → \'OTP is invalid or has
                   expired. Please request a new one.\' Password
                   mismatch → inline error under Confirm Password
                   field.
  ---------------- --------------------------------------------------

**Screen AUTH-004 --- Register Page**

  ---------------- --------------------------------------------------
  **Screen ID**    AUTH-004

  **Screen Name**  User Registration Page

  **Purpose**      Allows new users to self-register into the CMS.
                   Self-registered users receive ROLE_USER by
                   default.

  **User Role(s)** Unauthenticated (public)

  **Entry Point**  Direct URL (/register). Link from AUTH-001 if
                   exposed.

  **Exit Points**  Successful registration → AUTH-001 (with success
                   message) or auto-login to /dashboard/user.

  **Key            First Name input, Last Name input, Email input,
  Components**     Password input, Confirm Password input, Register
                   button, Login link

  **API            POST /api/auth/register
  Dependencies**   

  **Business       BR-001: Email must be unique. BR-002: Password
  Rules**          stored as BCrypt hash. BR-003: Registered role is
                   ROLE_USER; Admin must manually elevate. BR-004:
                   Registration is public (no invite required).

  **Validation**   All fields required. Email: valid format.
                   Password: min 8 chars. Confirm Password: must
                   match.

  **Error States** Duplicate email → \'409: Email already
                   registered\'. Validation errors → field-level
                   inline messages.
  ---------------- --------------------------------------------------

**Screen AUTH-005 --- My Profile Page**

  ---------------- --------------------------------------------------
  **Screen ID**    AUTH-005

  **Screen Name**  My Profile Page

  **Purpose**      Allows authenticated users of any role to view and
                   update their own profile (name only). Email and
                   role are read-only.

  **User Role(s)** All authenticated roles

  **Entry Point**  Navigation menu → Profile \| User avatar/name
                   dropdown in header

  **Exit Points**  Save → stays on profile with success toast. Cancel
                   → reverts changes. Logout → AUTH-001.

  **Key            Profile card: avatar placeholder, first name, last
  Components**     name (editable), email (read-only), role badge
                   (read-only), last login timestamp, Save button,
                   Change Password link (→ AUTH-002)

  **API            GET /api/user/profile \| PATCH /api/user/profile
  Dependencies**   

  **Business       BR-001: Users can only view/edit their own
  Rules**          profile. BR-002: Email and role cannot be changed
                   by the user. BR-003: lastLoginAt is displayed but
                   not editable.

  **Validation**   First Name: required, max 50 chars. Last Name:
                   required, max 50 chars.

  **Error States** Server error → toast error. Unauthorized →
                   redirect to AUTH-001.
  ---------------- --------------------------------------------------

**3. ADMIN MODULE SCREENS**

**Screen ADMIN-001 --- Admin Dashboard**

  ---------------- --------------------------------------------------
  **Screen ID**    ADMIN-001

  **Screen Name**  Admin Dashboard

  **Purpose**      Provides the system administrator with a real-time
                   operational overview: user counts, service health,
                   and pending approvals.

  **User Role(s)** ROLE_ADMIN

  **Entry Point**  Post-login redirect for ROLE_ADMIN \| Navigation
                   menu → Dashboard

  **Exit Points**  Click any KPI card → detail screen \| User
                   Management card → ADMIN-002 \| Service Health →
                   ADMIN-005

  **Key            KPI Card: Total Users (count with active/inactive
  Components**     breakdown), KPI Card: Services Health (UP/DOWN
                   summary), KPI Card: Pending POs (from
                   store-service), System Health widget (per-service
                   status table), User Management quick-access table
                   (last 5 new users), Recent Audit Activities feed

  **API            GET /api/admin/users/count \| GET
  Dependencies**   /api/admin/services/health \| GET
                   /api/store/purchase-orders?status=DRAFT (for
                   pending PO count)

  **Business       BR-001: Dashboard data refreshes every 60 seconds
  Rules**          automatically. BR-002: Service health shows UP
                   (green) / DOWN (red) / UNKNOWN (gray). BR-003:
                   Pending Approvals count includes DRAFT POs and
                   SUBMITTED challans.

  **Validation**   N/A (read-only dashboard)

  **Error States** Service health API failure → show UNKNOWN for all
                   services with retry button. Individual KPI API
                   failure → show \'\--\' with error indicator.
  ---------------- --------------------------------------------------

**Screen ADMIN-002 --- User Management List**

  ---------------- ----------------------------------------------------
  **Screen ID**    ADMIN-002

  **Screen Name**  User Management List

  **Purpose**      Displays a paginated, searchable, and filterable
                   list of all system users. Allows Admin to manage
                   user accounts.

  **User Role(s)** ROLE_ADMIN

  **Entry Point**  ADMIN-001 (User Management card) \| Navigation menu
                   → Admin → Users

  **Exit Points**  Click user row → ADMIN-003 \| Create User button →
                   ADMIN-004 \| Back → ADMIN-001

  **Key            Search bar (name/email), Role filter dropdown
  Components**     (All/Admin/Store Mgr/Kitchen Mgr/Canteen Mgr/Account
                   Mgr/User), Status filter (All/Active/Inactive),
                   Paginated data table (columns: Name, Email, Role
                   badge, Status badge, Last Login, Created At,
                   Actions), Create User button, Export button

  **API            GET
  Dependencies**   /api/admin/users?search=&role=&status=&page=&size=

  **Business       BR-001: Default sort by createdAt DESC. BR-002: Page
  Rules**          size = 20 by default, configurable. BR-003: Inline
                   actions: Change Role, Toggle Status, Delete (soft).
                   BR-004: Delete shows confirmation dialog. BR-005:
                   Role change shows impact warning (\'This will
                   invalidate existing sessions\').

  **Validation**   Search: min 2 characters before triggering API call
                   (debounced 300ms).

  **Error States** No results → empty state with illustration. API
                   error → error banner with retry.
  ---------------- ----------------------------------------------------

**Screen ADMIN-003 --- User Detail / Edit**

  ---------------- --------------------------------------------------
  **Screen ID**    ADMIN-003

  **Screen Name**  User Detail & Edit Page

  **Purpose**      Displays full details of a single user and allows
                   Admin to change role, toggle status, or
                   soft-delete.

  **User Role(s)** ROLE_ADMIN

  **Entry Point**  ADMIN-002 (row click or View icon)

  **Exit Points**  Save Role → back to ADMIN-003 (refreshed) \| Back
                   → ADMIN-002 \| Delete → confirmation → ADMIN-002

  **Key            User info card (name, email, role, status, last
  Components**     login, created at, updated at), Change Role
                   dropdown + Save button, Activate/Deactivate
                   toggle, Delete User button (with confirmation
                   modal), Audit activity section (recent actions by
                   this user)

  **API            GET /api/admin/users/{id} \| PATCH
  Dependencies**   /api/admin/users/{id}/role \| PATCH
                   /api/admin/users/{id}/status \| DELETE
                   /api/admin/users/{id}

  **Business       BR-001: Role change triggers Redis token
  Rules**          invalidation for the user. BR-002: Soft delete
                   sets is_enabled=false; data retained. BR-003:
                   Admin cannot delete themselves.

  **Validation**   Role change: new role must differ from current
                   role.

  **Error States** User not found → 404 page. Attempting to delete
                   self → error toast \'Cannot delete your own
                   account\'.
  ---------------- --------------------------------------------------

**Screen ADMIN-004 --- Create User**

  ---------------- --------------------------------------------------
  **Screen ID**    ADMIN-004

  **Screen Name**  Create User Form

  **Purpose**      Allows Admin to create a new user with a specific
                   role (e.g., directly create a Store Manager).

  **User Role(s)** ROLE_ADMIN

  **Entry Point**  ADMIN-002 (Create User button)

  **Exit Points**  Success → ADMIN-002 with success toast \| Cancel →
                   ADMIN-002

  **Key            First Name, Last Name, Email, Role dropdown (all
  Components**     roles except ROLE_USER), Temporary Password field,
                   Confirm Password, Create button, Cancel button

  **API            POST /api/admin/users/create
  Dependencies**   

  **Business       BR-001: Admin-created users do not need to
  Rules**          self-register. BR-002: Admin assigns role at
                   creation. BR-003: User must change password on
                   first login (future enhancement --- not yet
                   implemented). BR-004: Duplicate email returns 409.

  **Validation**   All fields required. Email: valid format.
                   Password: min 8 chars. Confirm Password: must
                   match.

  **Error States** Duplicate email → \'409: Email already in use\'.
                   Validation errors → inline field messages.
  ---------------- --------------------------------------------------

**Screen ADMIN-005 --- Service Health Monitor**

  ---------------- --------------------------------------------------
  **Screen ID**    ADMIN-005

  **Screen Name**  Service Health Monitor

  **Purpose**      Provides Admin with a detailed real-time view of
                   the health status of all CMS microservices.

  **User Role(s)** ROLE_ADMIN

  **Entry Point**  ADMIN-001 (Service Health widget click) \|
                   Navigation menu → Admin → System Health

  **Exit Points**  Back → ADMIN-001

  **Key            Table of all services: Name, Port, Status
  Components**     (UP/DOWN/UNKNOWN), Response Time (ms), Last
                   Checked timestamp. Refresh button. Status legend.
                   Summary counts (X of Y services UP).

  **API            GET /api/admin/services/health
  Dependencies**   

  **Business       BR-001: Health is polled via user-service
  Rules**          aggregating /actuator/health from each service.
                   BR-002: Auto-refresh every 30 seconds. BR-003:
                   DOWN services shown in red with alert icon.

  **Validation**   N/A

  **Error States** If aggregated health endpoint itself fails →
                   \'Health monitoring unavailable\' with timestamp
                   of last known state.
  ---------------- --------------------------------------------------

**Screen ADMIN-006 --- Audit Log**

  ---------------- --------------------------------------------------
  **Screen ID**    ADMIN-006

  **Screen Name**  Audit Log Viewer

  **Purpose**      Allows Admin to view the complete immutable audit
                   trail of all system actions for compliance and
                   investigation.

  **User Role(s)** ROLE_ADMIN

  **Entry Point**  Navigation menu → Admin → Audit Log

  **Exit Points**  Back → ADMIN-001

  **Key            Date range filter, User filter (dropdown), Action
  Components**     type filter, Entity type filter, Paginated audit
                   log table (columns: Timestamp, User, Action,
                   Entity Type, Entity ID, Details, Correlation ID),
                   Export CSV button

  **API            GET /api/audit/logs (from audit-service via
  Dependencies**   gateway)

  **Business       BR-001: Audit records are immutable --- no edit or
  Rules**          delete actions available. BR-002: Records older
                   than 90 days are auto-purged (TTL). BR-003:
                   Correlation ID links all service calls in a single
                   request chain.

  **Validation**   Date range: end date must be after start date. Max
                   date range: 90 days.

  **Error States** No results for filter → empty state. Export
                   failure → error toast.
  ---------------- --------------------------------------------------

**4. STORE MANAGEMENT MODULE SCREENS**

**Screen STORE-001 --- Store Dashboard**

  ---------------- --------------------------------------------------
  **Screen ID**    STORE-001

  **Screen Name**  Store Dashboard

  **Purpose**      Provides Store Manager with a real-time
                   operational overview of stock, PO status, challan
                   pipeline, and low-stock alerts.

  **User Role(s)** ROLE_ADMIN, ROLE_STORE_MANAGER

  **Entry Point**  Post-login redirect for ROLE_STORE_MANAGER \|
                   Navigation → Store → Store Dashboard

  **Exit Points**  Low Stock widget → STORE-008 \| Pending POs →
                   STORE-006 \| Pending Challans → STORE-009

  **Key            KPI Cards: Total Stock Items, Low Stock Items
  Components**     Count, Pending POs, Pending Challans. Low Stock
                   Alert list (item, location, current qty, reorder
                   level). Recent PO activity feed. Pending Challan
                   status pipeline.

  **API            GET /api/store/stock/summary \| GET
  Dependencies**   /api/store/purchase-orders?status=SENT \| GET
                   /api/store/transfer-challans?status=APPROVED

  **Business       BR-001: Low stock items = items where current
  Rules**          stock \< reorder_level. BR-002: Dashboard
                   refreshes on page load; manual refresh button
                   available. BR-003: Only locations accessible to
                   the logged-in manager are shown.

  **Validation**   N/A

  **Error States** API failure per widget → widget shows error state
                   independently, others load normally.
  ---------------- --------------------------------------------------

**Screen STORE-002 --- Item Categories**

  ---------------- --------------------------------------------------
  **Screen ID**    STORE-002

  **Screen Name**  Item Categories Management

  **Purpose**      Allows management of item category master data
                   (e.g., Vegetables, Grains, Dairy, Cleaning
                   Supplies).

  **User Role(s)** ROLE_ADMIN, ROLE_STORE_MANAGER

  **Entry Point**  Navigation → Store → Item Master → Categories

  **Exit Points**  Back → STORE-001

  **Key            Category list table (Name, Code, Description,
  Components**     Status, Actions), Add Category button, Inline edit
                   (name, description), Activate/Deactivate toggle,
                   Search bar

  **API            GET /api/store/item-categories \| POST
  Dependencies**   /api/store/item-categories \| PUT
                   /api/store/item-categories/{id} \| PATCH
                   /api/store/item-categories/{id}/status

  **Business       BR-001: Category code is unique. BR-002:
  Rules**          Categories with associated items cannot be
                   deleted, only deactivated. BR-003: Deactivated
                   categories are greyed out in item creation forms.

  **Validation**   Category Name: required, max 100 chars. Category
                   Code: required, uppercase alphanumeric, max 20
                   chars.

  **Error States** Duplicate code → \'409: Category code already
                   exists\'.
  ---------------- --------------------------------------------------

**Screen STORE-003 --- Item Master**

  ---------------- --------------------------------------------------
  **Screen ID**    STORE-003

  **Screen Name**  Item Master List

  **Purpose**      Manages the central item master --- all raw
                   materials, consumables, and other store items.

  **User Role(s)** ROLE_ADMIN, ROLE_STORE_MANAGER

  **Entry Point**  Navigation → Store → Item Master

  **Exit Points**  Add Item → STORE-003-Create \| View Item →
                   STORE-003-Detail \| Back → STORE-001

  **Key            Searchable/filterable item table (Item Code, Name,
  Components**     Category, Unit, Reorder Level, Max Stock Level,
                   Status), Add Item button, Export button, Category
                   filter dropdown, Status filter

  **API            GET /api/store/items?category=&status=&search= \|
  Dependencies**   POST /api/store/items \| PUT /api/store/items/{id}
                   \| PATCH /api/store/items/{id}/status

  **Business       BR-001: Item code is unique system-wide. BR-002:
  Rules**          Unit of measure is fixed at creation (kg, litre,
                   piece, packet, box). BR-003: Reorder level and max
                   stock level are required for stock threshold
                   alerts. BR-004: Items with stock cannot be
                   deleted.

  **Validation**   Item Name: required, max 200 chars. Item Code:
                   unique, alphanumeric. Reorder Level: positive
                   number. Max Stock Level \> Reorder Level.

  **Error States** Duplicate item code → \'409: Item code already in
                   use\'. Deletion attempt with stock → \'400: Cannot
                   delete item with existing stock\'.
  ---------------- --------------------------------------------------

**Screen STORE-004 --- Supplier Management**

  ---------------- --------------------------------------------------
  **Screen ID**    STORE-004

  **Screen Name**  Supplier List & Management

  **Purpose**      Manages supplier master data including contact
                   information and associated item-price mappings.

  **User Role(s)** ROLE_ADMIN, ROLE_STORE_MANAGER

  **Entry Point**  Navigation → Store → Suppliers

  **Exit Points**  Supplier row click → STORE-004-Detail \| Add
                   Supplier → STORE-004-Create

  **Key            Supplier table (Name, Contact Person, Phone,
  Components**     Email, GST No., Status, Actions), Add Supplier
                   button, Search bar, View Associated Items link per
                   row

  **API            GET /api/store/suppliers \| POST
  Dependencies**   /api/store/suppliers \| PUT
                   /api/store/suppliers/{id} \| PATCH
                   /api/store/suppliers/{id}/status \| GET
                   /api/store/suppliers/{id}/items

  **Business       BR-001: Supplier can supply multiple items at
  Rules**          negotiated prices. BR-002: Last purchase price
                   from this supplier shown as reference in PO
                   creation. BR-003: Deactivated suppliers cannot be
                   selected in new POs.

  **Validation**   Supplier Name: required. Email: valid format if
                   provided. GST No.: format validation (15-char
                   alphanumeric) if provided.

  **Error States** Duplicate GST number → \'409: GST number already
                   registered\'.
  ---------------- --------------------------------------------------

**Screen STORE-005 --- Supplier Items (Pricing)**

  ---------------- --------------------------------------------------
  **Screen ID**    STORE-005

  **Screen Name**  Supplier Item Pricing

  **Purpose**      Manages the association between a supplier and the
                   items they supply, including negotiated unit
                   prices.

  **User Role(s)** ROLE_ADMIN, ROLE_STORE_MANAGER

  **Entry Point**  STORE-004 → View Associated Items link

  **Exit Points**  Back → STORE-004

  **Key            Supplier info card, Item-price table (Item Name,
  Components**     Unit, Negotiated Unit Price, Effective Date,
                   Actions), Add Item-Price button, Edit inline
                   price, Remove association button

  **API            GET /api/store/supplier-items?supplierId= \| POST
  Dependencies**   /api/store/supplier-items \| PUT
                   /api/store/supplier-items/{id} \| DELETE
                   /api/store/supplier-items/{id}

  **Business       BR-001: Same item can have different prices from
  Rules**          different suppliers. BR-002: Price is used as
                   default in PO creation for that supplier-item
                   combination. BR-003: Price history is preserved in
                   item_price_history on update.

  **Validation**   Unit Price: required, positive decimal, max 2
                   decimal places.

  **Error States** Duplicate item-supplier mapping → \'409: Item
                   already associated with this supplier\'.
  ---------------- --------------------------------------------------

**Screen STORE-006 --- Purchase Order List**

  ---------------- ------------------------------------------------------------------------------
  **Screen ID**    STORE-006

  **Screen Name**  Purchase Order List

  **Purpose**      Lists all purchase orders with filtering by status, supplier, and date range.

  **User Role(s)** ROLE_ADMIN, ROLE_STORE_MANAGER, ROLE_ACCOUNT_MANAGER (read-only)

  **Entry Point**  Navigation → Store → PO Creation \| STORE-001 Dashboard (Pending POs widget)

  **Exit Points**  Create PO → STORE-007 \| Row click → STORE-008 \| Back → STORE-001

  **Key            Filter bar (Status:
  Components**     All/DRAFT/SENT/PARTIALLY_RECEIVED/FULLY_RECEIVED/CANCELLED, Supplier dropdown,
                   Date range), PO table (PO Number, Supplier, Created Date, Expected Delivery,
                   Total Amount, Status badge, Actions), Create PO button, Export button

  **API            GET
  Dependencies**   /api/store/purchase-orders?status=&supplierId=&fromDate=&toDate=&page=&size=

  **Business       BR-001: DRAFT POs can be edited. SENT and beyond are read-only. BR-002: Status
  Rules**          badges are color-coded: DRAFT (gray), SENT (blue), PARTIALLY_RECEIVED (amber),
                   FULLY_RECEIVED (green), CANCELLED (red). BR-003: Default sort: createdAt DESC.

  **Validation**   Date range filter: end date \>= start date.

  **Error States** Empty state for active filters → \'No purchase orders match your filters.\'
  ---------------- ------------------------------------------------------------------------------

**Screen STORE-007 --- Create Purchase Order**

  ---------------- --------------------------------------------------
  **Screen ID**    STORE-007

  **Screen Name**  Create Purchase Order Form

  **Purpose**      Allows Store Manager to create a new Purchase
                   Order with one or more line items.

  **User Role(s)** ROLE_ADMIN, ROLE_STORE_MANAGER

  **Entry Point**  STORE-006 (Create PO button)

  **Exit Points**  Save as Draft → STORE-008 (PO Detail) \| Cancel →
                   STORE-006

  **Key            Supplier dropdown (active only), Expected Delivery
  Components**     Date picker, Store Location dropdown,
                   Notes/Remarks field, Line Items section: Add Item
                   row (Item dropdown, Quantity, Unit, Unit Price
                   auto-filled from supplier-items, Line Total),
                   Remove line item button, Order Total summary, Save
                   as Draft button, Send PO button

  **API            GET /api/store/suppliers (for dropdown) \| GET
  Dependencies**   /api/store/items (for item dropdown) \| GET
                   /api/store/supplier-items?supplierId= (for price
                   lookup) \| POST /api/store/purchase-orders

  **Business       BR-001: Minimum 1 line item required. BR-002: Unit
  Rules**          price pre-filled from supplier-items; editable.
                   BR-003: Save as Draft saves without sending. Send
                   PO saves and transitions to SENT, triggering Kafka
                   event. BR-004: Items are filtered to active items
                   only.

  **Validation**   Supplier: required. Expected Delivery Date:
                   required, future date. At least 1 line item.
                   Quantity: positive integer. Unit Price: positive
                   decimal.

  **Error States** Supplier with no associated items → warning \'No
                   items found for this supplier. Add items in
                   Supplier Items screen.\' Insufficient data →
                   inline field validation.
  ---------------- --------------------------------------------------

**Screen STORE-008 --- PO Detail & Goods Receipt (GRN)**

  ---------------- --------------------------------------------------
  **Screen ID**    STORE-008

  **Screen Name**  Purchase Order Detail & GRN

  **Purpose**      Shows full PO details and allows recording of
                   goods receipt (GRN) against a SENT or
                   PARTIALLY_RECEIVED PO.

  **User Role(s)** ROLE_ADMIN, ROLE_STORE_MANAGER

  **Entry Point**  STORE-006 (row click)

  **Exit Points**  GRN saved → refreshes same page with updated
                   status \| Back → STORE-006 \| Export PDF →
                   download

  **Key            PO header (PO#, Supplier, Date, Expected Delivery,
  Components**     Status badge, Total), Line items table (Item,
                   Ordered Qty, Previously Received Qty, Received
                   This GRN input, Unit Price, Line Total), Record
                   Receipt button, Cancel PO button (DRAFT/SENT
                   only), Export PDF button, GRN history section
                   (previous receipts)

  **API            GET /api/store/purchase-orders/{id} \| POST
  Dependencies**   /api/store/purchase-orders/{id}/receive \| DELETE
                   /api/store/purchase-orders/{id} (cancel)

  **Business       BR-001: GRN can be recorded multiple times until
  Rules**          FULLY_RECEIVED. BR-002: Total received qty for any
                   line item cannot exceed ordered qty. BR-003: On
                   GRN: stock updated, weighted avg price
                   recalculated, ledger entry created, po-received
                   Kafka event published. BR-004: FULLY_RECEIVED POs
                   are read-only.

  **Validation**   Received quantity: non-negative integer, cannot
                   exceed (ordered - already received).

  **Error States** Over-receive attempt → \'400: Received quantity
                   exceeds ordered quantity for item X\'.
  ---------------- --------------------------------------------------

**Screen STORE-009 --- Transfer Challan List**

  ---------------- --------------------------------------------------------------------
  **Screen ID**    STORE-009

  **Screen Name**  Transfer Challan List

  **Purpose**      Lists all transfer challans with filtering by status
                   (received/packed pipeline) and date.

  **User Role(s)** ROLE_ADMIN, ROLE_STORE_MANAGER

  **Entry Point**  Navigation → Store → Challan \| STORE-001 Dashboard

  **Exit Points**  Create Challan → STORE-010 \| Row click → STORE-011 \| Packed
                   sub-tab (PACKING/DISPATCHED/IN_TRANSIT) \| Unpacked sub-tab
                   (DRAFT/SUBMITTED/APPROVED)

  **Key            Two tabs: \'Outgoing Challans\' and \'Incoming Challans\'. Status
  Components**     filter, Date range filter. Table: Challan#, Source, Destination,
                   Created Date, Status badge, Total Items, Actions. Create Challan
                   button.

  **API            GET
  Dependencies**   /api/store/transfer-challans?status=&fromDate=&toDate=&page=&size=

  **Business       BR-001: Outgoing = challans where source is a store location managed
  Rules**          by this manager. BR-002: Incoming = challans where destination is
                   managed by this manager. BR-003: Status color coding:
                   DRAFT/SUBMITTED/APPROVED (yellow pipeline),
                   PACKING/DISPATCHED/IN_TRANSIT (blue pipeline), RECEIVED/VERIFIED
                   (green).

  **Validation**   N/A

  **Error States** Empty state per tab/filter.
  ---------------- --------------------------------------------------------------------

**Screen STORE-010 --- Create Transfer Challan**

  ---------------- --------------------------------------------------
  **Screen ID**    STORE-010

  **Screen Name**  Create Transfer Challan Form

  **Purpose**      Allows Store Manager to create a transfer challan
                   for inter-location stock movement.

  **User Role(s)** ROLE_ADMIN, ROLE_STORE_MANAGER

  **Entry Point**  STORE-009 (Create Challan button)

  **Exit Points**  Save → STORE-011 (Challan Detail) \| Cancel →
                   STORE-009

  **Key            Source Location dropdown (store locations),
  Components**     Destination Location dropdown (all locations:
                   store/kitchen/canteen), Transfer Date picker,
                   Notes field, Line Items: Item dropdown, Available
                   Qty (read-only, shows current stock), Transfer Qty
                   input, Add/Remove line item controls, Submit
                   button, Save Draft button

  **API            GET /api/store/store-locations \| GET
  Dependencies**   /api/store/stock?locationId= \| POST
                   /api/store/transfer-challans

  **Business       BR-001: Source and destination cannot be the same
  Rules**          location. BR-002: Transfer quantity cannot exceed
                   available stock at source (validated server-side
                   on submit). BR-003: Stock is not deducted until
                   DISPATCHED status. BR-004: Minimum 1 line item.

  **Validation**   Source ≠ Destination. Transfer Qty: positive
                   integer ≤ available stock. At least 1 line item.

  **Error States** Insufficient stock → \'400: Transfer quantity
                   exceeds available stock for item X (available:
                   Y)\'.
  ---------------- --------------------------------------------------

**Screen STORE-011 --- Transfer Challan Detail**

  ---------------- --------------------------------------------------
  **Screen ID**    STORE-011

  **Screen Name**  Transfer Challan Detail & Workflow

  **Purpose**      Shows challan details and provides action buttons
                   to advance the challan through its lifecycle.

  **User Role(s)** ROLE_ADMIN, ROLE_STORE_MANAGER

  **Entry Point**  STORE-009 (row click)

  **Exit Points**  Back → STORE-009

  **Key            Challan header (CH#, Source, Destination, Date,
  Components**     Status badge), Line items table (Item, Requested
                   Qty, Actual Dispatched Qty, Received Qty), Status
                   action buttons (Submit, Approve, Pack, Dispatch,
                   Mark In Transit, Receive, Verify) --- shown based
                   on current status, Timeline/history panel showing
                   status change log with timestamps and user

  **API            GET /api/store/transfer-challans/{id} \| PATCH
  Dependencies**   /api/store/transfer-challans/{id}/status

  **Business       BR-001: Only the valid next status action button
  Rules**          is shown; invalid transitions are not displayed.
                   BR-002: Dispatching deducts stock from source.
                   BR-003: Receiving credits stock to destination.
                   BR-004: Shortage detected on receive = actual qty
                   \< dispatched qty → triggers Kafka event.

  **Validation**   Receive quantities: positive, cannot exceed
                   dispatched qty.

  **Error States** Invalid status transition → \'400: Invalid status
                   transition from X to Y\'.
  ---------------- --------------------------------------------------

**Screen STORE-012 --- Current Stock View**

  ---------------- ----------------------------------------------------------------------
  **Screen ID**    STORE-012

  **Screen Name**  Current Stock Levels

  **Purpose**      Displays real-time stock levels for all items across all store
                   locations.

  **User Role(s)** ROLE_ADMIN, ROLE_STORE_MANAGER

  **Entry Point**  Navigation → Store → Stock \| STORE-001 Dashboard

  **Exit Points**  Item click → item price history popup \| Export → CSV download

  **Key            Location filter dropdown, Category filter, Search bar (item
  Components**     name/code), Toggle: \'Include Work-in-Store\' (OFF=raw stock only
                   \[default\], ON=consolidated = raw stock + locked qty in untransferred
                   semi-finished stock), Stock table (Item Code, Name, Category, Unit,
                   Current Qty, Days of Stock \[7-day rolling avg\], Reorder Level, Max
                   Level, Status indicator --- OK/LOW/CRITICAL, Weighted Avg Price, Last
                   Updated), Export button

  **API            GET
  Dependencies**   /api/store/stock?locationId=&categoryId=&search=&includeWorkInStore=

  **Business       BR-001: LOW = current qty ≤ reorder level. BR-002: CRITICAL = current
  Rules**          qty ≤ reorder level × 0.5. BR-003: Weighted average price is
                   recalculated on each GRN. BR-004: Zero-stock items shown with red
                   indicator. BR-005: Days of Stock = Current Qty / 7-day rolling average
                   daily consumption. BR-006: Consolidated stock (toggle ON) = raw stock
                   in hand + Σ(untransferred semi-finished stock × BOM ratio for that raw
                   item), sourced from Store Production module.

  **Validation**   N/A

  **Error States** No items in selected location → \'No stock records found for this
                   location.\'
  ---------------- ----------------------------------------------------------------------

**Screen STORE-013 --- Stock Ledger**

  ---------------- ---------------------------------------------------------------------------
  **Screen ID**    STORE-013

  **Screen Name**  Store Stock Ledger

  **Purpose**      Displays the append-only stock movement ledger for auditing and
                   reconciliation.

  **User Role(s)** ROLE_ADMIN, ROLE_STORE_MANAGER, ROLE_ACCOUNT_MANAGER (read-only)

  **Entry Point**  Navigation → Store → Ledger

  **Exit Points**  Export → CSV/PDF download

  **Key            Location filter (required), Item filter (optional), Date range filter,
  Components**     Movement type filter (IN/OUT/ALL), Paginated ledger table (Date, Reference
                   Doc#, Movement Type, Quantity, Balance After, Unit Price, Value, User),
                   Export CSV button, Export PDF button

  **API            GET
  Dependencies**   /api/store/ledger?locationId=&itemId=&fromDate=&toDate=&type=&page=&size=

  **Business       BR-001: Ledger is append-only; no edits or deletes. BR-002: Reference Doc
  Rules**          links to the originating PO or Challan. BR-003: Balance After shows running
                   balance post-movement. BR-004: Export limited to 1000 records per export to
                   prevent timeout.

  **Validation**   Location: required before loading. Date range: max 1 year per query.

  **Error States** No records for filter → \'No ledger entries found for the selected
                   criteria.\'
  ---------------- ---------------------------------------------------------------------------

**Screen STORE-014 --- Day Book**

  ---------------- --------------------------------------------------
  **Screen ID**    STORE-014

  **Screen Name**  Store Day Book

  **Purpose**      Shows item-wise daily stock movement register for
                   a selected date --- Store\'s daily In/Out register
                   with department-level breakdown.

  **User Role(s)** ROLE_ADMIN, ROLE_STORE_MANAGER,
                   ROLE_ACCOUNT_MANAGER (read-only)

  **Entry Point**  Navigation → Store → Day Book

  **Exit Points**  Export → PDF download

  **Key            Date picker (defaults to today), Location filter,
  Components**     Day Book table --- one row per item: Item Name,
                   Unit, Opening, Receipt (split: PO, Langar, CTN,
                   Other), Return (split: Purchase, Other), Transfer
                   OUT (split: CTN, LGR, Pusa), Production
                   Consumption, Production Receipt, Wastage, Closing.
                   Link: \'View Consolidated Stock\' → navigates to
                   STORE-012. Print/Export PDF button.

  **API            GET /api/store/daybook?locationId=&date={date}
  Dependencies**   

  **Business       BR-001: Day Book is an item-wise register for a
  Rules**          single date. BR-002: Opening = prior day\'s
                   Closing. BR-003: Closing = Opening +
                   Receipt(PO+Langar+CTN+Other) +
                   Return(Purchase+Other) + Production Receipt -
                   Transfer(CTN+LGR+Pusa) - Production Consumption -
                   Wastage. BR-004: CTN/LGR/Pusa denote
                   destination/source Departments (Canteen, Langar,
                   Pusa), not units of measure. BR-005: Production
                   Consumption/Receipt entries are sourced from Store
                   Production module (see STORE-015 to STORE-018).
                   BR-006: Consolidated stock toggle is intentionally
                   NOT available on this screen --- Day Book is a
                   date-bound transactional report; consolidated
                   stock is a current-moment snapshot available on
                   STORE-012.

  **Validation**   Date: required, cannot be a future date.

  **Error States** No movements on selected date → \'No stock
                   movements recorded for this date and location.\'
  ---------------- --------------------------------------------------

**5. KITCHEN MANAGEMENT MODULE SCREENS**

**Screen KTCHN-001 --- Kitchen Dashboard**

  ---------------- --------------------------------------------------
  **Screen ID**    KTCHN-001

  **Screen Name**  Kitchen Dashboard

  **Purpose**      Provides Kitchen Manager with a real-time
                   operational overview: raw material stock, pending
                   production orders, and recent production activity.

  **User Role(s)** ROLE_ADMIN, ROLE_KITCHEN_MANAGER

  **Entry Point**  Post-login redirect for ROLE_KITCHEN_MANAGER \|
                   Navigation → Kitchen → Kitchen Dashboard

  **Exit Points**  Pending Orders widget → KTCHN-005 \| Low Stock →
                   KTCHN-009 \| Create Production → KTCHN-006

  **Key            KPI Cards: Pending Production Orders, In-Progress
  Components**     Orders, Raw Material Low Stock count,
                   Semi-Finished Stock. Pending Production Orders
                   table. Raw Material Stock alerts. Recent
                   Production Activity feed.

  **API            GET /api/kitchen/production-orders?status=PENDING
  Dependencies**   \| GET /api/kitchen/raw-material-stock/summary \|
                   GET /api/kitchen/semi-finished-stock/summary

  **Business       BR-001: Dashboard scoped to logged-in manager\'s
  Rules**          kitchen location. BR-002: Low stock threshold for
                   raw materials = reorder level defined in
                   recipe_items.

  **Validation**   N/A

  **Error States** Per-widget error states with retry.
  ---------------- --------------------------------------------------

**Screen KTCHN-002 --- Recipe Items Master**

  ---------------- --------------------------------------------------
  **Screen ID**    KTCHN-002

  **Screen Name**  Recipe Items Master

  **Purpose**      Manages the item master for the kitchen module,
                   classifying items as RAW_MATERIAL, SEMI_FINISHED,
                   or FINISHED.

  **User Role(s)** ROLE_ADMIN, ROLE_KITCHEN_MANAGER

  **Entry Point**  Navigation → Kitchen → Recipe Items

  **Exit Points**  Add Item → create form \| Row click → detail/edit

  **Key            Item table (Code, Name, Type badge, Unit, Status,
  Components**     Actions), Type filter
                   (RAW_MATERIAL/SEMI_FINISHED/FINISHED), Add Item
                   button, Search bar

  **API            GET /api/kitchen/recipe-items \| POST
  Dependencies**   /api/kitchen/recipe-items \| PUT
                   /api/kitchen/recipe-items/{id}

  **Business       BR-001: Item type determines which stock table it
  Rules**          maps to. BR-002: FINISHED items are produced for
                   canteen consumption. BR-003: Item codes must be
                   unique within the kitchen module.

  **Validation**   Name: required. Type: required. Unit: required.

  **Error States** Duplicate code → 409 error.
  ---------------- --------------------------------------------------

**Screen KTCHN-003 --- Recipe List**

  ---------------- --------------------------------------------------
  **Screen ID**    KTCHN-003

  **Screen Name**  Recipe List

  **Purpose**      Displays all defined recipes and allows navigation
                   to recipe details for creation or editing.

  **User Role(s)** ROLE_ADMIN, ROLE_KITCHEN_MANAGER

  **Entry Point**  Navigation → Kitchen → Recipes

  **Exit Points**  Create Recipe → KTCHN-004 \| Row click → KTCHN-004
                   (edit mode)

  **Key            Recipe table (Name, Output Item, Batch Size, Unit,
  Components**     Estimated Cost, Status, Actions), Add Recipe
                   button, Search bar, Status filter

  **API            GET /api/kitchen/recipes
  Dependencies**   

  **Business       BR-001: Each recipe produces one output item
  Rules**          (SEMI_FINISHED or FINISHED). BR-002: Recipe can
                   have multiple ingredient lines. BR-003:
                   Deactivated recipes cannot be used in new
                   production orders.

  **Validation**   N/A (list view)

  **Error States** Empty state → \'No recipes defined. Create your
                   first recipe.\'
  ---------------- --------------------------------------------------

**Screen KTCHN-004 --- Recipe Detail / Create**

  ---------------- --------------------------------------------------
  **Screen ID**    KTCHN-004

  **Screen Name**  Recipe Detail & Ingredients

  **Purpose**      Allows creation and editing of a recipe including
                   its ingredient list, quantities, and wastage
                   factors.

  **User Role(s)** ROLE_ADMIN, ROLE_KITCHEN_MANAGER

  **Entry Point**  KTCHN-003 (Create or row click)

  **Exit Points**  Save → KTCHN-003 \| Cancel → KTCHN-003

  **Key            Recipe Name, Output Item dropdown
  Components**     (SEMI_FINISHED/FINISHED), Batch Size, Unit,
                   Preparation Time, Notes. Ingredient table: Item
                   dropdown (RAW_MATERIAL/SEMI_FINISHED), Quantity
                   per Batch, Unit, Wastage Factor (%), Effective
                   Quantity (auto-calculated). Add Ingredient row,
                   Remove row. Estimated Cost display (sum of
                   ingredient × weighted avg price). Save button.

  **API            GET /api/kitchen/recipe-items (for dropdowns) \|
  Dependencies**   GET /api/kitchen/recipes/{id} \| POST
                   /api/kitchen/recipes \| PUT
                   /api/kitchen/recipes/{id}

  **Business       BR-001: Wastage factor increases effective
  Rules**          ingredient quantity: effective = qty × (1 +
                   wastage%). BR-002: Estimated cost = sum of
                   (effective qty × ingredient weighted avg price).
                   BR-003: Circular recipe references are not allowed
                   (output item cannot be an ingredient in its own
                   recipe).

  **Validation**   Recipe Name: required. Output Item: required.
                   Batch Size: positive number. Minimum 1 ingredient.
                   Wastage Factor: 0--100.

  **Error States** Circular reference → \'400: Circular recipe
                   reference detected\'.
  ---------------- --------------------------------------------------

**Screen KTCHN-005 --- Production Order List**

  ---------------- ----------------------------------------------------
  **Screen ID**    KTCHN-005

  **Screen Name**  Production Order List

  **Purpose**      Lists all production orders with filtering by
                   status.

  **User Role(s)** ROLE_ADMIN, ROLE_KITCHEN_MANAGER

  **Entry Point**  Navigation → Kitchen → Production Orders \|
                   KTCHN-001 Dashboard

  **Exit Points**  Create → KTCHN-006 \| Row click → KTCHN-007

  **Key            Status filter
  Components**     (PENDING/IN_PROGRESS/COMPLETED/CANCELLED/FAILED),
                   Date filter, Table (Order#, Recipe, Target Qty,
                   Actual Yield, Status badge, Start Time, End Time,
                   Created By), Create Order button

  **API            GET
  Dependencies**   /api/kitchen/production-orders?status=&page=&size=

  **Business       BR-001: Default filter: PENDING + IN_PROGRESS.
  Rules**          BR-002: Completed orders show actual yield vs
                   target.

  **Validation**   N/A

  **Error States** Empty state per filter.
  ---------------- ----------------------------------------------------

**Screen KTCHN-006 --- Create Production Order**

  ---------------- --------------------------------------------------
  **Screen ID**    KTCHN-006

  **Screen Name**  Create Production Order Form

  **Purpose**      Allows Kitchen Manager to create a new production
                   order referencing a recipe and target batch
                   quantity.

  **User Role(s)** ROLE_ADMIN, ROLE_KITCHEN_MANAGER

  **Entry Point**  KTCHN-005 (Create button)

  **Exit Points**  Save → KTCHN-007 \| Cancel → KTCHN-005

  **Key            Kitchen Location dropdown, Recipe dropdown (active
  Components**     only), Target Batch Quantity, Planned Start
                   Date/Time, Notes. Ingredient availability check
                   panel: shows required qty vs available qty per
                   ingredient (green/red), Shortage warning banner.
                   Create Order button.

  **API            GET /api/kitchen/recipes (active) \| GET
  Dependencies**   /api/kitchen/raw-material-stock?locationId= \|
                   POST /api/kitchen/production-orders

  **Business       BR-001: System checks ingredient availability on
  Rules**          recipe selection. BR-002: Warning shown if any
                   ingredient is below required quantity --- order
                   can still be created with acknowledgment. BR-003:
                   Production order starts as PENDING.

  **Validation**   Recipe: required. Target Qty: positive integer.
                   Planned Start: required, future datetime.

  **Error States** No active recipes → \'No active recipes available.
                   Create a recipe first.\'
  ---------------- --------------------------------------------------

**Screen KTCHN-007 --- Production Order Detail & Logging**

  ---------------- --------------------------------------------------
  **Screen ID**    KTCHN-007

  **Screen Name**  Production Order Detail & Log Entry

  **Purpose**      Displays production order details and allows
                   logging actual ingredient consumption, yield, and
                   wastage.

  **User Role(s)** ROLE_ADMIN, ROLE_KITCHEN_MANAGER

  **Entry Point**  KTCHN-005 (row click)

  **Exit Points**  Complete → batch distribution modal → KTCHN-005 \|
                   Cancel Order → KTCHN-005

  **Key            Order header (Order#, Recipe, Kitchen, Target Qty,
  Components**     Status badge, Planned Start, Actual Start/End),
                   Ingredient Consumption Log table (Ingredient,
                   Required Qty, Actual Consumed input, Wastage
                   input), Yield input (Actual Yield), Production
                   Notes, Action buttons: Start, Complete, Cancel
                   (based on status), Batch Distribution modal (on
                   Complete: distribute yield to canteens with qty
                   per canteen inputs), Production Logs history tab

  **API            GET /api/kitchen/production-orders/{id} \| PATCH
  Dependencies**   /api/kitchen/production-orders/{id}/status \| POST
                   /api/kitchen/production-logs \| POST
                   /api/kitchen/batch-distributions

  **Business       BR-001: Start transitions PENDING → IN_PROGRESS,
  Rules**          records actual start time. BR-002: Complete
                   transitions IN_PROGRESS → COMPLETED, requires
                   yield input. BR-003: Completing order deducts raw
                   material stock, credits semi-finished/finished
                   stock. BR-004: Batch distribution sum cannot
                   exceed actual yield.

  **Validation**   Actual Consumed: non-negative. Actual Yield:
                   positive, ≤ target batch × 1.2 (max 20% over-yield
                   before warning). Distribution sum ≤ yield.

  **Error States** Over-distribution → \'400: Distribution quantities
                   exceed available yield.\'
  ---------------- --------------------------------------------------

**Screen KTCHN-008 --- Kitchen Transfers**

  ---------------- --------------------------------------------------
  **Screen ID**    KTCHN-008

  **Screen Name**  Kitchen Transfers

  **Purpose**      Manages inter-kitchen stock transfers.

  **User Role(s)** ROLE_ADMIN, ROLE_KITCHEN_MANAGER

  **Entry Point**  Navigation → Kitchen → Kitchen Transfers

  **Exit Points**  Create → create form \| Row click → detail

  **Key            Transfer list table, Create Transfer button,
  Components**     Status filter. Detail: Source Kitchen, Destination
                   Kitchen, Transfer route, Line items (Item, Qty),
                   Status action buttons, Timeline

  **API            GET /api/kitchen/kitchen-transfers \| POST
  Dependencies**   /api/kitchen/kitchen-transfers \| PATCH
                   /api/kitchen/kitchen-transfers/{id}/status

  **Business       BR-001: Transfer route must exist in
  Rules**          kitchen_transfer_routes. BR-002: Stock deducted
                   from source on dispatch, credited at destination
                   on receipt.

  **Validation**   Route: required. Qty: positive, ≤ available stock
                   at source.

  **Error States** No transfer route defined → \'400: No transfer
                   route defined between these kitchens.\'
  ---------------- --------------------------------------------------

**Screen KTCHN-009 --- Raw Material Stock**

  ---------------- --------------------------------------------------
  **Screen ID**    KTCHN-009

  **Screen Name**  Raw Material Stock View

  **Purpose**      Displays current raw material stock levels at the
                   kitchen location.

  **User Role(s)** ROLE_ADMIN, ROLE_KITCHEN_MANAGER

  **Entry Point**  Navigation → Kitchen → Raw Material Stock \|
                   KTCHN-001 Dashboard

  **Exit Points**  Back → KTCHN-001

  **Key            Kitchen location filter, Search bar, Stock table
  Components**     (Item, Type, Unit, Available Qty, Reserved Qty,
                   Reorder Level, Status indicator), Export button

  **API            GET /api/kitchen/raw-material-stock?locationId=
  Dependencies**   

  **Business       BR-001: Reserved quantity = quantity committed to
  Rules**          in-progress production orders. BR-002: Available =
                   total - reserved.

  **Validation**   N/A

  **Error States** No stock → \'No raw material stock at this
                   location.\'
  ---------------- --------------------------------------------------

**Screen KTCHN-010 --- Kitchen Ledger**

  ---------------- -------------------------------------------------------------------
  **Screen ID**    KTCHN-010

  **Screen Name**  Kitchen Ledger

  **Purpose**      Append-only ledger of all kitchen stock movements per item per
                   kitchen location.

  **User Role(s)** ROLE_ADMIN, ROLE_KITCHEN_MANAGER

  **Entry Point**  Navigation → Kitchen → Kitchen Ledger

  **Exit Points**  Export → CSV download

  **Key            Location filter, Item filter, Date range filter, Movement type
  Components**     filter (IN/OUT/PRODUCTION/TRANSFER), Paginated ledger table (Date,
                   Reference, Type, Qty, Balance After, User), Export CSV

  **API            GET
  Dependencies**   /api/kitchen/kitchen-ledger?locationId=&itemId=&fromDate=&toDate=

  **Business       BR-001: Append-only, no edits. BR-002: Reference links to
  Rules**          production order or transfer document.

  **Validation**   Location: required.

  **Error States** No records → empty state.
  ---------------- -------------------------------------------------------------------

**6. CANTEEN MANAGEMENT MODULE SCREENS**

**Screen CNTN-001 --- Canteen Dashboard**

  ---------------- --------------------------------------------------
  **Screen ID**    CNTN-001

  **Screen Name**  Canteen Dashboard

  **Purpose**      Provides Canteen Manager with real-time
                   operational overview of finished goods,
                   preparation orders, and consumption status.

  **User Role(s)** ROLE_ADMIN, ROLE_CANTEEN_MANAGER

  **Entry Point**  Post-login redirect for ROLE_CANTEEN_MANAGER \|
                   Navigation → Canteen → Dashboard

  **Exit Points**  Widgets link to respective detail screens

  **Key            KPI Cards: Finished Goods Items, Pending
  Components**     Preparations, Today\'s Consumption Total, Wastage
                   Today. Low Stock Finished Goods list. Pending
                   Preparation Orders table. Today\'s Daily Report
                   status (Submitted/Not Submitted).

  **API            GET /api/canteen/finished-goods-stock/summary \|
  Dependencies**   GET /api/canteen/preparation-orders?status=PENDING
                   \| GET /api/canteen/daily-reports?date=today

  **Business       BR-001: Dashboard scoped to logged-in manager\'s
  Rules**          canteen location. BR-002: Daily Report status
                   shows prominent warning if not submitted by 20:00.

  **Validation**   N/A

  **Error States** Per-widget errors.
  ---------------- --------------------------------------------------

**Screen CNTN-002 --- Menu Items Management**

  ---------------- --------------------------------------------------
  **Screen ID**    CNTN-002

  **Screen Name**  Menu Items

  **Purpose**      Manages the canteen menu item master, linking
                   canteen menu items to kitchen recipe items.

  **User Role(s)** ROLE_ADMIN, ROLE_CANTEEN_MANAGER

  **Entry Point**  Navigation → Canteen → Menus

  **Exit Points**  Add Item → create form \| Row click → edit form

  **Key            Menu item table (Name, Category, Linked Recipe
  Components**     Item, Selling Price, Unit, Status), Add Menu Item
                   button, Search, Category filter

  **API            GET /api/canteen/menu-items \| POST
  Dependencies**   /api/canteen/menu-items \| PUT
                   /api/canteen/menu-items/{id}

  **Business       BR-001: Menu item links to a kitchen FINISHED
  Rules**          recipe item. BR-002: Selling price is
                   informational only in Phase 1 (no POS
                   integration). BR-003: Deactivated menu items
                   cannot be selected in preparation orders.

  **Validation**   Name: required. Linked Recipe Item: required.
                   Selling Price: positive decimal.

  **Error States** No recipe items available → warning to create
                   recipe items in Kitchen module first.
  ---------------- --------------------------------------------------

**Screen CNTN-003 --- Preparation Order List**

  ---------------- -----------------------------------------------------
  **Screen ID**    CNTN-003

  **Screen Name**  Preparation Order List

  **Purpose**      Lists all preparation orders at the canteen with
                   status filtering.

  **User Role(s)** ROLE_ADMIN, ROLE_CANTEEN_MANAGER

  **Entry Point**  Navigation → Canteen → Preparation Orders \| CNTN-001
                   Dashboard

  **Exit Points**  Create → CNTN-004 \| Row click → CNTN-005

  **Key            Status filter, Date filter, Table (Order#, Menu Item,
  Components**     Qty, Status, Created, Actions), Create Order button

  **API            GET
  Dependencies**   /api/canteen/preparation-orders?status=&page=&size=

  **Business       BR-001: Orders default to today\'s date filter.
  Rules**          BR-002: COMPLETED orders show actual yield.

  **Validation**   N/A

  **Error States** Empty state per filter.
  ---------------- -----------------------------------------------------

**Screen CNTN-004 --- Create Preparation Order**

  ---------------- --------------------------------------------------
  **Screen ID**    CNTN-004

  **Screen Name**  Create Preparation Order Form

  **Purpose**      Allows Canteen Manager to create a preparation
                   order for a menu item.

  **User Role(s)** ROLE_ADMIN, ROLE_CANTEEN_MANAGER

  **Entry Point**  CNTN-003 (Create button)

  **Exit Points**  Save → CNTN-005 \| Cancel → CNTN-003

  **Key            Canteen Location (read-only, auto-set), Menu Item
  Components**     dropdown, Target Quantity, Planned Time, Notes.
                   Ingredient availability panel (shows raw
                   material/semi-finished availability). Create
                   button.

  **API            GET /api/canteen/menu-items \| GET
  Dependencies**   /api/canteen/raw-material-stock \| POST
                   /api/canteen/preparation-orders

  **Business       BR-001: System checks ingredient availability on
  Rules**          menu item selection. BR-002: Order starts as
                   PENDING.

  **Validation**   Menu Item: required. Target Qty: positive integer.

  **Error States** No active menu items → prompt to add menu items.
  ---------------- --------------------------------------------------

**Screen CNTN-005 --- Preparation Order Detail**

  ---------------- --------------------------------------------------
  **Screen ID**    CNTN-005

  **Screen Name**  Preparation Order Detail & Log

  **Purpose**      Shows preparation order details and allows logging
                   actual consumption and yield.

  **User Role(s)** ROLE_ADMIN, ROLE_CANTEEN_MANAGER

  **Entry Point**  CNTN-003 (row click)

  **Exit Points**  Back → CNTN-003

  **Key            Order header, Ingredient consumption log (same
  Components**     pattern as KTCHN-007), Actual Yield input, Status
                   action buttons (Start, Complete, Cancel),
                   Preparation Logs history

  **API            GET /api/canteen/preparation-orders/{id} \| PATCH
  Dependencies**   /api/canteen/preparation-orders/{id}/status \|
                   POST /api/canteen/preparation-logs

  **Business       BR-001: Completing order credits finished goods
  Rules**          stock. BR-002: Shelf life tracking starts on
                   completion --- items older than shelf life are
                   flagged.

  **Validation**   Same as KTCHN-007.

  **Error States** Same pattern as KTCHN-007.
  ---------------- --------------------------------------------------

**Screen CNTN-006 --- Finished Goods Stock**

  ---------------- --------------------------------------------------
  **Screen ID**    CNTN-006

  **Screen Name**  Finished Goods Stock

  **Purpose**      Shows real-time finished goods stock at the
                   canteen including shelf life status.

  **User Role(s)** ROLE_ADMIN, ROLE_CANTEEN_MANAGER

  **Entry Point**  Navigation → Canteen → Finished Goods \| CNTN-001
                   Dashboard

  **Exit Points**  Back → CNTN-001

  **Key            Canteen location filter, Finished goods table
  Components**     (Item, Unit, Available Qty, Produced Today,
                   Consumed Today, Expiry Date, Shelf Life Status
                   badge --- FRESH/EXPIRING SOON/EXPIRED), Export
                   button

  **API            GET /api/canteen/finished-goods-stock?locationId=
  Dependencies**   

  **Business       BR-001: Daily counter resets at midnight. BR-002:
  Rules**          EXPIRING SOON = shelf life remaining ≤ 4 hours.
                   BR-003: EXPIRED items flagged in red; should be
                   recorded as wastage.

  **Validation**   N/A

  **Error States** No finished goods → \'No finished goods in stock.
                   Create a preparation order.\'
  ---------------- --------------------------------------------------

**Screen CNTN-007 --- Consumption Records**

  ---------------- --------------------------------------------------
  **Screen ID**    CNTN-007

  **Screen Name**  Consumption Records

  **Purpose**      Allows recording and viewing of finished goods
                   consumption at the canteen counter.

  **User Role(s)** ROLE_ADMIN, ROLE_CANTEEN_MANAGER

  **Entry Point**  Navigation → Canteen → Consumption \| CNTN-001
                   Dashboard

  **Exit Points**  Back → CNTN-001

  **Key            Add Consumption Record form (Menu Item dropdown,
  Components**     Quantity, Time, Counter/Shift), Today\'s
                   Consumption table (Item, Qty, Time, Recorded By),
                   Export button

  **API            POST /api/canteen/consumption-records \| GET
  Dependencies**   /api/canteen/consumption-records?date=

  **Business       BR-001: Consumption deducts from finished goods
  Rules**          stock. BR-002: Cannot record consumption exceeding
                   available finished goods. BR-003: Consumption
                   records feed into daily report auto-calculation.

  **Validation**   Qty: positive integer, ≤ available finished goods
                   for that item.

  **Error States** Over-consume → \'400: Consumption quantity exceeds
                   available finished goods.\'
  ---------------- --------------------------------------------------

**Screen CNTN-008 --- Wastage Records**

  ---------------- --------------------------------------------------
  **Screen ID**    CNTN-008

  **Screen Name**  Wastage Records

  **Purpose**      Allows recording of food wastage with reason codes
                   for daily report and trend analysis.

  **User Role(s)** ROLE_ADMIN, ROLE_CANTEEN_MANAGER

  **Entry Point**  Navigation → Canteen → Wastage

  **Exit Points**  Back → CNTN-001

  **Key            Add Wastage form (Item dropdown, Quantity, Wastage
  Components**     Reason dropdown --- Over-prepared/Expired/Quality
                   Issue/Spillage/Other, Notes, Time), Today\'s
                   Wastage table, Export button

  **API            POST /api/canteen/wastage-records \| GET
  Dependencies**   /api/canteen/wastage-records?date=

  **Business       BR-001: Wastage deducts from finished goods stock
  Rules**          (same as consumption). BR-002: Wastage feeds into
                   daily report. BR-003: Reason code is required.

  **Validation**   Qty: positive integer. Reason: required.

  **Error States** Over-wastage → same as over-consumption.
  ---------------- --------------------------------------------------

**Screen CNTN-009 --- Canteen Transfers**

  ---------------- --------------------------------------------------
  **Screen ID**    CNTN-009

  **Screen Name**  Canteen Transfers

  **Purpose**      Allows Canteen Manager to request raw material
                   from kitchen or initiate inter-canteen transfers.

  **User Role(s)** ROLE_ADMIN, ROLE_CANTEEN_MANAGER

  **Entry Point**  Navigation → Canteen → Challan → Request /
                   Transfer Material

  **Exit Points**  Create → list \| Row click → detail

  **Key            Two tabs: Request Material (from Kitchen) and
  Components**     Transfer Material (between Canteens). Transfer
                   list table. Create Transfer button. Detail: route,
                   line items, status timeline.

  **API            GET /api/canteen/canteen-transfers \| POST
  Dependencies**   /api/canteen/canteen-transfers \| PATCH
                   /api/canteen/canteen-transfers/{id}/status

  **Business       BR-001: Transfer route must be pre-defined.
  Rules**          BR-002: Outgoing transfers deduct from canteen
                   stock, incoming credits.

  **Validation**   Route: required. Qty: positive.

  **Error States** No defined routes → prompt Admin to configure
                   transfer routes.
  ---------------- --------------------------------------------------

**Screen CNTN-010 --- Canteen Ledger**

  ---------------- -------------------------------------------------------------------
  **Screen ID**    CNTN-010

  **Screen Name**  Canteen Ledger

  **Purpose**      Append-only ledger of all canteen stock movements.

  **User Role(s)** ROLE_ADMIN, ROLE_CANTEEN_MANAGER, ROLE_ACCOUNT_MANAGER (read-only)

  **Entry Point**  Navigation → Canteen → Ledger

  **Exit Points**  Export → CSV

  **Key            Location filter, Item filter, Date range, Movement type filter,
  Components**     Paginated ledger table, Export button

  **API            GET
  Dependencies**   /api/canteen/canteen-ledger?locationId=&itemId=&fromDate=&toDate=

  **Business       BR-001: Append-only. BR-002: Reference links to preparation order,
  Rules**          consumption record, wastage record, or transfer.

  **Validation**   Location: required.

  **Error States** No records → empty state.
  ---------------- -------------------------------------------------------------------

**Screen CNTN-011 --- Daily Report**

  ---------------- --------------------------------------------------
  **Screen ID**    CNTN-011

  **Screen Name**  Daily Report

  **Purpose**      Auto-calculated daily report per canteen per date.
                   Submitted by canteen manager and approved by
                   Admin.

  **User Role(s)** ROLE_ADMIN (view + approve), ROLE_CANTEEN_MANAGER
                   (view + submit)

  **Entry Point**  Navigation → Canteen → Daily Report \| CNTN-001
                   Dashboard

  **Exit Points**  Submit → same page (locked) \| Approve (Admin) →
                   same page (approved) \| Back → CNTN-001

  **Key            Date picker (defaults to today), Canteen location
  Components**     (auto), Report table (Item, Opening Stock,
                   Received, Prepared, Consumed, Wasted, Closing
                   Stock --- all auto-calculated), Remarks field
                   (editable before submit), Submit Report button
                   (Canteen Mgr), Approve/Reject buttons (Admin),
                   Status badge
                   (NOT_SUBMITTED/SUBMITTED/APPROVED/REJECTED)

  **API            GET /api/canteen/daily-reports?date=&locationId=
  Dependencies**   \| POST /api/canteen/daily-reports/{id}/submit \|
                   PATCH /api/canteen/daily-reports/{id}/approve

  **Business       BR-001: Report is unique per canteen per date.
  Rules**          BR-002: Once submitted, canteen manager cannot
                   edit without Admin rejection. BR-003: Closing
                   Stock = Opening + Received + Prepared - Consumed -
                   Wasted. BR-004: One report per canteen per day.

  **Validation**   Cannot submit a future-dated report. Cannot submit
                   if closing stock is negative (data inconsistency
                   flag).

  **Error States** Negative closing stock → warning banner \'Closing
                   stock for item X is negative. Please review
                   consumption and wastage entries.\'
  ---------------- --------------------------------------------------

**Screen CNTN-012 --- Daily Report Detail**

  ---------------- --------------------------------------------------
  **Screen ID**    CNTN-012

  **Screen Name**  Daily Report Detail (History)

  **Purpose**      Read-only view of a historical daily report.

  **User Role(s)** ROLE_ADMIN, ROLE_CANTEEN_MANAGER

  **Entry Point**  CNTN-011 (past date selection or report history
                   link)

  **Exit Points**  Back → CNTN-011

  **Key            Same layout as CNTN-011 but fully read-only.
  Components**     Approval timestamp and approver name shown. Export
                   PDF button.

  **API            GET /api/canteen/daily-reports/{id}
  Dependencies**   

  **Business       BR-001: Approved reports are immutable. BR-002:
  Rules**          Export generates PDF with organization header.

  **Validation**   N/A

  **Error States** Report not found → 404 page.
  ---------------- --------------------------------------------------

**7. ACCOUNTS MODULE SCREENS (PLANNED)**

The following screens are planned for the Account Management module
(account-service). This service is not yet built. Screen specifications
are preliminary and will be refined during the Accounts Module
requirements phase.

  -------------- ---------------- ------------------- -----------------------------------------
  **Screen ID**  **Screen Name**      **Purpose**                   **Key APIs**

   **ACCT-001**      Accounts        KPI overview:           GET /api/accounts/dashboard
                    Dashboard       Pending bills,    
                                   overdue payments,  
                                    total payables,   
                                  recent transactions 

   **ACCT-002**   Pending Bills   Lists auto-created   GET /api/accounts/bills?status=PENDING
                       List       supplier bills from 
                                  po-received events, 
                                     filterable by    
                                    supplier/status   

   **ACCT-003**   Bill Detail &     Shows bill line     GET /api/accounts/bills/{id} \| PATCH
                   Verification    items vs PO line        /api/accounts/bills/{id}/verify
                                       items for      
                                     verification,    
                                        allows        
                                    Approve/Reject    

   **ACCT-004**  Payment Approval   Records payment          POST /api/accounts/payments
                                  against a verified  
                                     bill, updates    
                                    vendor ledger,    
                                    triggers Kafka    
                                         event        

   **ACCT-005**   Vendor Ledger   Append-only ledger                     GET
                                  of all payables and  /api/accounts/vendor-ledger?supplierId=
                                     payments per     
                                       supplier       
  -------------- ---------------- ------------------- -----------------------------------------

**8. COMPLETE SCREEN HIERARCHY**

The following hierarchy shows all 52 screens organized by module and
navigation structure:

+:----------------:+:----------------:+:----------------:+:----------------:+
| **Module**       | **Screen ID**    | **Screen Name**  | **Status**       |
+------------------+------------------+------------------+------------------+
| **Authentication Module (AUTH)**                                          |
+------------------+------------------+------------------+------------------+
| AUTH             | AUTH-001         | Login Page       | **Built**        |
+------------------+------------------+------------------+------------------+
| AUTH             | AUTH-002         | Forgot Password  | **Built**        |
|                  |                  | Page             |                  |
+------------------+------------------+------------------+------------------+
| AUTH             | AUTH-003         | Reset Password   | **Built**        |
|                  |                  | Page             |                  |
+------------------+------------------+------------------+------------------+
| AUTH             | AUTH-004         | Register Page    | **Built**        |
+------------------+------------------+------------------+------------------+
| AUTH             | AUTH-005         | My Profile Page  | **Built**        |
+------------------+------------------+------------------+------------------+
| **Admin Module (ADMIN)**                                                  |
+------------------+------------------+------------------+------------------+
| ADMIN            | ADMIN-001        | Admin Dashboard  | **Built**        |
+------------------+------------------+------------------+------------------+
| ADMIN            | ADMIN-002        | User Management  | **Built**        |
|                  |                  | List             |                  |
+------------------+------------------+------------------+------------------+
| ADMIN            | ADMIN-003        | User Detail &    | **Built**        |
|                  |                  | Edit             |                  |
+------------------+------------------+------------------+------------------+
| ADMIN            | ADMIN-004        | Create User      | **Built**        |
+------------------+------------------+------------------+------------------+
| ADMIN            | ADMIN-005        | Service Health   | **Built**        |
|                  |                  | Monitor          |                  |
+------------------+------------------+------------------+------------------+
| ADMIN            | ADMIN-006        | Audit Log Viewer | **Planned**      |
+------------------+------------------+------------------+------------------+
| **Store Management Module (STORE)**                                       |
+------------------+------------------+------------------+------------------+
| STORE            | STORE-001        | Store Dashboard  | **In Progress**  |
+------------------+------------------+------------------+------------------+
| STORE            | STORE-002        | Item Categories  | **In Progress**  |
+------------------+------------------+------------------+------------------+
| STORE            | STORE-003        | Item Master      | **In Progress**  |
+------------------+------------------+------------------+------------------+
| STORE            | STORE-004        | Supplier         | **In Progress**  |
|                  |                  | Management       |                  |
+------------------+------------------+------------------+------------------+
| STORE            | STORE-005        | Supplier Items   | **In Progress**  |
|                  |                  | (Pricing)        |                  |
+------------------+------------------+------------------+------------------+
| STORE            | STORE-006        | Purchase Order   | **In Progress**  |
|                  |                  | List             |                  |
+------------------+------------------+------------------+------------------+
| STORE            | STORE-007        | Create Purchase  | **In Progress**  |
|                  |                  | Order            |                  |
+------------------+------------------+------------------+------------------+
| STORE            | STORE-008        | PO Detail & GRN  | **In Progress**  |
+------------------+------------------+------------------+------------------+
| STORE            | STORE-009        | Transfer Challan | **In Progress**  |
|                  |                  | List             |                  |
+------------------+------------------+------------------+------------------+
| STORE            | STORE-010        | Create Transfer  | **In Progress**  |
|                  |                  | Challan          |                  |
+------------------+------------------+------------------+------------------+
| STORE            | STORE-011        | Transfer Challan | **In Progress**  |
|                  |                  | Detail           |                  |
+------------------+------------------+------------------+------------------+
| STORE            | STORE-012        | Current Stock    | **In Progress**  |
|                  |                  | View             |                  |
+------------------+------------------+------------------+------------------+
| STORE            | STORE-013        | Stock Ledger     | **In Progress**  |
+------------------+------------------+------------------+------------------+
| STORE            | STORE-014        | Day Book         | **In Progress**  |
+------------------+------------------+------------------+------------------+
| **Kitchen Management Module (KTCHN)**                                     |
+------------------+------------------+------------------+------------------+
| KTCHN            | KTCHN-001        | Kitchen          | **In Progress**  |
|                  |                  | Dashboard        |                  |
+------------------+------------------+------------------+------------------+
| KTCHN            | KTCHN-002        | Recipe Items     | **In Progress**  |
|                  |                  | Master           |                  |
+------------------+------------------+------------------+------------------+
| KTCHN            | KTCHN-003        | Recipe List      | **In Progress**  |
+------------------+------------------+------------------+------------------+
| KTCHN            | KTCHN-004        | Recipe Detail /  | **In Progress**  |
|                  |                  | Create           |                  |
+------------------+------------------+------------------+------------------+
| KTCHN            | KTCHN-005        | Production Order | **In Progress**  |
|                  |                  | List             |                  |
+------------------+------------------+------------------+------------------+
| KTCHN            | KTCHN-006        | Create           | **In Progress**  |
|                  |                  | Production Order |                  |
+------------------+------------------+------------------+------------------+
| KTCHN            | KTCHN-007        | Production Order | **In Progress**  |
|                  |                  | Detail & Log     |                  |
+------------------+------------------+------------------+------------------+
| KTCHN            | KTCHN-008        | Kitchen          | **In Progress**  |
|                  |                  | Transfers        |                  |
+------------------+------------------+------------------+------------------+
| KTCHN            | KTCHN-009        | Raw Material     | **In Progress**  |
|                  |                  | Stock            |                  |
+------------------+------------------+------------------+------------------+
| KTCHN            | KTCHN-010        | Kitchen Ledger   | **In Progress**  |
+------------------+------------------+------------------+------------------+
| **Canteen Management Module (CNTN)**                                      |
+------------------+------------------+------------------+------------------+
| CNTN             | CNTN-001         | Canteen          | **In Progress**  |
|                  |                  | Dashboard        |                  |
+------------------+------------------+------------------+------------------+
| CNTN             | CNTN-002         | Menu Items       | **In Progress**  |
|                  |                  | Management       |                  |
+------------------+------------------+------------------+------------------+
| CNTN             | CNTN-003         | Preparation      | **In Progress**  |
|                  |                  | Order List       |                  |
+------------------+------------------+------------------+------------------+
| CNTN             | CNTN-004         | Create           | **In Progress**  |
|                  |                  | Preparation      |                  |
|                  |                  | Order            |                  |
+------------------+------------------+------------------+------------------+
| CNTN             | CNTN-005         | Preparation      | **In Progress**  |
|                  |                  | Order Detail     |                  |
+------------------+------------------+------------------+------------------+
| CNTN             | CNTN-006         | Finished Goods   | **In Progress**  |
|                  |                  | Stock            |                  |
+------------------+------------------+------------------+------------------+
| CNTN             | CNTN-007         | Consumption      | **In Progress**  |
|                  |                  | Records          |                  |
+------------------+------------------+------------------+------------------+
| CNTN             | CNTN-008         | Wastage Records  | **In Progress**  |
+------------------+------------------+------------------+------------------+
| CNTN             | CNTN-009         | Canteen          | **In Progress**  |
|                  |                  | Transfers        |                  |
+------------------+------------------+------------------+------------------+
| CNTN             | CNTN-010         | Canteen Ledger   | **In Progress**  |
+------------------+------------------+------------------+------------------+
| CNTN             | CNTN-011         | Daily Report     | **In Progress**  |
+------------------+------------------+------------------+------------------+
| CNTN             | CNTN-012         | Daily Report     | **In Progress**  |
|                  |                  | Detail           |                  |
+------------------+------------------+------------------+------------------+
| **Accounts Module --- PLANNED (ACCT)**                                    |
+------------------+------------------+------------------+------------------+
| ACCT             | ACCT-001         | Accounts         | **Planned**      |
|                  |                  | Dashboard        |                  |
+------------------+------------------+------------------+------------------+
| ACCT             | ACCT-002         | Pending Bills    | **Planned**      |
|                  |                  | List             |                  |
+------------------+------------------+------------------+------------------+
| ACCT             | ACCT-003         | Bill Detail &    | **Planned**      |
|                  |                  | Verification     |                  |
+------------------+------------------+------------------+------------------+
| ACCT             | ACCT-004         | Payment Approval | **Planned**      |
+------------------+------------------+------------------+------------------+
| ACCT             | ACCT-005         | Vendor Ledger    | **Planned**      |
+------------------+------------------+------------------+------------------+
| STORE            | STORE-015        | Store BOM Master | **Planned**      |
+------------------+------------------+------------------+------------------+
| STORE            | STORE-016        | Store BOM Detail | **Planned**      |
|                  |                  | / Create         |                  |
+------------------+------------------+------------------+------------------+
| STORE            | STORE-017        | Store Production | **Planned**      |
|                  |                  | Order List       |                  |
+------------------+------------------+------------------+------------------+
| STORE            | STORE-018        | Create Store     | **Planned**      |
|                  |                  | Production Order |                  |
+------------------+------------------+------------------+------------------+

  ---------------- --------------------------------------------------
  **Screen ID**    STORE-015

  **Screen Name**  Store BOM Master

  **Purpose**      Manages Bill of Materials (BOM) for Store
                   Production --- defines raw item combinations (e.g.
                   Saunf, Cardamom) that produce a semi-finished item
                   (e.g. Tea Masala). Separate module from Kitchen
                   Recipes.

  **User Role(s)** ROLE_ADMIN, ROLE_STORE_MANAGER

  **Entry Point**  Navigation → Store → Store Production → BOM Master

  **Exit Points**  Add BOM → STORE-016 \| Row click → STORE-016
                   (edit)

  **Key            BOM table (Output Item, Ingredient Count, Status,
  Components**     Actions), Add BOM button, Search bar

  **API            GET /api/store/production-bom \| POST
  Dependencies**   /api/store/production-bom \| PUT
                   /api/store/production-bom/{id}

  **Business       BR-001: Output item must be flagged SEMI_FINISHED
  Rules**          in Item Master. BR-002: A BOM requires at least
                   one raw ingredient with a consumption ratio.
                   BR-003: This module is separate from the Kitchen
                   recipe engine.

  **Validation**   Output Item: required. At least 1 ingredient with
                   positive ratio.

  **Error States** No BOMs found → \'No production BOMs defined.
                   Create one to enable Store Production.\'
  ---------------- --------------------------------------------------

  ---------------- --------------------------------------------------
  **Screen ID**    STORE-016

  **Screen Name**  Store BOM Detail / Create

  **Purpose**      Create or edit a Store Production BOM: raw
                   ingredients and their ratios to produce one unit
                   of the semi-finished output item.

  **User Role(s)** ROLE_ADMIN, ROLE_STORE_MANAGER

  **Entry Point**  STORE-015 (Add BOM button or row click)

  **Exit Points**  Save → STORE-015 \| Cancel → STORE-015

  **Key            Output Item dropdown (SEMI_FINISHED items only),
  Components**     Ingredient rows (Raw Item dropdown, Ratio per unit
                   output), Add Ingredient row button, Save button

  **API            GET /api/store/items?type=RAW_MATERIAL \| POST
  Dependencies**   /api/store/production-bom \| PUT
                   /api/store/production-bom/{id}

  **Business       BR-001: Ratio determines Locked Qty calculation
  Rules**          used by STORE-012 consolidated stock toggle.
                   BR-002: Ingredient list cannot be empty.

  **Validation**   Output Item: required. Ratio: positive decimal per
                   ingredient.

  **Error States** Duplicate ingredient in same BOM → \'409:
                   Ingredient already added to this BOM.\'
  ---------------- --------------------------------------------------

  ---------------- --------------------------------------------------------
  **Screen ID**    STORE-017

  **Screen Name**  Store Production Order List

  **Purpose**      Lists all Store Production Orders with status filtering
                   --- tracks conversion of raw items into semi-finished
                   items within the Store.

  **User Role(s)** ROLE_ADMIN, ROLE_STORE_MANAGER

  **Entry Point**  Navigation → Store → Store Production → Orders

  **Exit Points**  Create Order → STORE-018 \| Row click → order detail

  **Key            Status filter (PENDING/COMPLETED/CANCELLED), Date range
  Components**     filter, Orders table (Order#, BOM/Output Item, Target
                   Qty, Status, Created Date, Transferred flag), Create
                   Order button

  **API            GET
  Dependencies**   /api/store/production-orders?status=&fromDate=&toDate=

  **Business       BR-001: Completed orders create semi-finished stock
  Rules**          flagged untransferred. BR-002: Transferred flag clears
                   once moved via Transfer Challan to CTN/LGR/Pusa.

  **Validation**   N/A

  **Error States** No orders found → \'No production orders for the
                   selected filters.\'
  ---------------- --------------------------------------------------------

  ---------------- --------------------------------------------------
  **Screen ID**    STORE-018

  **Screen Name**  Create Store Production Order

  **Purpose**      Allows Store Manager to create a production order
                   referencing a BOM and target output quantity; raw
                   item stock is checked and deducted on completion.

  **User Role(s)** ROLE_ADMIN, ROLE_STORE_MANAGER

  **Entry Point**  STORE-017 (Create Order button)

  **Exit Points**  Save → STORE-017 (order created) \| Cancel →
                   STORE-017

  **Key            BOM dropdown (active only), Target Output
  Components**     Quantity, Notes. Ingredient availability panel:
                   required qty vs available raw stock per ingredient
                   (green/red), shortage warning. Create Order
                   button.

  **API            GET /api/store/production-bom (active) \| GET
  Dependencies**   /api/store/stock?locationId= \| POST
                   /api/store/production-orders

  **Business       BR-001: On completion, raw item stock deducted
  Rules**          immediately (Production Consumption entry in Day
                   Book). BR-002: Semi-finished output stock created
                   flagged untransferred (Production Receipt entry in
                   Day Book). BR-003: Shortage warning shown but
                   order can proceed with acknowledgment.

  **Validation**   BOM: required. Target Qty: positive number.

  **Error States** No active BOMs → \'No active production BOMs.
                   Create one in BOM Master first.\'
  ---------------- --------------------------------------------------
