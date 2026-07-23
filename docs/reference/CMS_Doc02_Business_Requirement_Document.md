**CANTEEN MANAGEMENT SYSTEM**

**BUSINESS REQUIREMENT DOCUMENT**

Version 1.0 \| June 2026 \| Confidential

**Document Control**

  ----------------- -----------------------------------
  **Project**       Canteen Management System (CMS)

  **Document**      Business Requirement Document (BRD)

  **Version**       1.0

  **Author**        CMS Business Analysis Team

  **Status**        Under Review

  **Audience**      Stakeholders, BA Team, Development
                    Team, QA Team

  **Reference**     CMS_01_Project_Vision_Document v1.2
  ----------------- -----------------------------------

**Table of Contents**

**1. Business Goals**

The CMS platform addresses the following strategic business goals
aligned with the organisation\'s 10-year operational efficiency and
digital transformation vision.

  -------- -------------------------- -------------- ----------------- --------------
  **ID**   **Business Goal**          **Priority**   **Success         **Timeline**
                                                     Measure**         

  BG-001   Eliminate paper-based      Critical       100% digital      6 months
           operations across all                     transaction rate  
           canteen facilities                                          

  BG-002   Provide real-time          Critical       Stock accuracy    3 months
           visibility into inventory                 \>98%             
           across all locations                                        

  BG-003   Reduce food wastage        High           Wastage reduced   12 months
           through data-driven                       to \<5% of        
           tracking and reporting                    production        

  BG-004   Automate procurement cycle Critical       PO-to-payment     6 months
           from stock alert to                       cycle \<5 days    
           supplier payment                                            

  BG-005   Enforce financial controls Critical       Zero duplicate    6 months
           via bill verification and                 payments, 100%    
           payment approval                          bill-PO-GRN       
                                                     matching          

  BG-006   Standardise production     High           All production    6 months
           through recipe-based                      linked to recipes 
           planning                                  with ingredient   
                                                     tracking          

  BG-007   Enable role-based access   High           6 roles with      3 months
           ensuring separation of                    granular          
           duties                                    screen-level      
                                                     permissions       

  BG-008   Maintain complete audit    High           Every transaction 3 months
           trail for regulatory                      logged with user, 
           compliance                                timestamp,        
                                                     correlation ID    

  BG-009   Build a scalable platform  Medium         Architecture      Ongoing
           supporting 10-year growth                 supports 100+     
                                                     locations without 
                                                     rewrite           

  BG-010   Reduce operational costs   High           15-20% reduction  12 months
           through automation and                    in procurement    
           visibility                                costs within 12   
                                                     months            
  -------- -------------------------- -------------- ----------------- --------------

**2. Stakeholder Requirements**

**2.1 Organisation Management**

  -------- ------------------------------------------------- --------------
  **ID**   **Requirement**                                   **Priority**

  SR-001   Dashboard showing real-time KPIs: total users,    Critical
           service health, pending approvals, stock alerts   

  SR-002   Ability to view operations across all canteens,   High
           kitchens, and store from one screen               

  SR-003   Monthly reports on wastage, consumption patterns, High
           and procurement costs                             

  SR-004   Complete audit trail accessible for internal and  Critical
           external auditors                                 

  SR-005   Payment aging reports showing overdue supplier    High
           payments                                          
  -------- ------------------------------------------------- --------------

**2.2 Central Store Manager**

  -------- ------------------------------------------------- --------------
  **ID**   **Requirement**                                   **Priority**

  SR-006   Dashboard showing low stock alerts, open POs,     Critical
           pending challans, today\'s stock received         

  SR-007   Create and manage Purchase Orders with line       Critical
           items, supplier selection, and auto-pricing       

  SR-008   Record Goods Receipt Notes (GRN) with quantity    Critical
           verification against PO                           

  SR-009   Manage Transfer Challans: approve requests, pack  Critical
           items, dispatch, track delivery                   

  SR-010   View stock levels per item per location in real   Critical
           time                                              

  SR-011   View stock ledger with full transaction history   High
           per item                                          

  SR-012   Manage Item Master: add items, set reorder        High
           levels, categorise, set units                     

  SR-013   Manage Supplier Master: add suppliers, track      High
           performance, view price history                   

  SR-014   Receive alerts when stock falls below reorder     High
           level                                             

  SR-040   View days-of-stock indicator per item (days       Critical
           current stock will last, based on 7-day rolling   
           average consumption)                              

  SR-041   View Day Book: daily item-wise stock movement     Critical
           register with Receipt, Return, Transfer (by       
           department), Production Consumption/Receipt,      
           Wastage, and Closing                              

  SR-042   Create Store Production Orders combining raw      Critical
           items (e.g. Saunf, Cardamom) into semi-finished   
           items (e.g. Tea Masala), consuming raw stock and  
           producing semi-finished stock                     

  SR-043   Transfer semi-finished Store-produced items to    High
           Canteen/Langar/Pusa departments same as other     
           items                                             

  SR-044   View consolidated stock (raw stock in hand +      High
           locked quantity in untransferred semi-finished    
           production) via toggle on Stock View              
  -------- ------------------------------------------------- --------------

