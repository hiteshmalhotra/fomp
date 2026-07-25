**CANTEEN MANAGEMENT SYSTEM (CMS)**

**DATABASE DESIGN DOCUMENT**

Document No: CMS-DDD-008

Version: 1.0 \| Status: Draft \| Date: June 2026

  ---------------- ---------------- ---------------- -----------------
    **Version**        **Date**        **Author**     **Description**

        1.0           June 2026       CMS DB Team      Initial Draft
  ---------------- ---------------- ---------------- -----------------

**1. INTRODUCTION**

**1.1 Purpose**

This Database Design Document (DDD) provides a comprehensive
specification of all database schemas used by the Canteen Management
System (CMS). It covers all PostgreSQL databases (userdb, storedb,
kitchendb, canteendb, accountdb) and MongoDB databases (notificationdb,
auditdb). The document includes ER diagrams (as text notation), full
table definitions, column specifications, relationships, index
strategies, constraints, partitioning plans, and sample data. This
document is the authoritative reference for database administrators,
backend developers, and data architects.

**1.2 Database Technology Stack**

  -------------------- ------------ ---------------------- -----------------------
      **Database**      **Engine**       **Service**             **Purpose**

       **userdb**       PostgreSQL    user-service (port    User accounts, roles,
                            16              8081)           authentication state

      **storedb**       PostgreSQL   store-service (port        Items, stock,
                            16              8082)              suppliers, POs,
                                                              challans, ledger

     **kitchendb**      PostgreSQL  kitchen-service (port    Recipes, production
                            16              8084)          orders, kitchen stock,
                                                                   ledger

     **canteendb**      PostgreSQL  canteen-service (port    Menus, preparation,
                            16              8085)            consumption, daily
                                                                   reports

     **accountdb**      PostgreSQL  account-service (port  Bills, payments, vendor
                            16              8087)            ledger --- PLANNED

   **notificationdb**  MongoDB 7.0   notification-service    Email notification
                                         (port 8083)        logs, delivery status

      **auditdb**      MongoDB 7.0   audit-service (port   Immutable audit trail,
                                            8086)           90-day TTL auto-purge
  -------------------- ------------ ---------------------- -----------------------

**1.3 General Design Principles**

> **Implementation note (supersedes per-table notation below).** The
> per-table column listings in this document were authored against an
> early UUID-based design and were never fully revised. The **implemented
> schema** (Flyway migrations `V1..Vn` per service) uses the following
> conventions, which are authoritative wherever they differ from an
> individual table:
> - **Primary keys are `BIGSERIAL` (BIGINT identity)** — not UUID. There
>   is no `gen_random_uuid()` anywhere in the codebase. Every `id` column
>   shown below as `UUID`/`gen_random_uuid()` is in reality
>   `BIGSERIAL PRIMARY KEY`.
> - **Foreign keys are `BIGINT`** referencing the parent `id` (shown
>   below as `UUID FK→…`).
> - `created_at` / `updated_at` are `TIMESTAMP`, populated by JPA
>   lifecycle callbacks (`@PrePersist` / `@PreUpdate`), not DB defaults.
> - Only the challan tables (§3.11–3.12) have been fully re-synced to the
>   real schema; treat the rest as ER/relationship references, with types
>   per this note.

- All PostgreSQL tables use `BIGSERIAL` (BIGINT identity) as primary key
  --- no UUID / `gen_random_uuid()`. (Earlier drafts specified UUID; the
  implementation uses auto-increment BIGINT.)

- All tables include created_at (TIMESTAMP) and updated_at (TIMESTAMP),
  set by the application on persist/update.

- Soft delete is used instead of hard delete: is_deleted BOOLEAN or
  is_enabled BOOLEAN flags.

- All foreign keys are defined with ON DELETE RESTRICT (no cascade
  deletes) to preserve audit integrity.

- Enumerated values are stored as VARCHAR with application-level
  validation, not PostgreSQL ENUM type (for migration flexibility).

- Flyway manages all schema migrations. No DDL is executed manually in
  any environment.

- All monetary values are stored as NUMERIC(15,4) to preserve precision.

- All timestamps are stored as TIMESTAMPTZ (timezone-aware) in UTC.

**2. USERDB --- USER SERVICE DATABASE**

**2.1 ER Diagram (Text Notation)**

+-----------------------------------------------------------------+
| ┌─────────────────────────────────────┐                         |
|                                                                 |
| │ users │                                                       |
|                                                                 |
| ├─────────────────────────────────────┤                         |
|                                                                 |
| │ PK id UUID │                                                  |
|                                                                 |
| │ first_name VARCHAR(100) │                                     |
|                                                                 |
| │ last_name VARCHAR(100) │                                      |
|                                                                 |
| │ email VARCHAR(255) UQ │                                       |
|                                                                 |
| │ password VARCHAR(255) │                                       |
|                                                                 |
| │ role VARCHAR(50) │                                            |
|                                                                 |
| │ is_enabled BOOLEAN │                                          |
|                                                                 |
| │ last_login_at TIMESTAMPTZ │                                   |
|                                                                 |
| │ created_at TIMESTAMPTZ │                                      |
|                                                                 |
| │ updated_at TIMESTAMPTZ │                                      |
|                                                                 |
| └─────────────────────────────────────┘                         |
|                                                                 |
| Note: userdb contains only the \'users\' table.                 |
|                                                                 |
| All auth state (JWT blacklisting, OTP, sessions)                |
|                                                                 |
| is stored in Redis --- not in PostgreSQL.                       |
+-----------------------------------------------------------------+

**2.2 Table: users**

Purpose: Stores all CMS user accounts across all roles. Implements
Spring Security UserDetails interface via the User JPA entity.

  --------------- -------------- ----------- --------- ------------------- -----------------------
  **Column Name** **Data Type**   **Null?**   **Key**      **Default**         **Description**

        id             UUID       NOT NULL    **PK**    gen_random_uuid()      Primary key ---
                                                                             universally unique
                                                                                 identifier

    first_name     VARCHAR(100)   NOT NULL                                   User\'s first name

     last_name     VARCHAR(100)   NOT NULL                                    User\'s last name

       email       VARCHAR(255)   NOT NULL    **UQ**                        Unique email address
                                                                              --- used as login
                                                                                  username

     password      VARCHAR(255)   NOT NULL                                 BCrypt-hashed password
                                                                           (cost factor 12). Never
                                                                                 plain-text.

       role        VARCHAR(50)    NOT NULL                  ROLE_USER      RBAC role: ROLE_ADMIN,
                                                                             ROLE_STORE_MANAGER,
                                                                            ROLE_KITCHEN_MANAGER,
                                                                            ROLE_CANTEEN_MANAGER,
                                                                            ROLE_ACCOUNT_MANAGER,
                                                                                  ROLE_USER

    is_enabled       BOOLEAN      NOT NULL                    TRUE             FALSE = account
                                                                                deactivated /
                                                                             soft-deleted. Login
                                                                                   denied.

   last_login_at   TIMESTAMPTZ      NULL                      NULL            Timestamp of most
                                                                              recent successful
                                                                                login. Set by
                                                                                AuthService.

    created_at     TIMESTAMPTZ    NOT NULL                    NOW()            Record creation
                                                                               timestamp (UTC)

    updated_at     TIMESTAMPTZ    NOT NULL                    NOW()        Last update timestamp.
                                                                           Updated via \@PreUpdate
                                                                                  JPA hook.
  --------------- -------------- ----------- --------- ------------------- -----------------------

**2.3 Indexes**

  -------------------------- ---------------- --------------------------------
        **Index Name**         **Columns**              **Purpose**

      **users_email_idx           email          Enforces email uniqueness;
          (UNIQUE)**                          speeds up login lookup by email

      **users_role_idx**           role       Speeds up admin user list filter
                                                          by role

   **users_is_enabled_idx**     is_enabled    Speeds up active/inactive filter

   **users_created_at_idx**  created_at DESC   Speeds up default sort (newest
                                                 users first) in admin list
  -------------------------- ---------------- --------------------------------

**2.4 Flyway Migrations**

  ----------------------------- -------------------------------------------------
       **Migration File**                        **Description**

   V1\_\_init_user_service.sql   Creates users table with all columns. Seeds one
                                 default admin user (email: admin@cms.org, role:
                                ROLE_ADMIN, is_enabled: true). Password is BCrypt
                                             hash of \'Admin@123\'.

   V2\_\_add_last_login_at.sql   Adds last_login_at TIMESTAMPTZ column to users
                                            table with NULL default.
  ----------------------------- -------------------------------------------------

**2.5 Sample Data**