**2.3 Kitchen Manager**

  -------- ------------------------------------------------- --------------
  **ID**   **Requirement**                                   **Priority**

  SR-015   Dashboard showing production orders, raw material Critical
           stock, semi-finished stock, alerts                

  SR-016   Create and manage recipes with ingredients,       Critical
           quantities, wastage factors, and cost estimates   

  SR-017   Create production orders linked to recipes,       Critical
           record actual ingredient consumption              

  SR-018   Track raw material stock received from Central    Critical
           Store via challans                                

  SR-019   Track semi-finished goods produced and            High
           distributed to canteen kitchens                   

  SR-020   Create production batches for distribution to     High
           multiple canteens                                 

  SR-021   Record wastage during production with mandatory   High
           reason                                            

  SR-022   View kitchen ledger with full transaction history High
  -------- ------------------------------------------------- --------------

**2.4 Canteen Manager**

  -------- ------------------------------------------------- --------------
  **ID**   **Requirement**                                   **Priority**

  SR-023   Dashboard showing today\'s preparation, serving   Critical
           count, wastage, stock levels                      

  SR-024   Raise material transfer requests to Central Store Critical

  SR-025   Receive transferred materials and verify          Critical
           quantities against challan                        

  SR-026   Create preparation orders, record actual          Critical
           preparation quantities                            

  SR-027   Record meal serving by consumption type           Critical
           (breakfast, lunch, dinner, snacks)                

  SR-028   Record wastage with mandatory reason for each     High
           item                                              

  SR-029   Submit daily report with preparation, serving,    Critical
           and wastage summary                               

  SR-030   Transfer surplus items to other canteens          Medium

  SR-031   View canteen ledger with full transaction history High
  -------- ------------------------------------------------- --------------

**2.5 Account Manager**

  -------- ------------------------------------------------- --------------
  **ID**   **Requirement**                                   **Priority**

  SR-032   Dashboard showing pending bills, overdue          Critical
           payments, payment summary, vendor balances        

  SR-033   Receive auto-created pending bills when PO goods  Critical
           are received                                      

  SR-034   Verify supplier bills via 3-way matching: Bill    Critical
           amount vs PO amount vs GRN quantity               

  SR-035   Approve or dispute bills with remarks             Critical

  SR-036   Record payments with mode (NEFT/RTGS/Cheque/UPI), Critical
           reference number, date                            

  SR-037   Support partial payments for large invoices       High

  SR-038   View vendor ledger showing running balance per    Critical
           supplier                                          

  SR-039   View payment aging report (30/60/90 days overdue) High

  SR-040   View payment history with filters by supplier,    High
           date range, status                                
  -------- ------------------------------------------------- --------------

**3. Business Rules**

**3.1 Authentication and Access**

  -------- ------------------------------------------------- --------------
  **ID**   **Rule**                                          **Module**

  BR-001   Every user must authenticate via email and        user-service
           password before accessing any screen              

  BR-002   JWT token expires after 24 hours; user must       user-service
           re-login                                          

  BR-003   Maximum 5 failed login attempts per IP per 15     user-service
           minutes; subsequent attempts blocked with         
           countdown                                         

  BR-004   OTP for password reset is valid for 5 minutes and user-service
           is single-use; maximum 3 OTP requests per email   
           per hour                                          

  BR-005   Role change by admin immediately invalidates all  user-service
           existing tokens for that user                     

  BR-006   User deactivation immediately invalidates all     user-service
           existing tokens                                   

  BR-007   Self-registration creates ROLE_USER only; all     user-service
           other roles assigned by Admin                     

  BR-008   Admin accounts cannot be deleted, only            user-service
           deactivated                                       
  -------- ------------------------------------------------- --------------

**3.2 Store Operations**

  -------- ------------------------------------------------- ---------------
  **ID**   **Rule**                                          **Module**

  BR-009   Items cannot be hard-deleted if they have ledger  store-service
           history; only soft-delete (deactivate) is allowed 

  BR-010   Purchase Order can only be edited in DRAFT        store-service
           status; once SENT it is immutable                 

  BR-011   PO can only be cancelled in DRAFT or SENT status  store-service

  BR-012   GRN received quantity cannot exceed PO ordered    store-service
           quantity per line item                            

  BR-013   Stock quantity can never be negative; deduction   store-service
           beyond available stock is rejected                

  BR-014   Stock weighted average price is recalculated on   store-service
           every GRN receipt                                 

  BR-015   Transfer Challan requires at least one line item  store-service
           before submission                                 

  BR-016   Challan status transitions must follow: DRAFT \>  store-service
           SUBMITTED \> APPROVED \> PACKING \> DISPATCHED \> 
           IN_TRANSIT \> RECEIVED \> VERIFIED                

  BR-017   Stock is deducted from sender location at         store-service
           DISPATCHED status, not before                     

  BR-018   Stock is added to receiver location at VERIFIED   store-service
           status, not at RECEIVED                           

  BR-019   Shortage quantity (dispatched minus received) is  store-service
           recorded and flagged automatically                

  BR-020   Low stock alert is triggered when quantity falls  store-service
           below item\'s reorder level                       

  BR-021   Every stock movement creates an append-only       store-service
           ledger entry (never edited or deleted)            

  BR-018   Days-of-stock = current quantity / 7-day rolling  store-service
           average daily consumption; recalculated daily     

  BR-019   Day Book Closing = Opening +                      store-service
           Receipt(PO+Langar+CTN+Other) +                    
           Return(Purchase+Other) + Production Receipt -     
           Transfer(CTN+LGR+Pusa) - Production Consumption - 
           Wastage                                           

  BR-020   Store Production: raw item stock is deducted at   store-service
           production time, not at transfer time             

  BR-021   Semi-finished stock produced in Store remains     store-service
           flagged untransferred until moved via Transfer    
           Challan to CTN/LGR/Pusa                           
  -------- ------------------------------------------------- ---------------

**3.3 Kitchen Operations**

  -------- ------------------------------------------------- -----------------
  **ID**   **Rule**                                          **Module**

  BR-022   Production Order must be linked to a recipe;      kitchen-service
           standalone production not allowed                 

  BR-023   Ingredients are reserved from raw material stock  kitchen-service
           when production order is created                  

  BR-024   Actual ingredient consumption is logged against   kitchen-service
           planned quantity; variance is tracked             

  BR-025   Semi-finished goods have shelf life; expired      kitchen-service
           items are flagged and cannot be transferred       

  BR-026   Production batch distribution total cannot exceed kitchen-service
           total produced quantity                           

  BR-027   Kitchen transfer can only be created between      kitchen-service
           kitchens that have a configured transfer route    

  BR-028   Wastage during production must include wastage    kitchen-service
           type and reason                                   
  -------- ------------------------------------------------- -----------------

**3.4 Canteen Operations**

  -------- ------------------------------------------------- -----------------
  **ID**   **Rule**                                          **Module**

  BR-029   Preparation order deducts raw materials and       canteen-service
           semi-finished goods from canteen stock            

  BR-030   Serving deducts from finished goods stock; cannot canteen-service
           serve more than available                         

  BR-031   Wastage recording is mandatory with reason;       canteen-service
           quantity deducted from finished goods             

  BR-032   Daily report can only be submitted if at least    canteen-service
           one preparation or serving record exists          

  BR-033   Daily report is unique per canteen per date;      canteen-service
           duplicate not allowed                             

  BR-034   Finished goods daily counters (prepared, served,  canteen-service
           wasted) reset at start of each day                

  BR-035   Expired finished goods (shelf life exceeded)      canteen-service
           cannot be served                                  
  -------- ------------------------------------------------- -----------------

**3.5 Accounts and Payments**

  -------- ------------------------------------------------- -----------------
  **ID**   **Rule**                                          **Module**

  BR-036   Pending bill is auto-created when PO_RECEIVED     account-service
           event is consumed from Kafka                      

  BR-037   Bill verification requires 3-way match: supplier  account-service
           bill amount vs PO total vs GRN received value     

  BR-038   Bills with discrepancy beyond 2% tolerance must   account-service
           be manually reviewed and approved or disputed     

  BR-039   Payment cannot be recorded without prior bill     account-service
           verification and approval                         

  BR-040   Partial payments are allowed; remaining balance   account-service
           tracked in vendor ledger                          

  BR-041   Payment reference number (UTR/cheque number) is   account-service
           mandatory when recording payment                  

  BR-042   Duplicate bill number for the same supplier is    account-service
           rejected                                          

  BR-043   Vendor ledger is automatically updated on every   account-service
           bill entry and payment                            

  BR-044   Payment aging is calculated from bill             account-service
           verification date, not bill entry date            
  -------- ------------------------------------------------- -----------------

**4. User Groups**