+-----------------------------------------------------------------+
| INSERT INTO users (id, first_name, last_name, email, password,  |
| role, is_enabled)                                               |
|                                                                 |
| VALUES                                                          |
|                                                                 |
| (gen_random_uuid(), \'Rajesh\', \'Kumar\', \'admin@cms.org\',   |
| \'\$2a\$12\$\...\', \'ROLE_ADMIN\', true),                      |
|                                                                 |
| (gen_random_uuid(), \'Sunita\', \'Sharma\', \'store@cms.org\',  |
| \'\$2a\$12\$\...\', \'ROLE_STORE_MANAGER\', true),              |
|                                                                 |
| (gen_random_uuid(), \'Vikram\', \'Nair\', \'kitchen@cms.org\',  |
| \'\$2a\$12\$\...\', \'ROLE_KITCHEN_MANAGER\', true),            |
|                                                                 |
| (gen_random_uuid(), \'Priya\', \'Menon\', \'canteen@cms.org\',  |
| \'\$2a\$12\$\...\', \'ROLE_CANTEEN_MANAGER\', true);            |
+-----------------------------------------------------------------+

**3. STOREDB --- STORE SERVICE DATABASE**

**3.1 ER Diagram (Text Notation)**

+-----------------------------------------------------------------+
| item_categories ──\< items ──\< stock                           |
|                                                                 |
| stock \>── store_locations                                      |
|                                                                 |
| items ──\< supplier_items \>── suppliers                        |
|                                                                 |
| items ──\< po_line_items \>── purchase_orders \>── suppliers    |
|                                                                 |
| purchase_orders ──\< item_price_history                         |
|                                                                 |
| items ──\< challan_line_items \>── transfer_challans            |
|                                                                 |
| transfer_challans: source_location_id, dest_location_id →       |
| store_locations                                                 |
|                                                                 |
| ledger: item_id → items, location_id → store_locations          |
|                                                                 |
| Tables (12 total):                                              |
|                                                                 |
| item_categories, store_locations, items, suppliers,             |
|                                                                 |
| supplier_items, stock, purchase_orders, po_line_items,          |
|                                                                 |
| item_price_history, transfer_challans, challan_line_items,      |
| ledger                                                          |
+-----------------------------------------------------------------+

**3.2 Table: item_categories**

Purpose: Master list of item categories (e.g., Vegetables, Grains,
Dairy).

  ------------- -------------- ----------- --------- ------------------- ----------------------
    **Column    **Data Type**   **Null?**   **Key**      **Default**        **Description**
     Name**                                                              

       id            UUID       NOT NULL    **PK**    gen_random_uuid()       Primary key

      name       VARCHAR(100)   NOT NULL    **UQ**                       Category display name

      code       VARCHAR(20)    NOT NULL    **UQ**                         Short unique code
                                                                           (e.g., VEG, GRN).
                                                                               Uppercase
                                                                             alphanumeric.

   description       TEXT         NULL                                    Optional description
                                                                            of the category

    is_active      BOOLEAN      NOT NULL                    TRUE          FALSE = deactivated.
                                                                           Not shown in item
                                                                            creation forms.

   created_at    TIMESTAMPTZ    NOT NULL                    NOW()           Record creation
                                                                               timestamp

   updated_at    TIMESTAMPTZ    NOT NULL                    NOW()        Last update timestamp
  ------------- -------------- ----------- --------- ------------------- ----------------------

**3.3 Table: store_locations**

Purpose: Defines physical store locations within the organization.

  ------------ -------------- ----------- --------- ------------------- ----------------------
    **Column   **Data Type**   **Null?**   **Key**      **Default**        **Description**
     Name**                                                             

       id           UUID       NOT NULL    **PK**    gen_random_uuid()       Primary key

      name      VARCHAR(200)   NOT NULL                                 Location display name
                                                                            (e.g., Central
                                                                          Warehouse, Block B
                                                                                Store)

      code      VARCHAR(20)    NOT NULL    **UQ**                        Unique location code

    address         TEXT         NULL                                    Physical address of
                                                                             the location

   is_active      BOOLEAN      NOT NULL                    TRUE           Inactive locations
                                                                        excluded from challan
                                                                               creation

   created_at   TIMESTAMPTZ    NOT NULL                    NOW()        

   updated_at   TIMESTAMPTZ    NOT NULL                    NOW()        
  ------------ -------------- ----------- --------- ------------------- ----------------------

**3.4 Table: items**

Purpose: Central item master for all store items --- raw materials,
consumables, and equipment.

  ---------------------------- --------------- ----------- ------------------------ ------------------- ----------------------
        **Column Name**         **Data Type**   **Null?**          **Key**              **Default**        **Description**

               id                   UUID        NOT NULL            **PK**           gen_random_uuid()       Primary key

          category_id               UUID        NOT NULL    **FK→item_categories**                        Item category. ON
                                                                                                           DELETE RESTRICT.

              name              VARCHAR(200)    NOT NULL                                                    Full item name

              code               VARCHAR(50)    NOT NULL            **UQ**                                Unique item code.
                                                                                                            Alphanumeric.

              unit               VARCHAR(20)    NOT NULL                                                 Unit of measure: kg,
                                                                                                        litre, piece, packet,
                                                                                                              box, gram

         reorder_level          NUMERIC(12,3)   NOT NULL                                     0           Stock quantity that
                                                                                                         triggers a low-stock
                                                                                                                alert

        max_stock_level         NUMERIC(12,3)   NOT NULL                                     0            Maximum allowable
                                                                                                        stock (for over-stock
                                                                                                              detection)

   current_weighted_avg_price   NUMERIC(15,4)   NOT NULL                                  0.0000        Weighted average cost
                                                                                                           price per unit.
                                                                                                         Updated on each GRN.

           is_active               BOOLEAN      NOT NULL                                   TRUE          FALSE = deactivated.
                                                                                                          Not usable in new
                                                                                                               orders.

           created_at            TIMESTAMPTZ    NOT NULL                                   NOW()        

           updated_at            TIMESTAMPTZ    NOT NULL                                   NOW()        

     avg_daily_consumption      NUMERIC(12,3)   NOT NULL                                     0          7-day rolling average
                                                                                                         of daily consumption
                                                                                                          qty. Recalculated
                                                                                                          daily by scheduled
                                                                                                         job. Used to compute
                                                                                                         Days_Left = current
                                                                                                           stock qty / this
                                                                                                                value.
  ---------------------------- --------------- ----------- ------------------------ ------------------- ----------------------

**3.5 Table: suppliers**

Purpose: Supplier master with contact and registration details.

  ---------------- -------------- ----------- --------- ------------------- ----------------------
  **Column Name**  **Data Type**   **Null?**   **Key**      **Default**        **Description**

         id             UUID       NOT NULL    **PK**    gen_random_uuid()       Primary key

        name        VARCHAR(200)   NOT NULL                                 Supplier company name

   contact_person   VARCHAR(100)     NULL                                   Primary contact person
                                                                                     name

       phone        VARCHAR(20)      NULL                                    Contact phone number

       email        VARCHAR(255)     NULL                                   Contact email address

      address           TEXT         NULL                                     Supplier physical
                                                                                   address

     gst_number     VARCHAR(15)      NULL      **UQ**                          GST registration
                                                                              number (15 chars).
                                                                            Nullable for informal
                                                                                   vendors.

     is_active        BOOLEAN      NOT NULL                    TRUE          FALSE = deactivated.
                                                                            Not selectable in new
                                                                                     POs.

     created_at     TIMESTAMPTZ    NOT NULL                    NOW()        

     updated_at     TIMESTAMPTZ    NOT NULL                    NOW()        
  ---------------- -------------- ----------- --------- ------------------- ----------------------

**3.6 Table: supplier_items**

Purpose: Maps items to suppliers with negotiated unit pricing. Supports
many-to-many between items and suppliers.

  ----------------------- --------------- ----------- ------------------ ------------------- ----------------------
      **Column Name**      **Data Type**   **Null?**       **Key**           **Default**        **Description**

            id                 UUID        NOT NULL         **PK**        gen_random_uuid()       Primary key

        supplier_id            UUID        NOT NULL    **FK→suppliers**                       Supplier. ON DELETE
                                                                                                   RESTRICT.

          item_id              UUID        NOT NULL      **FK→items**                           Item. ON DELETE
                                                                                                   RESTRICT.

   negotiated_unit_price   NUMERIC(15,4)   NOT NULL                                          Agreed price per unit
                                                                                             for this supplier-item
                                                                                                      pair

      effective_date           DATE        NOT NULL                         CURRENT_DATE      Date from which this
                                                                                               price is effective

         is_active            BOOLEAN      NOT NULL                             TRUE         FALSE = price expired;
                                                                                               use for historical
                                                                                                 reference only

        created_at          TIMESTAMPTZ    NOT NULL                             NOW()        

        updated_at          TIMESTAMPTZ    NOT NULL                             NOW()        
  ----------------------- --------------- ----------- ------------------ ------------------- ----------------------

Constraints: UNIQUE(supplier_id, item_id, effective_date) --- prevents
duplicate price entries for same supplier-item-date.

**3.7 Table: stock**

Purpose: Tracks current stock balance per item per store location. This
is the single source of truth for inventory levels.

  -------------------- --------------- ----------- ------------------------ ------------------- ----------------------
    **Column Name**     **Data Type**   **Null?**          **Key**              **Default**        **Description**

           id               UUID        NOT NULL            **PK**           gen_random_uuid()       Primary key

        item_id             UUID        NOT NULL         **FK→items**                            The item. ON DELETE
                                                                                                      RESTRICT.

      location_id           UUID        NOT NULL    **FK→store_locations**                      The store location. ON
                                                                                                   DELETE RESTRICT.

        quantity        NUMERIC(15,3)   NOT NULL                                   0.000          Current available
                                                                                                 quantity. Never goes
                                                                                                negative (enforced by
                                                                                                      trigger).

   weighted_avg_price   NUMERIC(15,4)   NOT NULL                                  0.0000        Weighted average price
                                                                                                  at this location.
                                                                                                   Updated on GRN.

      last_updated       TIMESTAMPTZ    NOT NULL                                   NOW()          Timestamp of last
                                                                                                    stock movement
  -------------------- --------------- ----------- ------------------------ ------------------- ----------------------

Constraints: UNIQUE(item_id, location_id) --- one stock record per
item-location pair. CHECK(quantity \>= 0).

**3.7a Table: store_production_bom**

Purpose: Bill of Materials header for Store Production --- defines a
semi-finished output item produced from raw ingredients within the Store
module. Separate from Kitchen recipes.

  ---------------------- --------------- ----------- -------------- ------------------- ---------------------
     **Column Name**      **Data Type**   **Null?**     **Key**         **Default**        **Description**

            id                UUID        NOT NULL       **PK**      gen_random_uuid()       Primary key

      output_item_id          UUID        NOT NULL    **FK→items**                       Semi-finished item
                                                                                        produced by this BOM.
                                                                                         ON DELETE RESTRICT.

   output_quantity_base   NUMERIC(12,3)   NOT NULL                           1          Base output quantity
                                                                                         this BOM yields per
                                                                                           production run
                                                                                         (ingredient ratios
                                                                                          are per this base
                                                                                                qty).

        is_active            BOOLEAN      NOT NULL                         TRUE         FALSE = deactivated,
                                                                                          unusable for new
                                                                                         production orders.

        created_at         TIMESTAMPTZ    NOT NULL                         NOW()        

        updated_at         TIMESTAMPTZ    NOT NULL                         NOW()        
  ---------------------- --------------- ----------- -------------- ------------------- ---------------------

Constraints: UNIQUE(output_item_id) --- one active BOM per output item.
output_item_id must reference an item flagged SEMI_FINISHED.

**3.7b Table: store_production_bom_ingredients**

Purpose: Line items of a Store Production BOM --- each raw ingredient
and its consumption ratio relative to the BOM\'s base output quantity.

  ---------------- --------------- ----------- ----------------------------- ------------------- ---------------------
  **Column Name**   **Data Type**   **Null?**             **Key**                **Default**        **Description**

         id             UUID        NOT NULL              **PK**              gen_random_uuid()       Primary key

       bom_id           UUID        NOT NULL    **FK→store_production_bom**                      Parent BOM. ON DELETE
                                                                                                       CASCADE.

    raw_item_id         UUID        NOT NULL           **FK→items**                              Raw ingredient item.
                                                                                                  ON DELETE RESTRICT.

   ratio_quantity   NUMERIC(12,3)   NOT NULL                                          0          Quantity of raw_item
                                                                                                 consumed per BOM base
                                                                                                 output quantity. Used
                                                                                                    for Production
                                                                                                 Consumption calc and
                                                                                                 Locked Qty (STORE-012
                                                                                                 consolidated toggle).

     created_at      TIMESTAMPTZ    NOT NULL                                        NOW()        
  ---------------- --------------- ----------- ----------------------------- ------------------- ---------------------

Constraints: UNIQUE(bom_id, raw_item_id) --- an ingredient appears once
per BOM.

**3.7c Table: store_production_orders**

Purpose: Store Production Orders --- records each production run
converting raw ingredients into semi-finished stock within the Store,
and tracks transfer status to CTN/LGR/Pusa.

  ------------------------ --------------- ----------- ----------------------------- ------------------- ---------------------
      **Column Name**       **Data Type**   **Null?**             **Key**                **Default**        **Description**

             id                 UUID        NOT NULL              **PK**              gen_random_uuid()       Primary key

           bom_id               UUID        NOT NULL    **FK→store_production_bom**                        BOM used for this
                                                                                                           order. ON DELETE
                                                                                                               RESTRICT.

        location_id             UUID        NOT NULL      **FK→store_locations**                         Store location where
                                                                                                          production occurs.

   target_output_quantity   NUMERIC(12,3)   NOT NULL                                          0             Planned output
                                                                                                              quantity of
                                                                                                          semi-finished item.

           status            VARCHAR(20)    NOT NULL                                     \'PENDING\'      PENDING, COMPLETED,
                                                                                                             or CANCELLED.

       is_transferred          BOOLEAN      NOT NULL                                        FALSE         TRUE once resulting
                                                                                                          semi-finished stock
                                                                                                         has been fully moved
                                                                                                         via Transfer Challan
                                                                                                           to CTN/LGR/Pusa.
                                                                                                            Drives Day Book
                                                                                                          Production Receipt
                                                                                                          entry and STORE-012
                                                                                                           Locked Qty calc.

        completed_at         TIMESTAMPTZ      NULL                                                       Timestamp production
                                                                                                          was completed (raw
                                                                                                            stock deducted,
                                                                                                          semi-finished stock
                                                                                                               created).

         created_by             UUID        NOT NULL           **FK→users**                              

         created_at          TIMESTAMPTZ    NOT NULL                                        NOW()        

         updated_at          TIMESTAMPTZ    NOT NULL                                        NOW()        
  ------------------------ --------------- ----------- ----------------------------- ------------------- ---------------------

Constraints: On status=COMPLETED, a trigger deducts raw_item stock (per
BOM ratio x target_output_quantity, scaled to output_quantity_base) and
creates/increments semi-finished stock for output_item_id at location_id
with is_transferred=FALSE. is_transferred flips to TRUE when linked
Transfer Challan reaches DISPATCHED status.

**3.8 Table: purchase_orders**

Purpose: Header record for supplier purchase orders.

  ------------------------ --------------- ----------- ------------------------ ------------------- ----------------------
      **Column Name**       **Data Type**   **Null?**          **Key**              **Default**        **Description**

             id                 UUID        NOT NULL            **PK**           gen_random_uuid()       Primary key

         po_number           VARCHAR(30)    NOT NULL            **UQ**                                Auto-generated PO
                                                                                                    number: PO-YYYY-NNNNN

        supplier_id             UUID        NOT NULL       **FK→suppliers**                            The supplier. ON
                                                                                                       DELETE RESTRICT.

        location_id             UUID        NOT NULL    **FK→store_locations**                        Destination store
                                                                                                    location for delivery

           status            VARCHAR(30)    NOT NULL                                   DRAFT           DRAFT \| SENT \|
                                                                                                    PARTIALLY_RECEIVED \|
                                                                                                      FULLY_RECEIVED \|
                                                                                                          CANCELLED

   expected_delivery_date       DATE          NULL                                                  Promised delivery date
                                                                                                        from supplier

           notes                TEXT          NULL                                                    Free-text notes or
                                                                                                           remarks

        total_amount        NUMERIC(15,4)   NOT NULL                                  0.0000         Sum of all line item
                                                                                                     totals. Recalculated
                                                                                                           on save.

         created_by             UUID        NOT NULL     **FK→users(userdb)**                        User ID who created
                                                                                                       the PO (cross-DB
                                                                                                        reference ---
                                                                                                        denormalized)

          sent_at            TIMESTAMPTZ      NULL                                                  Timestamp when status
                                                                                                       changed to SENT

         created_at          TIMESTAMPTZ    NOT NULL                                   NOW()        

         updated_at          TIMESTAMPTZ    NOT NULL                                   NOW()        
  ------------------------ --------------- ----------- ------------------------ ------------------- ----------------------

**3.9 Table: po_line_items**

Purpose: Individual line items within a purchase order.

  ------------------- --------------- ----------- ------------------------ ------------------- ----------------------
    **Column Name**    **Data Type**   **Null?**          **Key**              **Default**        **Description**

          id               UUID        NOT NULL            **PK**           gen_random_uuid()       Primary key

   purchase_order_id       UUID        NOT NULL    **FK→purchase_orders**                       Parent PO. ON DELETE
                                                                                               CASCADE (lines deleted
                                                                                                     with PO).

        item_id            UUID        NOT NULL         **FK→items**                              The ordered item

   ordered_quantity    NUMERIC(12,3)   NOT NULL                                                Quantity requested in
                                                                                                       the PO

   received_quantity   NUMERIC(12,3)   NOT NULL                                   0.000            Total quantity
                                                                                                  received so far
                                                                                                (incremented on GRN)

      unit_price       NUMERIC(15,4)   NOT NULL                                                 Agreed unit price at
                                                                                                time of PO creation

      line_total       NUMERIC(15,4)   NOT NULL                                                  ordered_quantity ×
                                                                                               unit_price. Calculated
                                                                                                       field.

      created_at        TIMESTAMPTZ    NOT NULL                                   NOW()        
  ------------------- --------------- ----------- ------------------------ ------------------- ----------------------

Constraints: CHECK(received_quantity \<= ordered_quantity).
CHECK(ordered_quantity \> 0). UNIQUE(purchase_order_id, item_id).

**3.10 Table: item_price_history**

Purpose: Immutable historical record of weighted average price changes
triggered by goods receipt events.

  ------------------- --------------- ----------- ------------------------ ------------------- ----------------------
    **Column Name**    **Data Type**   **Null?**          **Key**              **Default**        **Description**

          id               UUID        NOT NULL            **PK**           gen_random_uuid()       Primary key

        item_id            UUID        NOT NULL         **FK→items**                            The item whose price
                                                                                                      changed

      location_id          UUID        NOT NULL    **FK→store_locations**                      The location where GRN
                                                                                                    was recorded

       old_price       NUMERIC(15,4)   NOT NULL                                                Weighted average price
                                                                                                  before this GRN

       new_price       NUMERIC(15,4)   NOT NULL                                                 New weighted average
                                                                                                price after this GRN

   quantity_received   NUMERIC(12,3)   NOT NULL                                                 Quantity received in
                                                                                               the GRN that triggered
                                                                                                    this change

   purchase_order_id       UUID          NULL      **FK→purchase_orders**                      The PO associated with
                                                                                                 this price change

      recorded_at       TIMESTAMPTZ    NOT NULL                                   NOW()          Timestamp of price
                                                                                                change. Append-only.
  ------------------- --------------- ----------- ------------------------ ------------------- ----------------------

**3.11 Table: transfer_challans**

Purpose: Header record for stock transfer documents between locations.
Locations are any-to-any (central store CS and canteens CTN1/CTN2/CTN3),
so a Canteen Manager originates a request by creating a DRAFT challan
(from = CS, to = CTNx). Source: `V1__init_store_service.sql`,
`TransferChallan.java`.

| Column Name | Data Type | Null? | Key | Default | Description |
|---|---|---|---|---|---|
| id | BIGSERIAL | NOT NULL | PK | identity | Primary key |
| challan_number | VARCHAR(255) | NOT NULL | UQ | | Auto-generated: `CHN-YYYY-NNNN` |
| from_location_id | BIGINT | NOT NULL | FK→store_locations | | Origin location. Stock deducted on DISPATCHED. |
| to_location_id | BIGINT | NOT NULL | FK→store_locations | | Destination location. Stock credited on VERIFIED. |
| from_location_name / to_location_name | VARCHAR(255) | NOT NULL | | | Denormalized location names |
| from_location_code / to_location_code | VARCHAR(255) | NOT NULL | | | Denormalized location codes |
| status | VARCHAR(50) | NOT NULL | | DRAFT | DRAFT\|SUBMITTED\|APPROVED\|PACKING\|DISPATCHED\|IN_TRANSIT\|RECEIVED\|VERIFIED\|CLOSED\|DISPUTED\|CANCELLED |
| challan_date | DATE | NOT NULL | | | Challan creation date |
| expected_delivery_date | DATE | NULL | | | |
| request_remarks | VARCHAR(255) | NULL | | | Reason for transfer request |
| request_date | DATE | NULL | | | When request raised |
| requested_by | VARCHAR(255) | NULL | | | Who raised the request (denormalized) |
| packed_date / dispatched_date / received_date / verified_date / closed_date | DATE | NULL | | | Status-transition timestamps |
| total_value | DOUBLE PRECISION | NULL | | 0.0 | Sum of line_value (internal valuation) |
| packing_remarks | VARCHAR(255) | NULL | | | |
| number_of_packages | INTEGER | NULL | | | Boxes/bags packed |
| vehicle_number / driver_name / dispatch_remarks | VARCHAR(255) | NULL | | | Transit details |
| receipt_remarks / verification_remarks | VARCHAR(255) | NULL | | | Receiver notes |
| has_shortage | BOOLEAN | NULL | | FALSE | True if any line received < dispatched |
| shortage_remarks | VARCHAR(255) | NULL | | | |
| shortage_resolved | BOOLEAN | NULL | | FALSE | |
| shortage_resolution | VARCHAR(255) | NULL | | | |
| dispute_reason / dispute_resolved_by | VARCHAR(255) | NULL | | | Dispute handling |
| cancellation_reason | VARCHAR(255) | NULL | | | |
| created_by | VARCHAR(255) | NOT NULL | | | Who created (denormalized cross-DB ref) |
| approved_by / packed_by / dispatched_by / received_by / verified_by | VARCHAR(255) | NULL | | | Actor per transition (denormalized) |
| created_at | TIMESTAMP | NULL | | now() | |
| updated_at | TIMESTAMP | NULL | | now() | |

Constraints: application-enforced `from_location_id <> to_location_id`
(checked in `ChallanService.createChallan`).

**3.12 Table: challan_line_items**

Purpose: Individual items in a transfer challan. Carries the quantity at
each lifecycle stage — requested → approved → packed → dispatched →
received. The approver may lower `approved_quantity` below
`requested_quantity` (never above); `packed_quantity` is likewise capped
to `approved_quantity`. Source: `V1__init_store_service.sql`,
`ChallanLineItem.java`.

| Column Name | Data Type | Null? | Key | Default | Description |
|---|---|---|---|---|---|
| id | BIGSERIAL | NOT NULL | PK | identity | Primary key |
| transfer_challan_id | BIGINT | NOT NULL | FK→transfer_challans | | Parent challan. ON DELETE CASCADE. |
| item_id | BIGINT | NOT NULL | FK→items | | The transferred item |
| item_name / item_code / unit_name | VARCHAR(255) | NOT NULL | | | Denormalized item fields |
| requested_quantity | DOUBLE PRECISION | NULL | | | Quantity the requester asked for |
| approved_quantity | DOUBLE PRECISION | NOT NULL | | | Quantity approved to send. ≤ requested_quantity and ≤ available stock. Set on approve(). |
| packed_quantity | DOUBLE PRECISION | NULL | | | Quantity physically packed. ≤ approved_quantity. Set on pack(). |
| dispatched_quantity | DOUBLE PRECISION | NULL | | | Final quantity sent (packed_quantity, else approved_quantity). Stock deducted on this. |
| received_quantity | DOUBLE PRECISION | NULL | | 0.0 | Quantity received at destination. ≤ dispatched_quantity. |
| shortage_quantity | DOUBLE PRECISION | NULL | | 0.0 | dispatched_quantity − received_quantity. 0 if none. |
| shortage_reason | VARCHAR(255) | NULL | | | e.g. damaged in transit |
| average_price | DOUBLE PRECISION | NULL | | | Avg price at dispatch (internal valuation) |
| line_value | DOUBLE PRECISION | NULL | | | dispatched_quantity × average_price |
| packing_remarks / dispatch_remarks / receipt_remarks | VARCHAR(255) | NULL | | | Per-stage notes |
| created_at / updated_at | TIMESTAMP | NULL | | now() | |

Constraints: UNIQUE(transfer_challan_id, item_id) — one line per item per
challan.

**3.13 Table: ledger**

Purpose: Append-only stock movement journal. Every IN/OUT movement
creates one ledger entry. Never updated or deleted.

  ------------------ --------------- ----------- ------------------------ ------------------- ----------------------
   **Column Name**    **Data Type**   **Null?**          **Key**              **Default**        **Description**

          id              UUID        NOT NULL            **PK**           gen_random_uuid()       Primary key

       item_id            UUID        NOT NULL         **FK→items**                            The item involved in
                                                                                                   the movement

     location_id          UUID        NOT NULL    **FK→store_locations**                        The store location

    movement_type      VARCHAR(10)    NOT NULL                                                      IN or OUT

       quantity       NUMERIC(12,3)   NOT NULL                                                 Absolute quantity of
                                                                                                 movement (always
                                                                                                    positive)

    balance_after     NUMERIC(12,3)   NOT NULL                                                 Stock balance after
                                                                                                  this movement

      unit_price      NUMERIC(15,4)   NOT NULL                                  0.0000        Weighted average price
                                                                                               at time of movement

        value         NUMERIC(15,4)   NOT NULL                                  0.0000        quantity × unit_price

    reference_type     VARCHAR(30)    NOT NULL                                                   PURCHASE_ORDER,
                                                                                                TRANSFER_CHALLAN,
                                                                                                MANUAL_ADJUSTMENT

     reference_id         UUID          NULL                                                     ID of the source
                                                                                                 document (PO or
                                                                                                     challan)

   reference_number    VARCHAR(30)      NULL                                                      Human-readable
                                                                                              reference (PO number,
                                                                                                    CH number)

     recorded_by          UUID        NOT NULL                                                User ID who triggered
                                                                                                   the movement

     recorded_at       TIMESTAMPTZ    NOT NULL                                   NOW()           Timestamp of the
                                                                                               movement. Immutable.
  ------------------ --------------- ----------- ------------------------ ------------------- ----------------------

**3.14 Store DB Index Strategy**

  ----------------------- -------------------- --------------------------------
         **Table**        **Index Column(s)**           **Rationale**

         **items**            category_id      Filter by category in item list

         **items**           code (UNIQUE)     Enforce uniqueness; fast lookup
                                                           by code

         **stock**             (item_id,         Primary lookup; enforce one
                          location_id) UNIQUE      record per item-location

         **stock**            location_id       Filter stock by location (most
                                                    common query pattern)

    **purchase_orders**       supplier_id           Filter POs by supplier

    **purchase_orders**          status          Filter POs by status (SENT,
                                                         DRAFT, etc.)

    **purchase_orders**     created_at DESC         Default sort by newest

     **po_line_items**     purchase_order_id       Fetch all lines for a PO
                                                      (foreign key join)

   **transfer_challans**   source_location_id      Outgoing challan filter

   **transfer_challans**    dest_location_id       Incoming challan filter

   **transfer_challans**         status                 Status filter

        **ledger**             (item_id,         Primary ledger query pattern
                              location_id)     

        **ledger**          recorded_at DESC      Date-range ledger queries

        **ledger**            reference_id     Find all ledger entries for a PO
                                                          or challan
  ----------------------- -------------------- --------------------------------

**4. KITCHENDB --- KITCHEN SERVICE DATABASE**

**4.1 ER Diagram (Text Notation)**

+-----------------------------------------------------------------+
| kitchen_locations ──\< kitchen_transfer_routes \>──             |
| kitchen_locations                                               |
|                                                                 |
| recipe_items ──\< recipe_ingredients \>── recipes               |
|                                                                 |
| recipes ──\< production_orders                                  |
|                                                                 |
| production_orders ──\< production_logs                          |
|                                                                 |
| production_orders ──\< production_batches                       |
|                                                                 |
| production_batches ──\< batch_distributions                     |
|                                                                 |
| kitchen_locations ──\< kitchen_transfers \>── kitchen_locations |
|                                                                 |
| kitchen_transfers ──\< kitchen_transfer_lines                   |
|                                                                 |
| kitchen_ledger: recipe_item_id → recipe_items, location_id →    |
| kitchen_locations                                               |
|                                                                 |
| raw_material_stock: recipe_item_id → recipe_items, kitchen_id → |
| kitchen_locations                                               |
|                                                                 |
| semi_finished_stock: recipe_item_id → recipe_items, kitchen_id  |
| → kitchen_locations                                             |
|                                                                 |
| Tables (14 total):                                              |
|                                                                 |
| kitchen_locations, kitchen_transfer_routes, recipe_items,       |
| recipes,                                                        |
|                                                                 |
| recipe_ingredients, raw_material_stock, semi_finished_stock,    |
|                                                                 |
| production_orders, production_logs, production_batches,         |
|                                                                 |
| batch_distributions, kitchen_transfers, kitchen_transfer_lines, |
| kitchen_ledger                                                  |
+-----------------------------------------------------------------+

**4.2 Table: kitchen_locations**

  --------------------- --------------- ----------- --------- ------------------- ----------------------
     **Column Name**     **Data Type**   **Null?**   **Key**      **Default**        **Description**

           id                UUID        NOT NULL    **PK**    gen_random_uuid()       Primary key

          name           VARCHAR(200)    NOT NULL                                  Kitchen name (e.g.,
                                                                                    Central Production
                                                                                    Kitchen, Satellite
                                                                                        Kitchen B)

          code            VARCHAR(20)    NOT NULL    **UQ**                        Unique location code

   capacity_kg_per_day   NUMERIC(10,2)     NULL                                      Daily production
                                                                                      capacity in kg
                                                                                     (informational)

        is_active           BOOLEAN      NOT NULL                    TRUE             Active kitchen
                                                                                   locations only shown
                                                                                   in production order
                                                                                         creation

       created_at         TIMESTAMPTZ    NOT NULL                    NOW()        

       updated_at         TIMESTAMPTZ    NOT NULL                    NOW()        
  --------------------- --------------- ----------- --------- ------------------- ----------------------

**4.3 Table: kitchen_transfer_routes**

Purpose: Defines allowed transfer paths between kitchen locations.

  ------------------- ----------- ----------- -------------------------- ------------------- ----------------------
    **Column Name**     **Data     **Null?**           **Key**               **Default**        **Description**
                        Type**                                                               

          id             UUID      NOT NULL             **PK**            gen_random_uuid()       Primary key

   source_kitchen_id     UUID      NOT NULL    **FK→kitchen_locations**                          Source kitchen

    dest_kitchen_id      UUID      NOT NULL    **FK→kitchen_locations**                       Destination kitchen

       is_active        BOOLEAN    NOT NULL                                     TRUE           Only active routes
                                                                                               usable in transfer
                                                                                                    creation
  ------------------- ----------- ----------- -------------------------- ------------------- ----------------------

Constraints: UNIQUE(source_kitchen_id, dest_kitchen_id).
CHECK(source_kitchen_id \<\> dest_kitchen_id).

**4.4 Table: recipe_items**

Purpose: Item master for the kitchen module --- classifies all kitchen
items.

  ------------------ --------------- ----------- --------- ------------------- ----------------------
   **Column Name**    **Data Type**   **Null?**   **Key**      **Default**        **Description**

          id              UUID        NOT NULL    **PK**    gen_random_uuid()       Primary key

         name         VARCHAR(200)    NOT NULL                                       Item name

         code          VARCHAR(50)    NOT NULL    **UQ**                          Unique item code

      item_type        VARCHAR(20)    NOT NULL                                    RAW_MATERIAL \|
                                                                                  SEMI_FINISHED \|
                                                                                      FINISHED

         unit          VARCHAR(20)    NOT NULL                                   kg, litre, piece,
                                                                                   portion, batch

   shelf_life_hours      INTEGER        NULL                                    Shelf life in hours
                                                                               (for FINISHED items).
                                                                                 NULL = no expiry.

    reorder_level     NUMERIC(12,3)   NOT NULL                    0.000           Low-stock alert
                                                                                 threshold for raw
                                                                                     materials

      is_active          BOOLEAN      NOT NULL                    TRUE         

      created_at       TIMESTAMPTZ    NOT NULL                    NOW()        

      updated_at       TIMESTAMPTZ    NOT NULL                    NOW()        
  ------------------ --------------- ----------- --------- ------------------- ----------------------

**4.5 Table: recipes**

Purpose: Defines a recipe that produces one output item.

  -------------------------- --------------- ----------- --------------------- ------------------- ----------------------
       **Column Name**        **Data Type**   **Null?**         **Key**            **Default**        **Description**

              id                  UUID        NOT NULL          **PK**          gen_random_uuid()       Primary key

             name             VARCHAR(200)    NOT NULL                                               Recipe name (e.g.,
                                                                                                     \'Chapati Dough\',
                                                                                                        \'Dal Fry\')

        output_item_id            UUID        NOT NULL    **FK→recipe_items**                       The item produced by
                                                                                                        this recipe
                                                                                                     (SEMI_FINISHED or
                                                                                                         FINISHED)

          batch_size          NUMERIC(12,3)   NOT NULL                                               Standard quantity
                                                                                                     produced per batch

          batch_unit           VARCHAR(20)    NOT NULL                                               Unit of the batch
                                                                                                           output

   preparation_time_minutes      INTEGER        NULL                                                Expected preparation
                                                                                                      time in minutes

         instructions             TEXT          NULL                                                    Preparation
                                                                                                     instructions / SOP

   estimated_cost_per_batch   NUMERIC(15,4)   NOT NULL                               0.0000        Estimated cost (sum of
                                                                                                     ingredient costs).
                                                                                                      Auto-calculated.

          is_active              BOOLEAN      NOT NULL                                TRUE          Inactive recipes not
                                                                                                        available in
                                                                                                      production order
                                                                                                          creation

          created_at           TIMESTAMPTZ    NOT NULL                                NOW()        

          updated_at           TIMESTAMPTZ    NOT NULL                                NOW()        
  -------------------------- --------------- ----------- --------------------- ------------------- ----------------------

**4.6 Table: recipe_ingredients**

Purpose: Ingredient lines for each recipe.

  -------------------- --------------- ----------- --------------------- ------------------- --------------------------
    **Column Name**     **Data Type**   **Null?**         **Key**            **Default**          **Description**

           id               UUID        NOT NULL          **PK**          gen_random_uuid()         Primary key

       recipe_id            UUID        NOT NULL      **FK→recipes**                          Parent recipe. ON DELETE
                                                                                                      CASCADE.

   ingredient_item_id       UUID        NOT NULL    **FK→recipe_items**                         The ingredient item
                                                                                                  (RAW_MATERIAL or
                                                                                                   SEMI_FINISHED)

   quantity_per_batch   NUMERIC(12,4)   NOT NULL                                              Raw quantity needed per
                                                                                               standard batch (before
                                                                                                      wastage)

   wastage_factor_pct   NUMERIC(5,2)    NOT NULL                                0.00             Wastage percentage
                                                                                             (0.00--100.00). Effective
                                                                                                  qty = qty × (1 +
                                                                                                    wastage/100)

   effective_quantity   NUMERIC(12,4)   NOT NULL                                             quantity_per_batch × (1 +
                                                                                              wastage_factor_pct/100).
                                                                                                    Calculated.

          unit           VARCHAR(20)    NOT NULL                                              Unit of measurement for
                                                                                                   the ingredient
  -------------------- --------------- ----------- --------------------- ------------------- --------------------------

Constraints: UNIQUE(recipe_id, ingredient_item_id).
CHECK(wastage_factor_pct BETWEEN 0 AND 100).

**4.7 Table: production_orders**

Purpose: Header for a kitchen production run based on a recipe.

  ----------------- --------------- ----------- -------------------------- ------------------- ----------------------
   **Column Name**   **Data Type**   **Null?**           **Key**               **Default**        **Description**

         id              UUID        NOT NULL             **PK**            gen_random_uuid()       Primary key

    order_number      VARCHAR(30)    NOT NULL             **UQ**                                  Auto-generated:
                                                                                                  PO-K-YYYY-NNNNN

     kitchen_id          UUID        NOT NULL    **FK→kitchen_locations**                        Executing kitchen

      recipe_id          UUID        NOT NULL         **FK→recipes**                           Recipe to be produced

   target_quantity   NUMERIC(12,3)   NOT NULL                                                      Planned output
                                                                                                quantity (in recipe
                                                                                                    batch units)

    actual_yield     NUMERIC(12,3)     NULL                                                        Actual output
                                                                                                  quantity. Set on
                                                                                                    completion.

       status         VARCHAR(20)    NOT NULL                                    PENDING       PENDING \| IN_PROGRESS
                                                                                               \| COMPLETED \| FAILED
                                                                                                    \| CANCELLED

    planned_start     TIMESTAMPTZ      NULL                                                        Planned start
                                                                                                     date/time

    actual_start      TIMESTAMPTZ      NULL                                                    Actual start time. Set
                                                                                                 when IN_PROGRESS.

     actual_end       TIMESTAMPTZ      NULL                                                     Actual end time. Set
                                                                                                 when COMPLETED or
                                                                                                      FAILED.

        notes            TEXT          NULL                                                       Production notes

     created_by          UUID        NOT NULL                                                   User who created the
                                                                                                  order (cross-DB
                                                                                                     reference)

     created_at       TIMESTAMPTZ    NOT NULL                                     NOW()        

     updated_at       TIMESTAMPTZ    NOT NULL                                     NOW()        
  ----------------- --------------- ----------- -------------------------- ------------------- ----------------------

**4.8 Table: production_logs**

Purpose: Detailed ingredient consumption log per production order.

  --------------------- --------------- ----------- -------------------------- ------------------- ----------------------
     **Column Name**     **Data Type**   **Null?**           **Key**               **Default**        **Description**

           id                UUID        NOT NULL             **PK**            gen_random_uuid()       Primary key

   production_order_id       UUID        NOT NULL    **FK→production_orders**                        Parent production
                                                                                                           order

   ingredient_item_id        UUID        NOT NULL      **FK→recipe_items**                             The ingredient
                                                                                                          consumed

    required_quantity    NUMERIC(12,4)   NOT NULL                                                  Quantity required per
                                                                                                     recipe (effective
                                                                                                         quantity)

     actual_consumed     NUMERIC(12,4)   NOT NULL                                    0.0000           Actual quantity
                                                                                                      consumed during
                                                                                                         production

         wastage         NUMERIC(12,4)   NOT NULL                                    0.0000           Recorded wastage
                                                                                                          quantity

        logged_at         TIMESTAMPTZ    NOT NULL                                     NOW()         When this log entry
                                                                                                        was recorded
  --------------------- --------------- ----------- -------------------------- ------------------- ----------------------

**4.9 Table: batch_distributions**

Purpose: Records how a completed production batch is distributed to
canteen locations.

  --------------------- --------------- ----------- -------------------------- ------------------- ----------------------
     **Column Name**     **Data Type**   **Null?**           **Key**               **Default**        **Description**

           id                UUID        NOT NULL             **PK**            gen_random_uuid()       Primary key

   production_order_id       UUID        NOT NULL    **FK→production_orders**                          The completed
                                                                                                      production order

    destination_type      VARCHAR(20)    NOT NULL                                                    CANTEEN or KITCHEN
                                                                                                       (self-retain)

     destination_id          UUID        NOT NULL                                                        ID of the
                                                                                                    canteen_location or
                                                                                                      kitchen_location

        quantity         NUMERIC(12,3)   NOT NULL                                                   Quantity distributed
                                                                                                    to this destination

     distributed_at       TIMESTAMPTZ    NOT NULL                                     NOW()        Distribution timestamp
  --------------------- --------------- ----------- -------------------------- ------------------- ----------------------

Constraints: SUM(quantity) for a production_order_id must equal
actual_yield (enforced at application level).

**4.10 Tables: raw_material_stock & semi_finished_stock**

Purpose: Current stock levels for raw materials and semi-finished goods
at each kitchen location. Structure is identical.

  ------------------- --------------- ----------- -------------------------- ------------------- ----------------------
    **Column Name**    **Data Type**   **Null?**           **Key**               **Default**        **Description**

          id               UUID        NOT NULL             **PK**            gen_random_uuid()       Primary key

    recipe_item_id         UUID        NOT NULL      **FK→recipe_items**                                The item

      kitchen_id           UUID        NOT NULL    **FK→kitchen_locations**                       The kitchen location

       quantity        NUMERIC(15,3)   NOT NULL                                     0.000            Current stock
                                                                                                       quantity.
                                                                                                 CHECK(quantity \>= 0).

   reserved_quantity   NUMERIC(15,3)   NOT NULL                                     0.000             Committed to
                                                                                                 in-progress production
                                                                                                         orders

     last_updated       TIMESTAMPTZ    NOT NULL                                     NOW()            Last movement
                                                                                                       timestamp
  ------------------- --------------- ----------- -------------------------- ------------------- ----------------------

Constraints: UNIQUE(recipe_item_id, kitchen_id) on both tables.

**4.11 Table: kitchen_ledger**

Purpose: Append-only journal of all kitchen stock movements.

  ---------------- --------------- ----------- -------------------------- ------------------- ----------------------
  **Column Name**   **Data Type**   **Null?**           **Key**               **Default**        **Description**

         id             UUID        NOT NULL             **PK**            gen_random_uuid()       Primary key

   recipe_item_id       UUID        NOT NULL      **FK→recipe_items**                                The item

     kitchen_id         UUID        NOT NULL    **FK→kitchen_locations**                       The kitchen location

   movement_type     VARCHAR(20)    NOT NULL                                                       IN \| OUT \|
                                                                                                 PRODUCTION_IN \|
                                                                                                PRODUCTION_OUT \|
                                                                                                  TRANSFER_IN \|
                                                                                                   TRANSFER_OUT

      quantity      NUMERIC(12,3)   NOT NULL                                                    Absolute movement
                                                                                                 quantity (always
                                                                                                    positive)

   balance_after    NUMERIC(12,3)   NOT NULL                                                   Stock balance after
                                                                                                  this movement

   reference_type    VARCHAR(30)    NOT NULL                                                   PRODUCTION_ORDER \|
                                                                                               KITCHEN_TRANSFER \|
                                                                                                BATCH_DISTRIBUTION

    reference_id        UUID          NULL                                                    ID of source document

    recorded_at      TIMESTAMPTZ    NOT NULL                                     NOW()         Immutable timestamp
  ---------------- --------------- ----------- -------------------------- ------------------- ----------------------

**5. CANTEENDB --- CANTEEN SERVICE DATABASE**

**5.1 ER Diagram (Text Notation)**

+-----------------------------------------------------------------+
| canteen_locations ──\< canteen_transfer_routes \>──             |
| canteen_locations                                               |
|                                                                 |
| menu_items ──\< menu_ingredients \>── recipe_items(kitchendb    |
| cross-ref)                                                      |
|                                                                 |
| menu_items ──\< preparation_orders                              |
|                                                                 |
| preparation_orders ──\< preparation_logs                        |
|                                                                 |
| canteen_locations ──\< finished_goods_stock                     |
|                                                                 |
| finished_goods_stock: menu_item_id → menu_items                 |
|                                                                 |
| consumption_records: menu_item_id, canteen_id                   |
|                                                                 |
| wastage_records: menu_item_id, canteen_id                       |
|                                                                 |
| daily_reports ──\< daily_report_lines                           |
|                                                                 |
| canteen_transfers ──\< canteen_transfer_lines                   |
|                                                                 |
| canteen_ledger: item_id, canteen_id                             |
|                                                                 |
| Tables (16 total):                                              |
|                                                                 |
| canteen_locations, canteen_transfer_routes, menu_items,         |
|                                                                 |
| menu_ingredients, canteen_raw_material_stock,                   |
| canteen_semi_finished_stock,                                    |
|                                                                 |
| finished_goods_stock, preparation_orders, preparation_logs,     |
|                                                                 |
| consumption_records, wastage_records, daily_reports,            |
| daily_report_lines,                                             |
|                                                                 |
| canteen_transfers, canteen_transfer_lines, canteen_ledger       |
+-----------------------------------------------------------------+

**5.2 Table: canteen_locations**

  ------------------ -------------- ----------- --------- ------------------- ----------------------
   **Column Name**   **Data Type**   **Null?**   **Key**      **Default**        **Description**

          id              UUID       NOT NULL    **PK**    gen_random_uuid()       Primary key

         name         VARCHAR(200)   NOT NULL                                  Canteen outlet name
                                                                                  (e.g., Block A
                                                                                 Canteen, Faculty
                                                                                     Dining)

         code         VARCHAR(20)    NOT NULL    **UQ**                        Unique canteen code

   seating_capacity     INTEGER        NULL                                      Number of seats
                                                                                 (informational)

      is_active         BOOLEAN      NOT NULL                    TRUE         

      created_at      TIMESTAMPTZ    NOT NULL                    NOW()        

      updated_at      TIMESTAMPTZ    NOT NULL                    NOW()        
  ------------------ -------------- ----------- --------- ------------------- ----------------------

**5.3 Table: menu_items**

Purpose: Canteen menu item master. Links canteen menu to kitchen recipe
output.

  ------------------------- --------------- ----------- --------- ------------------- ----------------------
       **Column Name**       **Data Type**   **Null?**   **Key**      **Default**        **Description**

             id                  UUID        NOT NULL    **PK**    gen_random_uuid()       Primary key

            name             VARCHAR(200)    NOT NULL                                 Menu item name (e.g.,
                                                                                        Chapati, Dal Fry)

          category           VARCHAR(100)      NULL                                       Menu category
                                                                                        (Breakfast, Lunch,
                                                                                         Snacks, Dinner)

    linked_recipe_item_id        UUID        NOT NULL                                   ID of the kitchen
                                                                                      recipe_item (cross-DB
                                                                                        ref, denormalized)

   linked_recipe_item_name   VARCHAR(200)    NOT NULL                                  Denormalized name to
                                                                                       avoid cross-DB joins

        selling_price        NUMERIC(10,2)     NULL                                   Selling price per unit
                                                                                        (informational in
                                                                                             Phase 1)

            unit              VARCHAR(20)    NOT NULL                                    Unit of serving
                                                                                       (piece, bowl, plate,
                                                                                               kg)

          is_active             BOOLEAN      NOT NULL                    TRUE         

         created_at           TIMESTAMPTZ    NOT NULL                    NOW()        

         updated_at           TIMESTAMPTZ    NOT NULL                    NOW()        
  ------------------------- --------------- ----------- --------- ------------------- ----------------------

**5.4 Table: finished_goods_stock**

Purpose: Tracks real-time finished goods inventory at each canteen
outlet.

  ---------------- --------------- ----------- -------------------------- ------------------- ----------------------
  **Column Name**   **Data Type**   **Null?**           **Key**               **Default**        **Description**

         id             UUID        NOT NULL             **PK**            gen_random_uuid()       Primary key

    menu_item_id        UUID        NOT NULL       **FK→menu_items**                          The finished menu item

     canteen_id         UUID        NOT NULL    **FK→canteen_locations**                        The canteen outlet

      quantity      NUMERIC(12,3)   NOT NULL                                     0.000          Current available
                                                                                                    quantity.
                                                                                              CHECK(quantity \>= 0).

   produced_today   NUMERIC(12,3)   NOT NULL                                     0.000          Quantity produced
                                                                                                today (preparation
                                                                                                orders). Resets at
                                                                                                    midnight.

   consumed_today   NUMERIC(12,3)   NOT NULL                                     0.000          Quantity consumed
                                                                                                 today. Resets at
                                                                                                    midnight.

    expiry_time      TIMESTAMPTZ      NULL                                                     Shelf life expiry of
                                                                                              current batch. Null if
                                                                                                  no shelf life.

    last_updated     TIMESTAMPTZ    NOT NULL                                     NOW()        
  ---------------- --------------- ----------- -------------------------- ------------------- ----------------------

Constraints: UNIQUE(menu_item_id, canteen_id).

**5.5 Table: preparation_orders**

Purpose: Canteen-level preparation orders for menu items.

  ----------------- --------------- ----------- -------------------------- ------------------- ----------------------
   **Column Name**   **Data Type**   **Null?**           **Key**               **Default**        **Description**

         id              UUID        NOT NULL             **PK**            gen_random_uuid()       Primary key

    order_number      VARCHAR(30)    NOT NULL             **UQ**                                  Auto-generated:
                                                                                                  PO-C-YYYY-NNNNN

     canteen_id          UUID        NOT NULL    **FK→canteen_locations**                        Executing canteen

    menu_item_id         UUID        NOT NULL       **FK→menu_items**                             Menu item to be
                                                                                                      prepared

   target_quantity   NUMERIC(12,3)   NOT NULL                                                      Planned output
                                                                                                      quantity

    actual_yield     NUMERIC(12,3)     NULL                                                       Actual output on
                                                                                                     completion

       status         VARCHAR(20)    NOT NULL                                    PENDING       PENDING \| IN_PROGRESS
                                                                                                  \| COMPLETED \|
                                                                                                     CANCELLED

    planned_time      TIMESTAMPTZ      NULL                                                     Planned preparation
                                                                                                        time

    actual_start      TIMESTAMPTZ      NULL                                                    

     actual_end       TIMESTAMPTZ      NULL                                                    

        notes            TEXT          NULL                                                    

     created_by          UUID        NOT NULL                                                   Canteen manager user
                                                                                                         ID

     created_at       TIMESTAMPTZ    NOT NULL                                     NOW()        

     updated_at       TIMESTAMPTZ    NOT NULL                                     NOW()        
  ----------------- --------------- ----------- -------------------------- ------------------- ----------------------

**5.6 Table: consumption_records**

Purpose: Records of finished goods consumed at the canteen counter.

  -------------- --------------- ----------- -------------------------- ------------------- ----------------------
     **Column     **Data Type**   **Null?**           **Key**               **Default**        **Description**
      Name**                                                                                

        id            UUID        NOT NULL             **PK**            gen_random_uuid()       Primary key

    canteen_id        UUID        NOT NULL    **FK→canteen_locations**                        The canteen outlet

   menu_item_id       UUID        NOT NULL       **FK→menu_items**                            Consumed menu item

     quantity     NUMERIC(12,3)   NOT NULL                                                    Quantity consumed.
                                                                                            CHECK(quantity \> 0).

   consumed_at     TIMESTAMPTZ    NOT NULL                                     NOW()         Time of consumption
                                                                                                  recording

      shift        VARCHAR(20)      NULL                                                    BREAKFAST \| LUNCH \|
                                                                                               SNACKS \| DINNER
                                                                                                  (optional)

   recorded_by        UUID        NOT NULL                                                  User who recorded this
                                                                                                    entry
  -------------- --------------- ----------- -------------------------- ------------------- ----------------------

**5.7 Table: wastage_records**

Purpose: Records of food wastage at the canteen for daily reporting and
trend analysis.

  -------------- --------------- ----------- -------------------------- ------------------- ----------------------
     **Column     **Data Type**   **Null?**           **Key**               **Default**        **Description**
      Name**                                                                                

        id            UUID        NOT NULL             **PK**            gen_random_uuid()       Primary key

    canteen_id        UUID        NOT NULL    **FK→canteen_locations**                        The canteen outlet

   menu_item_id       UUID        NOT NULL       **FK→menu_items**                             Wasted menu item

     quantity     NUMERIC(12,3)   NOT NULL                                                     Quantity wasted.
                                                                                            CHECK(quantity \> 0).

   reason_code     VARCHAR(50)    NOT NULL                                                     OVER_PREPARED \|
                                                                                                  EXPIRED \|
                                                                                               QUALITY_ISSUE \|
                                                                                              SPILLAGE \| OTHER

      notes           TEXT          NULL                                                     Additional notes on
                                                                                                wastage reason

    wasted_at      TIMESTAMPTZ    NOT NULL                                     NOW()           Time of wastage
                                                                                                  recording

   recorded_by        UUID        NOT NULL                                                  User who recorded this
                                                                                                    entry
  -------------- --------------- ----------- -------------------------- ------------------- ----------------------

**5.8 Table: daily_reports**

Purpose: Daily operational report per canteen per date. Unique per
canteen per day.

  ------------------ ------------- ----------- -------------------------- ------------------- ----------------------
   **Column Name**   **Data Type**  **Null?**           **Key**               **Default**        **Description**

          id             UUID       NOT NULL             **PK**            gen_random_uuid()       Primary key

      canteen_id         UUID       NOT NULL    **FK→canteen_locations**                        The canteen outlet

     report_date         DATE       NOT NULL                                                   The calendar date of
                                                                                                    the report

        status        VARCHAR(20)   NOT NULL                                     DRAFT        DRAFT \| SUBMITTED \|
                                                                                               APPROVED \| REJECTED

       remarks           TEXT         NULL                                                      Manager\'s remarks
                                                                                                 (editable before
                                                                                                     submit)

     submitted_by        UUID         NULL                                                    User who submitted the
                                                                                                      report

     submitted_at     TIMESTAMPTZ     NULL                                                     Submission timestamp

     approved_by         UUID         NULL                                                      Admin who approved
                                                                                                  (cross-DB user
                                                                                                    reference)

     approved_at      TIMESTAMPTZ     NULL                                                      Approval timestamp

   rejection_reason      TEXT         NULL                                                    Admin rejection reason
                                                                                                  (if REJECTED)

      created_at      TIMESTAMPTZ   NOT NULL                                     NOW()        

      updated_at      TIMESTAMPTZ   NOT NULL                                     NOW()        
  ------------------ ------------- ----------- -------------------------- ------------------- ----------------------

Constraints: UNIQUE(canteen_id, report_date) --- enforces one report per
canteen per day.

**5.9 Table: daily_report_lines**

Purpose: Line-item breakdown per menu item in a daily report.

  ----------------------- --------------- ----------- ---------------------- ------------------- ----------------------
      **Column Name**      **Data Type**   **Null?**         **Key**             **Default**        **Description**

            id                 UUID        NOT NULL           **PK**          gen_random_uuid()       Primary key

      daily_report_id          UUID        NOT NULL    **FK→daily_reports**                       Parent daily report.
                                                                                                   ON DELETE CASCADE.

       menu_item_id            UUID        NOT NULL     **FK→menu_items**                        The menu item for this
                                                                                                          line

       opening_stock       NUMERIC(12,3)   NOT NULL                                 0.000          Closing stock from
                                                                                                 previous day\'s report

   received_from_kitchen   NUMERIC(12,3)   NOT NULL                                 0.000          Total received via
                                                                                                   canteen transfers
                                                                                                         today

      prepared_today       NUMERIC(12,3)   NOT NULL                                 0.000           Total yield from
                                                                                                   preparation orders
                                                                                                         today

      consumed_today       NUMERIC(12,3)   NOT NULL                                 0.000          Total consumption
                                                                                                     records today

       wasted_today        NUMERIC(12,3)   NOT NULL                                 0.000        Total wastage records
                                                                                                         today

       closing_stock       NUMERIC(12,3)   NOT NULL                                 0.000         Opening + Received +
                                                                                                 Prepared - Consumed -
                                                                                                         Wasted

          remarks              TEXT          NULL                                                   Per-line remarks
  ----------------------- --------------- ----------- ---------------------- ------------------- ----------------------

**6. MONGODB DATABASES**

**6.1 notificationdb --- Notification Service**

The notification-service uses MongoDB to persist email notification
logs. All records are persisted asynchronously after email dispatch.

**Collection: notifications**

+-----------------------------------------------------------------+
| {                                                               |
|                                                                 |
| \_id: ObjectId, // MongoDB auto-generated                       |
|                                                                 |
| eventType: String, // otp-generated \| stock-low \| po-sent \|  |
| po-received \|                                                  |
|                                                                 |
| // challan-dispatched \| challan-received                       |
|                                                                 |
| kafkaTopic: String, // Source Kafka topic                       |
|                                                                 |
| recipient: String, // Email address of recipient                |
|                                                                 |
| subject: String, // Email subject line                          |
|                                                                 |
| body: String, // Email body (HTML or plain text)                |
|                                                                 |
| status: String, // SENT \| FAILED \| PENDING                    |
|                                                                 |
| retryCount: Number, // Number of delivery retries (default 0)   |
|                                                                 |
| errorMessage: String, // Error details if status = FAILED       |
|                                                                 |
| correlationId: String, // X-Correlation-ID from originating     |
| request                                                         |
|                                                                 |
| referenceId: String, // ID of the business entity (PO ID, User  |
| ID, etc.)                                                       |
|                                                                 |
| sentAt: ISODate, // Timestamp of successful send                |
|                                                                 |
| createdAt: ISODate, // Record creation (NOW on insert)          |
|                                                                 |
| updatedAt: ISODate // Last status update                        |
|                                                                 |
| }                                                               |
+-----------------------------------------------------------------+

  ---------------- -------------------------------------------------
     **Index**                        **Purpose**

    eventType_1    Filter notifications by event type for reporting

    recipient_1     Find all notifications sent to a specific email

      status_1            Find failed notifications for retry

   createdAt\_-1         Latest-first listing of notifications
  ---------------- -------------------------------------------------

**6.2 auditdb --- Audit Service**

The audit-service consumes business events from all services and
persists immutable audit log records in MongoDB. A MongoDB TTL index
automatically deletes records older than 90 days.

**Collection: audit_logs**

+-----------------------------------------------------------------+
| {                                                               |
|                                                                 |
| \_id: ObjectId, // MongoDB auto-generated                       |
|                                                                 |
| userId: String, // UUID of the user who performed the action    |
|                                                                 |
| userName: String, // Denormalized user name (first + last)      |
|                                                                 |
| userRole: String, // Role at time of action                     |
|                                                                 |
| action: String, // LOGIN \| LOGOUT \| CREATE \| UPDATE \|       |
| DELETE \| STATUS_CHANGE \|                                      |
|                                                                 |
| // ROLE_CHANGE \| PO_SENT \| GRN_RECORDED \| CHALLAN_DISPATCHED |
| \|                                                              |
|                                                                 |
| // PRODUCTION_COMPLETED \| DAILY_REPORT_SUBMITTED \| \...       |
|                                                                 |
| entityType: String, // USER \| PURCHASE_ORDER \|                |
| TRANSFER_CHALLAN \|                                             |
|                                                                 |
| // PRODUCTION_ORDER \| DAILY_REPORT \| \...                     |
|                                                                 |
| entityId: String, // UUID of the affected entity                |
|                                                                 |
| entityRef: String, // Human-readable reference (PO-2024-001,    |
| CH-2024-042)                                                    |
|                                                                 |
| description: String, // Human-readable description of the       |
| action                                                          |
|                                                                 |
| oldValues: Object, // Previous state (for UPDATE actions). Null |
| for CREATE.                                                     |
|                                                                 |
| newValues: Object, // New state (for CREATE/UPDATE actions).    |
|                                                                 |
| ipAddress: String, // Client IP address                         |
|                                                                 |
| correlationId: String, // X-Correlation-ID for request chain    |
| tracing                                                         |
|                                                                 |
| service: String, // Originating microservice name               |
|                                                                 |
| kafkaTopic: String, // Kafka topic that delivered this event    |
|                                                                 |
| createdAt: ISODate, // IMPORTANT: TTL index on this field ---   |
| 90-day auto-purge                                               |
|                                                                 |
| }                                                               |
+-----------------------------------------------------------------+

  ------------------------- ---------------------- ---------------------------------
          **Index**                **Type**                   **Purpose**

         createdAt_1                 TTL            90-day auto-purge of old audit
                             (expireAfterSeconds:               records
                                   7776000)        

          userId_1                 Standard            Filter audit log by user

          action_1                 Standard              Filter by action type

   entityType_1_entityId_1         Compound           Find all audit events for a
                                                            specific entity

       correlationId_1             Standard          Trace all events in a single
                                                             request chain

        createdAt\_-1              Standard         Latest-first audit log display
  ------------------------- ---------------------- ---------------------------------

**7. GLOBAL DATABASE STRATEGIES**

**7.1 Migration Strategy (Flyway)**

  ------------------------- -------------------------------------------------
          **Rule**                          **Specification**

    **Migration Naming**        V{version}\_\_{description}.sql --- e.g.,
                                      V1\_\_init_user_service.sql,
                                   V3\_\_add_category_description.sql

       **Versioning**       Sequential integers (V1, V2, V3\...). No gaps, no
                             duplicates. Never modify an applied migration.

    **Rollback Strategy**      PostgreSQL does not support DDL rollback in
                            Flyway. Rollback via a new V{n+1} migration that
                                          reverses the change.

   **baseline-on-migrate**   Set to TRUE only for the first deployment to an
                              existing database. Must be set to FALSE after
                                               first run.

  **Repeatable Migrations**  R\_\_ prefix for views, stored procedures, and
                                    seed data that can be reapplied.

        **Test Data**       Test/seed data is in separate R\_\_seed_data.sql
                             files. Never mix DDL and test data in versioned
                                               migrations.

    **CI/CD Integration**   Flyway validate runs before each deployment. Any
                            checksum mismatch fails the deployment pipeline.
  ------------------------- -------------------------------------------------

**7.2 Partitioning Strategy**

  -------------------- -------------------------------------------------
       **Table**                   **Partitioning Strategy**

  **ledger (storedb)** RANGE partitioning on recorded_at by month. e.g.,
                       ledger_2026_06, ledger_2026_07. Recommended when
                            ledger exceeds 500,000 rows/month. Not
                                    implemented in Phase 1.

   **kitchen_ledger**   Same RANGE partitioning by month. Future phase
                        when kitchen_ledger exceeds 200,000 rows/month.

   **canteen_ledger**          Same RANGE partitioning by month.

      **audit_logs      Handled by TTL index (90-day auto-deletion). No
      (MongoDB)**                 manual partitioning needed.

    **notifications       TTL index on createdAt (30-day retention).
      (MongoDB)**                   Automatically managed.

    **Other tables**      No partitioning in Phase 1. Row counts are
                         expected to be manageable with indexes alone.
  -------------------- -------------------------------------------------

**7.3 Cross-Database Reference Strategy**

The CMS microservices follow database-per-service isolation.
Cross-service data references (e.g., created_by user ID in storedb) are
handled as follows:

- User IDs from userdb are stored as UUID columns in other databases
  (storedb, kitchendb, canteendb). These are not enforced by database
  foreign keys (cross-DB FK not possible).

- Application-level validation ensures the user ID exists before
  persisting. User existence is verified via JWT authentication (user
  must be authenticated to perform the action).

- Denormalized display fields (e.g., user name, recipe item name) are
  stored alongside IDs to avoid cross-service API calls on read queries.

- Kitchen recipe item references in canteendb (linked_recipe_item_id)
  are cross-DB references stored with denormalized name for read
  performance.

**7.4 Backup and Recovery Strategy**

  ------------------ -------------------------------------------------
     **Database**                   **Backup Strategy**

  **PostgreSQL (all   pg_dump full backup every 4 hours. Transaction
        DBs)**        log (WAL) streaming for point-in-time recovery.
                               Backups retained for 30 days.

      **MongoDB      mongodump full backup every 6 hours. Oplog backup
   (notificationdb,  for point-in-time recovery. Backups retained for
      auditdb)**                         30 days.

      **Redis**       RDB snapshot every 15 minutes. AOF (append-only
                       file) for near-zero data loss. Redis data is
                        ephemeral (JWT blacklist, OTPs) --- loss is
                                acceptable after 5 minutes.

   **RPO (Recovery   Maximum 4 hours data loss for PostgreSQL. Maximum
  Point Objective)**               15 minutes for Redis.

   **RTO (Recovery       Maximum 2 hours for full system restore.
  Time Objective)**  
  ------------------ -------------------------------------------------

**7.5 Connection Pool Configuration**

+-----------------------------------------------------------------+
| \# HikariCP settings (Spring Boot default, per service)         |
|                                                                 |
| spring.datasource.hikari.maximum-pool-size=10                   |
|                                                                 |
| spring.datasource.hikari.minimum-idle=2                         |
|                                                                 |
| spring.datasource.hikari.connection-timeout=30000 \# 30 seconds |
|                                                                 |
| spring.datasource.hikari.idle-timeout=600000 \# 10 minutes      |
|                                                                 |
| spring.datasource.hikari.max-lifetime=1800000 \# 30 minutes     |
|                                                                 |
| spring.datasource.hikari.leak-detection-threshold=60000 \# 60   |
| seconds                                                         |
|                                                                 |
| \# MongoDB connection pool (Spring Data MongoDB)                |
|                                                                 |
| spring.data.mongodb.uri:                                        |
| mongodb://user:pass@host:27017/db?maxPoolSize=20                |
|                                                                 |
| \# Total DB connections per service = max-pool-size × instances |
|                                                                 |
| \# With 10 services × 10 connections = 100 max PG connections   |
| in dev                                                          |
|                                                                 |
| \# Production: use PgBouncer connection pooler                  |
+-----------------------------------------------------------------+

  ---------------- ---------------- ---------------- ----------------
  **Prepared By**  **Reviewed By**  **Approved By**      **Date**

    CMS DB Team        Solution     Project Sponsor     June 2026
                      Architect                      
  ---------------- ---------------- ---------------- ----------------