CMS defines 6 user roles with distinct access levels. The Super Admin
(ROLE_ADMIN) has access to all modules. Other roles are restricted to
their functional area.

  ----------- ---------------------- ---------------- --------------- -------------
  **Role**    **JWT Value**          **Primary        **Additional    **Estimated
                                     Module**         Access**        Users**

  Super Admin ROLE_ADMIN             All modules      User            2-3
                                                      management,     
                                                      audit logs, all 
                                                      dashboards      

  Store       ROLE_STORE_MANAGER     Store (Items,    Store           3-5
  Manager                            PO, Challan,     dashboard, day  
                                     Stock, Ledger)   book            

  Kitchen     ROLE_KITCHEN_MANAGER   Kitchen          Kitchen         3-5
  Manager                            (Recipes,        dashboard,      
                                     Production,      kitchen ledger  
                                     Stock,                           
                                     Transfers)                       

  Canteen     ROLE_CANTEEN_MANAGER   Canteen (Menu,   Canteen         5-15
  Manager                            Preparation,     dashboard,      
                                     Serving,         canteen ledger  
                                     Reports)                         

  Account     ROLE_ACCOUNT_MANAGER   Accounts (Bills, Accounts        2-3
  Manager                            Payments, Vendor dashboard,      
                                     Ledger)          payment reports 

  User        ROLE_USER              Profile only     View own        10-50
                                                      profile, change 
                                                      name            
  ----------- ---------------------- ---------------- --------------- -------------

**5. Functional Requirements**

**5.1 User Management (user-service)**

  -------- ------------------------ ----------- -------------- ----------------------------
  **ID**   **Requirement**          **Actor**   **Priority**   **Acceptance Criteria**

  BR-101   System shall allow users Public      Critical       201 Created with JWT token;
           to register with                                    auto-login after register
           firstName, lastName,                                
           email, password                                     

  BR-102   System shall             Public      Critical       200 OK with token; 401 for
           authenticate users via                              wrong credentials
           email + password and                                
           return JWT with role,                               
           userId, name claims                                 

  BR-103   System shall rate-limit  System      Critical       429 after 5 fails;
           login to 5 attempts per                             Retry-After header with
           IP per 15 minutes                                   countdown

  BR-104   System shall support     Public      Critical       OTP generated in Redis (5min
           forgot password via OTP                             TTL), event published to
           email (Kafka-driven)                                Kafka, email sent by
                                                               notification-service

  BR-105   System shall validate    Public      Critical       200 on valid OTP; all
           OTP and allow password                              sessions terminated via
           reset; invalidate all                               Redis blacklist
           existing tokens after                               
           reset                                               

  BR-106   System shall allow Admin Admin       Critical       GET /api/admin/users with
           to list all users with                              page, size, search, role,
           pagination, search, role                            status params
           filter, status filter                               

  BR-107   System shall allow Admin Admin       Critical       201 Created; 409 if email
           to create users with any                            exists
           role                                                

  BR-108   System shall allow Admin Admin       Critical       200 OK; user must re-login
           to change user role;                                to get new role in JWT
           invalidate all tokens                               
           for that user                                       

  BR-109   System shall allow Admin Admin       Critical       200 OK; deactivated user
           to activate/deactivate                              cannot login
           users; deactivation                                 
           invalidates tokens                                  

  BR-110   System shall allow any   All roles   High           GET/PATCH /api/user/profile;
           authenticated user to                               never expose password hash
           view and edit their own                             
           profile (name only)                                 

  BR-111   System shall allow Admin Admin       High           GET /api/admin/users/count
           to view user counts                                 returns {total, active,
           (total, active,                                     inactive}
           inactive) for dashboard                             
           KPI                                                 

  BR-112   System shall provide     Admin       High           GET
           aggregated health status                            /api/admin/services/health
           of all services for                                 returns per-service status
           admin dashboard                                     
  -------- ------------------------ ----------- -------------- ----------------------------

**5.2 Store Management (store-service)**

  -------- ------------------------ ----------- -------------- ------------------------
  **ID**   **Requirement**          **Actor**   **Priority**   **Acceptance Criteria**

  BR-201   System shall manage Item Store Mgr   Critical       CRUD with soft delete;
           Master with name, code,                             unique item code
           category, unit, reorder                             
           level, max stock                                    

  BR-202   System shall manage Item Store Mgr   High           CRUD with soft delete
           Categories with name,                               
           description, active                                 
           status                                              

  BR-203   System shall manage      Admin       Critical       CRUD with location type
           Store Locations: Central                            enum
           Store and Canteens with                             
           parent-child hierarchy                              

  BR-204   System shall manage      Store Mgr   Critical       CRUD with soft delete;
           Suppliers with contact,                             supplier-item mapping
           address, banking, GST,                              
           lead time, payment terms                            

  BR-205   System shall manage      Store Mgr   Critical       Full PO lifecycle; total
           Purchase Orders: create,                            auto-calculated
           add line items, submit,                             
           receive, cancel                                     

  BR-206   System shall record GRN: Store Mgr   Critical       Partial and full
           verify received qty vs                              receipt; actual price
           PO qty per line item,                               recorded
           record bill details                                 

  BR-207   System shall manage      Store Mgr   Critical       Each status transition
           Transfer Challans:                                  validated; shortage
           8-status lifecycle from                             auto-detected
           DRAFT to VERIFIED                                   

  BR-208   System shall track stock System      Critical       Unique constraint:
           per item per location                               item + location; never
           with real-time quantity                             negative
           and weighted average                                
           price                                               

  BR-209   System shall maintain    System      Critical       IN/OUT entries with
           append-only stock ledger                            balance_after,
           for every stock movement                            reference, timestamps

  BR-210   System shall track item  System      High           Price linked to PO and
           price history per                                   supplier; effective date
           supplier per PO                                     range

  BR-211   System shall publish     System      Critical       Events consumed by
           Kafka events: stock-low,                            notification and account
           challan-dispatched,                                 services
           challan-received,                                   
           po-sent, po-received                                

  BR-212   System shall             System      Medium         Suggestion with item,
           auto-suggest PO when                                quantity, preferred
           item stock falls below                              supplier
           reorder level                                       

  BR-213   System shall calculate   Store Mgr   Critical       Days_Left = Current_Qty
           and display                                         / Avg_7Day_Consumption;
           days-of-stock remaining                             shown on Dashboard and
           per item using 7-day                                Stock View
           rolling average                                     
           consumption                                         

  BR-214   System shall provide     Store Mgr   Critical       All columns populated
           item-wise Day Book for a                            per item per date;
           selected date showing                               Closing matches formula
           Opening, Receipt                                    in BR-019
           (PO/Langar/CTN/Other),                              
           Return (Purchase/Other),                            
           Transfer (CTN/LGR/Pusa),                            
           Production Consumption,                             
           Production Receipt,                                 
           Wastage, Closing                                    

  BR-215   System shall support     Store Mgr   Critical       Raw stock deducted at
           Store Production:                                   production;
           BOM/recipe of raw items                             semi-finished stock
           mapped to a                                         created with
           semi-finished output                                untransferred flag
           item, with production                               
           orders that consume raw                             
           stock and create                                    
           semi-finished stock                                 

  BR-216   System shall allow       Store Mgr   High           Transfer clears
           semi-finished                                       untransferred flag on
           Store-produced items to                             semi-finished stock
           be transferred to                                   
           CTN/LGR/Pusa via                                    
           standard Transfer                                   
           Challan                                             

  BR-217   System shall provide a   Store Mgr   High           Toggle OFF = raw only
           toggle on Stock View to                             (default); ON = raw +
           show consolidated stock                             locked qty; excludes
           (raw stock in hand +                                toggle from Day Book
           locked quantity in                                  (date-bound report, not
           untransferred                                       point-in-time)
           semi-finished stock,                                
           computed via BOM ratio)                             
  -------- ------------------------ ----------- -------------- ------------------------

**5.3 Kitchen Management (kitchen-service)**

  -------- ------------------------ ----------- -------------- -----------------------
  **ID**   **Requirement**          **Actor**   **Priority**   **Acceptance Criteria**

  BR-301   System shall manage      Kitchen Mgr Critical       CRUD with item type
           Recipe Items: raw                                   enum; cross-ref to
           materials,                                          store item
           semi-finished, finished                             
           goods with unit, shelf                              
           life                                                

  BR-302   System shall manage      Kitchen Mgr Critical       Recipe versioning; cost
           Recipes: ingredients,                               auto-calculated
           quantities, wastage                                 
           factors, cost, prep                                 
           time, instructions                                  

  BR-303   System shall create      Kitchen Mgr Critical       Status lifecycle:
           Production Orders linked                            PENDING \> IN_PROGRESS
           to recipe with planned                              \> COMPLETED
           quantity                                            

  BR-304   System shall log actual  Kitchen Mgr Critical       Planned vs actual per
           ingredient consumption                              ingredient; wastage
           per production order                                logged
           with variance tracking                              

  BR-305   System shall track raw   System      Critical       Unique: item + kitchen
           material stock per                                  location; reservation
           kitchen location                                    support

  BR-306   System shall track       System      Critical       Expiry flagged; expired
           semi-finished goods                                 items blocked from
           stock with shelf life                               transfer
           and expiry                                          

  BR-307   System shall manage      Kitchen Mgr High           Allocated qty per
           production batch                                    canteen; receipt
           distribution to canteen                             confirmation
           kitchens                                            

  BR-308   System shall manage      Kitchen Mgr High           Transfer lifecycle:
           inter-kitchen transfers                             DRAFT \> DISPATCHED \>
           with shortage detection                             RECEIVED

  BR-309   System shall maintain    System      Critical       All movements logged
           append-only kitchen                                 with type, direction,
           ledger per item per                                 balance
           location                                            
  -------- ------------------------ ----------- -------------- -----------------------

**5.4 Canteen Management (canteen-service)**

  -------- ------------------------ ----------- -------------- -----------------------
  **ID**   **Requirement**          **Actor**   **Priority**   **Acceptance Criteria**

  BR-401   System shall manage Menu Canteen Mgr Critical       CRUD; allowed canteen
           Items with kitchen item                             codes for production
           linkage, pricing, shelf                             restriction
           life                                                

  BR-402   System shall create      Canteen Mgr Critical       Status: PENDING \>
           Preparation Orders                                  IN_PROGRESS \>
           linked to menu item with                            COMPLETED; stock
           planned quantity                                    deducted

  BR-403   System shall track       System      Critical       Daily reset; expiry
           finished goods stock                                flagged; serve blocked
           with daily counters and                             if expired
           shelf life                                          

  BR-404   System shall record      Canteen Mgr Critical       Consumption record per
           consumption by type:                                item per type; stock
           breakfast, lunch,                                   deducted
           dinner, snacks                                      

  BR-405   System shall record      Canteen Mgr Critical       Wastage record created;
           wastage with mandatory                              stock deducted; reason
           reason per item                                     required

  BR-406   System shall generate    Canteen Mgr Critical       Unique per canteen per
           Daily Report: prepared,                             date; submit/approve
           received, served,                                   workflow
           wasted, remaining per                               
           item                                                

  BR-407   System shall support     Canteen Mgr Medium         Transfer lifecycle:
           inter-canteen transfers                             DRAFT \> DISPATCHED \>
           with shortage detection                             RECEIVED

  BR-408   System shall maintain    System      Critical       All movements logged
           append-only canteen                                 
           ledger per item per                                 
           location                                            
  -------- ------------------------ ----------- -------------- -----------------------

**5.5 Accounts Management (account-service)**

  -------- --------------------------- ----------- -------------- ----------------------
  **ID**   **Requirement**             **Actor**   **Priority**   **Acceptance
                                                                  Criteria**

  BR-501   System shall auto-create    System      Critical       Bill linked to PO
           pending bill when                                      number; status PENDING
           PO_RECEIVED Kafka event is                             
           consumed                                               

  BR-502   System shall allow Account  Acct Mgr    Critical       Duplicate bill number
           Manager to enter supplier                              per supplier rejected
           invoice details: bill                                  
           number, date, amount                                   

  BR-503   System shall perform 3-way  System      Critical       Auto-verify if within
           match: bill amount vs PO                               2% tolerance; flag if
           total vs GRN received value                            mismatch

  BR-504   System shall support bill   System      Critical       Status transitions
           status lifecycle: PENDING                              validated
           \> UNDER_REVIEW \>                                     
           VERIFIED/DISPUTED \>                                   
           APPROVED \> PAID                                       

  BR-505   System shall allow Account  Acct Mgr    Critical       Dispute reason
           Manager to approve or                                  mandatory; resolution
           dispute bills with remarks                             tracked

  BR-506   System shall allow Account  Acct Mgr    Critical       Payment modes: NEFT,
           Manager to record payment                              RTGS, Cheque, UPI; ref
           with mode, reference, date                             number mandatory

  BR-507   System shall support        Acct Mgr    High           Running balance
           partial payments; track                                updated per payment
           remaining balance                                      

  BR-508   System shall maintain       System      Critical       Auto-updated on bill
           vendor ledger: per-supplier                            entry and payment;
           running balance of invoices                            opening balance
           and payments                                           support

  BR-509   System shall provide        Acct Mgr    High           Aging from
           payment aging report:                                  verification date;
           30/60/90 day overdue                                   filterable by supplier
           categorisation                                         

  BR-510   System shall publish        System      High           PAYMENT_APPROVED,
           payment events to Kafka for                            PAYMENT_COMPLETED
           audit trail                                            events
  -------- --------------------------- ----------- -------------- ----------------------

**6. Non-Functional Requirements**

  --------- ----------------- -------------------------------- -----------------------
  **ID**    **Category**      **Requirement**                  **Target**

  NFR-001   Performance       API response time for            \< 200ms (p95)
                              single-entity operations (CRUD)  

  NFR-002   Performance       API response time for paginated  \< 500ms (p95)
                              list with filters                

  NFR-003   Performance       Dashboard load time including    \< 2 seconds
                              all KPI widgets                  

  NFR-004   Performance       Kafka event processing latency   \< 5 seconds
                              (publish to consume)             

  NFR-005   Scalability       Support 50 concurrent users      Horizontal pod scaling
                              (Phase 1), scalable to 2000+     

  NFR-006   Scalability       Support 500 daily transactions   Database partitioning,
                              (Phase 1), scalable to 100,000+  read replicas

  NFR-007   Scalability       Each microservice independently  Docker containers,
                              scalable                         orchestrator

  NFR-008   Availability      System uptime                    \>99.5% (Phase 1),
                                                               \>99.9% (Phase 2)

  NFR-009   Availability      Zero downtime deployments        Rolling updates via
                                                               container orchestrator

  NFR-010   Security          All API endpoints authenticated  JWT validation on every
                              except /api/auth/\*\*            request

  NFR-011   Security          Passwords stored as bcrypt hash; BCrypt with default
                              never logged or returned in API  rounds
                              responses                        

  NFR-012   Security          Rate limiting on login and OTP   Redis-based atomic
                              endpoints                        counters

  NFR-013   Security          CORS restricted to configured    Gateway-level CORS
                              frontend origins only            

  NFR-014   Security          Audit trail for every data       Kafka events to
                              mutation with user, timestamp,   audit-service
                              correlation ID                   

  NFR-015   Reliability       Kafka consumer failures do not   Manual ack; retry; Dead
                              lose messages                    Letter Topics

  NFR-016   Reliability       Database schema managed via      Flyway with validate
                              version-controlled migrations    mode

  NFR-017   Maintainability   Centralised configuration for    Spring Cloud Config
                              all services                     Server

  NFR-018   Maintainability   Consistent API response envelope Shared ApiResponse in
                              across all services              common-security

  NFR-019   Observability     Structured logging with          CorrelationIdFilter +
                              correlation ID on every log line MDC

  NFR-020   Observability     Health endpoints and Prometheus  Spring Actuator +
                              metrics on every service         Micrometer
  --------- ----------------- -------------------------------- -----------------------

**7. Compliance Requirements**

  -------- ------------------------ ------------------------- -----------------------
  **ID**   **Requirement**          **Standard/Regulation**   **Implementation**

  CR-001   All user actions must be Internal Audit Policy     Kafka events to
           logged with user                                   audit-service; MongoDB
           identity and timestamp                             with 90-day retention

  CR-002   Financial transactions   Financial Compliance      Append-only ledgers;
           (PO, GRN, Bill, Payment)                           audit events; immutable
           must have complete audit                           records
           trail                                              

  CR-003   Separation of duties:    Internal Controls         ROLE_STORE_MANAGER for
           person who creates PO                              PO;
           must not be same as                                ROLE_ACCOUNT_MANAGER
           person who approves                                for payment
           payment                                            

  CR-004   Supplier GST number must GST Compliance            Supplier entity has
           be recorded for all                                gstNumber field
           registered suppliers                               

  CR-005   Bill-to-PO-to-GRN        Financial Controls        Automated matching in
           three-way matching for                             account-service with
           every supplier payment                             tolerance threshold

  CR-006   User passwords must meet Security Policy           Minimum 8 characters;
           minimum complexity                                 validated at API level
           requirements                                       

  CR-007   Inactive sessions must   Security Policy           JWT 24-hour expiry; no
           expire automatically                               session extension

  CR-008   Data must be backed up   Business Continuity       PostgreSQL WAL
           regularly with                                     archiving; MongoDB
           point-in-time recovery                             oplog; Redis AOF
           capability                                         
  -------- ------------------------ ------------------------- -----------------------

**8. Reporting Requirements**

  --------- -------------- ----------------- --------------- --------------- -------------------
  **ID**    **Report**     **Module**        **Audience**    **Frequency**   **Key Data Points**

  RPT-001   Admin          user-service      Admin           Real-time       Total users, active
            Dashboard KPIs                                                   users, service
                                                                             health, pending
                                                                             approvals

  RPT-002   Store          store-service     Store Mgr       Real-time       Inventory value,
            Dashboard KPIs                                                   low stock count,
                                                                             open POs, pending
                                                                             challans

  RPT-003   Low Stock      store-service     Store Mgr       Real-time       Items below reorder
            Alert Report                                                     level with current
                                                                             qty, threshold,
                                                                             deficit

  RPT-004   Purchase Order store-service     Store Mgr/Admin On demand       POs by status:
            Summary                                                          draft, sent,
                                                                             received, cancelled
                                                                             with totals

  RPT-005   Stock Ledger   store-service     Store Mgr/Admin On demand       Transaction history
            Report                                                           per item per
                                                                             location with
                                                                             balances

  RPT-006   Inventory      store-service     Admin           Weekly          Healthy stock, low
            Health Report                                                    stock, critical
                                                                             stock percentages

  RPT-007   Supplier       store-service     Store Mgr/Admin Monthly         On-time delivery %,
            Performance                                                      quality rating, PO
            Report                                                           count per supplier

  RPT-008   Stock Movement store-service     Store Mgr       Daily           Goods received,
            Report                                                           stock issued,
                                                                             transfers,
                                                                             adjustments for
                                                                             today

  RPT-009   Production     kitchen-service   Kitchen Mgr     Daily           Production orders
            Summary Report                                                   completed,
                                                                             ingredients
                                                                             consumed, wastage

  RPT-010   Recipe Cost    kitchen-service   Kitchen         On demand       Cost per batch,
            Report                           Mgr/Admin                       cost per unit,
                                                                             ingredient
                                                                             breakdown

  RPT-011   Canteen Daily  canteen-service   Canteen         Daily           Items prepared,
            Report                           Mgr/Admin                       served, wasted,
                                                                             remaining per
                                                                             canteen

  RPT-012   Wastage        canteen-service   Admin           Weekly          Wastage by item, by
            Analysis                                                         canteen, by reason,
            Report                                                           trend over time

  RPT-013   Consumption    canteen-service   Admin           Weekly          Meals served by
            Pattern Report                                                   type, by canteen,
                                                                             by day of week

  RPT-014   Pending Bills  account-service   Acct Mgr/Admin  Real-time       Bills pending
            Report                                                           verification,
                                                                             disputed, awaiting
                                                                             payment

  RPT-015   Payment Aging  account-service   Acct Mgr/Admin  Weekly          Overdue amounts:
            Report                                                           0-30, 30-60, 60-90,
                                                                             90+ days per
                                                                             supplier

  RPT-016   Vendor Ledger  account-service   Acct Mgr/Admin  On demand       Per-supplier:
            Report                                                           invoices, payments,
                                                                             running balance,
                                                                             aging

  RPT-017   Payment        account-service   Acct Mgr/Admin  On demand       Payments by date,
            History Report                                                   supplier, mode,
                                                                             amount, reference

  RPT-018   Audit Trail    audit-service     Auditor/Admin   On demand       All events filtered
            Report                                                           by service, user,
                                                                             date, event type
  --------- -------------- ----------------- --------------- --------------- -------------------

**9. Integration Requirements**

**9.1 Internal Integration (Service-to-Service)**

  --------- ----------------- ---------------------- ------------ -------------------- --------------------
  **ID**    **Source**        **Target**             **Method**   **Event/API**        **Purpose**

  INT-001   store-service     notification-service   Kafka        stock-low            Email alert when
                                                                                       stock below reorder
                                                                                       level

  INT-002   store-service     notification-service   Kafka        po-sent              Email notification
                                                                                       when PO sent to
                                                                                       supplier

  INT-003   store-service     notification-service   Kafka        po-received          Email notification
                                                                                       when goods received

  INT-004   store-service     notification-service   Kafka        challan-dispatched   Email to canteen
                                                                                       manager when challan
                                                                                       dispatched

  INT-005   store-service     notification-service   Kafka        challan-received     Email alert if
                                                                                       shortage detected on
                                                                                       receipt

  INT-006   store-service     account-service        Kafka        po-received          Auto-create pending
                                                                                       bill entry for
                                                                                       received PO

  INT-007   user-service      notification-service   Kafka        otp-generated        Send OTP email for
                                                                                       password reset

  INT-008   account-service   notification-service   Kafka        payment-completed    Email confirmation
                                                                                       of payment to admin

  INT-009   All services      audit-service          Kafka        Various events       Append-only audit
                                                                                       log for all business
                                                                                       events

  INT-010   user-service      All services           Library      common-security JAR  Shared JWT
                                                                                       validation, Redis
                                                                                       blacklist, rate
                                                                                       limiting

  INT-011   config-server     All services           HTTP         Spring Cloud Config  Centralised
                                                                                       configuration at
                                                                                       startup

  INT-012   All services      service-discovery      HTTP         Eureka registration  Service registration
                                                                                       and discovery
  --------- ----------------- ---------------------- ------------ -------------------- --------------------

**9.2 External Integration (Phase 1)**

  --------- -------------- --------------- ------------ -------------------- -------------
  **ID**    **System**     **Direction**   **Method**   **Purpose**          **Status**

  EXT-001   Gmail SMTP     Outbound        SMTP/TLS     Send OTP, alerts,    Implemented
                                                        notifications via    
                                                        email                

  EXT-002   AWS ECS/EKS    Deployment      Docker       Production container Planned
                                                        deployment           (Phase 1)

  EXT-003   AWS RDS        Database        JDBC         Managed PostgreSQL   Planned
            (PostgreSQL)                                for 5 databases      (Phase 1)

  EXT-004   AWS            Cache           Redis        JWT blacklist, rate  Planned
            ElastiCache                    protocol     limiting, OTP, stock (Phase 1)
            (Redis)                                     cache                

  EXT-005   AWS MSK        Messaging       Kafka        Event streaming      Planned
            (Kafka)                        protocol     between services     (Phase 1)
  --------- -------------- --------------- ------------ -------------------- -------------

**9.3 External Integration (Future Phases)**

  --------- ----------------------- --------------------------- -----------
  **ID**    **System**              **Purpose**                 **Phase**

  FUT-001   Bank Payment Gateway    Automated payment execution Phase 2
            (NEFT/RTGS API)         from account-service        

  FUT-002   AWS SES (Simple Email   Replace Gmail SMTP for      Phase 2
            Service)                production email delivery   

  FUT-003   ERP/SAP/Tally           Financial data sync,        Phase 3
                                    inventory reconciliation    

  FUT-004   GST Portal API          Automated GST return filing Phase 4
                                    from supplier bills         

  FUT-005   Barcode/QR Scanner      Stock counting and GRN      Phase 3
            Hardware                verification via mobile/POS 
                                    device                      
  --------- ----------------------- --------------------------- -----------

*End of Business Requirement Document \| CMS App v1.0 \| June 2026 \|
Confidential*
