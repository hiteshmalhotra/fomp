**CANTEEN MANAGEMENT SYSTEM (CMS)**

**USER JOURNEY DOCUMENT**

Document No: CMS-UJD-005

Version: 1.0 \| Status: Draft \| Date: June 2026

  ---------------- ---------------- ---------------- -----------------
    **Version**        **Date**        **Author**     **Description**

        1.0           June 2026     CMS Project Team   Initial Draft
  ---------------- ---------------- ---------------- -----------------

**1. INTRODUCTION**

**1.1 Purpose**

This User Journey Document (UJD) captures the complete experience of
each user persona interacting with the Canteen Management System (CMS).
It describes user goals, motivations, step-by-step workflows, emotional
states, pain points in the current (manual) process, and the
improvements the CMS delivers. This document is the primary reference
for UI/UX designers and frontend developers when designing screen flows
and interaction patterns.

**1.2 Document Structure**

This document is organized as follows: Section 2 defines user personas.
Sections 3 through 7 describe the journey maps for each persona. Each
journey map follows the user through their primary workflows from login
to task completion, covering the full operational day. Section 8 covers
cross-cutting journey touchpoints (notifications, error handling).

**2. USER PERSONAS**

The following personas represent the primary users of the CMS. Each
persona is based on the roles defined in the system and reflects
realistic operational scenarios in a large institutional setting
(university campus, hospital, corporate headquarters).

**2.1 Persona 1 --- System Administrator (Super Admin)**

  ----------------- ---------------------------------------------------
    **Attribute**                       **Details**

      **Name**                         Rajesh Kumar

       **Age**                              38

      **Role**          IT Systems Administrator / Operations Head

     **Technical    High --- comfortable with dashboards, system tools,
    Proficiency**              and administrative interfaces

    **Location**               Central Administration Office

      **Goals**        Ensure all services are running, manage user
                    accounts and roles, monitor system health, respond
                                      to escalations

   **Frustrations       Manual user onboarding via spreadsheets, no
     (Current)**      visibility into service health, no centralized
                                        audit trail

   **Motivations**     Single system that gives complete operational
                     visibility; quick role assignment; reliable audit
                                    logs for compliance

      **Quote**      \'I need to know in 30 seconds if any part of the
                          system is down and who changed what.\'

  **Devices Used**    Desktop workstation, dual monitor setup, Chrome
                                          browser
  ----------------- ---------------------------------------------------

**2.2 Persona 2 --- Store Manager**

  ----------------- ---------------------------------------------------
    **Attribute**                       **Details**

      **Name**                         Sunita Sharma

       **Age**                              42

      **Role**                     Central Store Manager

     **Technical    Moderate --- familiar with spreadsheets, adapts to
    Proficiency**          new digital tools with some guidance

    **Location**               Central Warehouse / Storeroom

      **Goals**       Maintain optimal stock levels, process supplier
                    orders efficiently, dispatch materials to kitchens
                                   and canteens on time

   **Frustrations     Manual stock counting, paper-based PO creation,
     (Current)**        delayed notifications when stock runs low,
                            difficulty tracking challan status

   **Motivations**    Real-time stock visibility, automated low-stock
                         alerts, digital PO workflow with supplier
                                       confirmation

      **Quote**      \'By the time I realize we are running low, it is
                      already an emergency. I need early warnings.\'

  **Devices Used**    Desktop or laptop, Chrome/Edge browser, barcode
                          scanner integration planned for future
  ----------------- ---------------------------------------------------

**2.3 Persona 3 --- Kitchen Manager**

  ----------------- ---------------------------------------------------
    **Attribute**                       **Details**

      **Name**                          Vikram Nair

       **Age**                              35

      **Role**              Central Kitchen Manager / Head Chef

     **Technical        Low to moderate --- prefers simple, visual
    Proficiency**          interfaces; avoids complex navigation

    **Location**                Central Production Kitchen

      **Goals**          Plan daily production, track raw material
                       availability, minimize waste, ensure on-time
                                   dispatch to canteens

   **Frustrations   Recipes exist only in printed notebooks, no system
     (Current)**      for tracking actual vs. planned production, raw
                         material shortages discovered mid-cooking

   **Motivations**    Digital recipe book, production planning tools,
                          real-time raw material stock visibility

      **Quote**       \'I need to know what we have in stock before I
                                plan what to cook today.\'

  **Devices Used**   Tablet in the kitchen (Android, Chrome), desktop
                                       for planning
  ----------------- ---------------------------------------------------

**2.4 Persona 4 --- Canteen Manager**

  ----------------- ---------------------------------------------------
    **Attribute**                       **Details**

      **Name**                          Priya Menon

       **Age**                              30

      **Role**                    Canteen Outlet Manager

     **Technical     Moderate --- uses smartphones and basic web apps
    Proficiency**                          daily

    **Location**             Canteen Outlet (Block A, Campus)

      **Goals**       Ensure food is available at all times, minimize
                      wastage, submit accurate daily reports, request
                                  materials from kitchen

   **Frustrations     Manual counting of finished goods, paper-based
     (Current)**    daily report submission, no visibility into kitchen
                                     production status

   **Motivations**       Real-time finished goods tracking, simple
                       consumption recording, one-click daily report
                                        submission

      **Quote**       \'I waste 20 minutes every evening filling the
                      daily register manually. There must be a better
                                          way.\'

  **Devices Used**     Desktop at canteen counter, sometimes mobile
                                     (Android Chrome)
  ----------------- ---------------------------------------------------

**3. ADMINISTRATOR USER JOURNEY**

**3.1 Primary Goal**

The Administrator\'s primary goal is to maintain system health, manage
user accounts and access control, and respond to escalations. The Admin
accesses the system primarily in the morning for system health check and
throughout the day for user management requests.

**3.2 Journey Map --- Morning System Health Check**

  ------------ -------------------- ---------------------------- ------------ -------------------- -------------------
   **Phase /     **User Action**        **System Response /         **User       **Pain Point**      **Opportunity**
     Step**                                 Touchpoint**          Emotion**                        

  **1. Arrival   Opens CMS URL in   System validates credentials   Focused    Delays in login due  Remember device for
   & Login**     browser, enters      → returns JWT → frontend                 to network issues      faster login
               email and password,  decodes role → redirects to                                         (future)
                   clicks Login           Admin Dashboard                                          

      **2.         Views Admin      Dashboard loads KPI data via   Informed   Too many widgets can    Customizable
   Dashboard    Dashboard --- KPI   parallel API calls. Service                 overwhelm. Needs    dashboard layout
   Overview**  cards: Total Users,    health shown as UP/DOWN                  priority ordering.  
                  Active Users,               badges.                                              
                 Services Health,                                                                  
                Pending Approvals                                                                  

  **3. Service   Clicks \'Service         System calls GET        Attentive   No historical uptime   Add 24h uptime
     Health      Health\' card or    /api/admin/services/health                  data currently     history sparkline
    Check**      widget to expand      --- shows per-service                                       
                     details           status: user-service,                                       
                                        store-service, etc.                                        

  **4. Review   Navigates to User      User table loads with      Systematic  No notification when Email alert on new
    Pending    Management table to    filter: role=ROLE_USER,                  new users register   self-registration
    Users**         check new       paginated. Admin sees email,                                   
                registrations with    name, registration date.                                     
               ROLE_USER that need                                                                 
                 role assignment                                                                   

  **5. Assign    Selects a user →        System calls PATCH       Satisfied     No undo for role   Confirmation dialog
     Role**      clicks \'Change    /api/admin/users/{id}/role →              change; must confirm  with role impact
                 Role\' → selects    Redis invalidates existing                    carefully             summary
               ROLE_STORE_MANAGER →    user tokens → success                                       
                     confirms              message shown                                           

   **6. View    Navigates to Audit      Audit log loads from      Confident   Audit search is not  Full-text search on
  Audit Log**   section to review   audit-service, showing user,                      yet               audit log
                 recent activity     action, timestamp, entity                 keyword-searchable  

  **7. End of   Clicks \'Logout\'        System calls POST         Complete    No session expiry    Proactive session
   Session**      button in nav        /api/auth/logout → JWT                    warning before     expiry banner at
                                       blacklisted in Redis →                    forced logout           T-5 min
                                      redirected to login page                                     
  ------------ -------------------- ---------------------------- ------------ -------------------- -------------------

**3.3 Journey Map --- Emergency User Deactivation**

  ---------------- ---------------- ------------------------------ ----------- -------------- -------------------
  **Phase / Step** **User Action**       **System Response /         **User    **Pain Point**   **Opportunity**
                                             Touchpoint**           Emotion**                 

    **1. Receive    Admin receives  No CMS notification (gap) ---    Urgent     No automated       HR system
    Escalation**    report that a     escalation via email/phone                offboarding     integration for
                   former employee            currently                           workflow     auto-deactivation
                   is still active                                                            
                    in the system                                                             

    **2. Search      Navigates to          System calls GET          Focused   Partial email     Fuzzy search
       User**      User Management  /api/admin/users?search=\... →             search may not       support
                   → types employee    returns filtered results                work if domain 
                    name/email in             instantly                          not typed    
                      search box                                                              

   **3. View User   Clicks on user         System calls GET         Informed     Cannot see     Active session
      Detail**      row to expand   /api/admin/users/{id} → shows                  active       count per user
                       details         role, last login, status                sessions count 

  **4. Deactivate       Clicks            System calls PATCH        Relieved    No automatic  Webhook or email to
       User**       \'Deactivate\'  /api/admin/users/{id}/status →              confirmation  HR on deactivation
                       toggle →     user is_enabled=false → Redis               notification  
                     confirms in    blacklist:user:{userId} set →                  to HR      
                        dialog             user forced out                                    

    **5. Verify       Logs out,      Login attempt fails with 401   Confident   Admin cannot   Test user feature
   Deactivation**   attempts login     --- \'Account disabled\'                easily test in  in QA environment
                    as deactivated             message                              prod      
                     user (test)                                                              
  ---------------- ---------------- ------------------------------ ----------- -------------- -------------------

**3.4 Admin Pain Points Summary**

  ---------------------- ---------------------- ----------------------
  **Current Pain Point**    **CMS Solution**    **Future Enhancement**

   Manual user list in      Centralized user    HR system integration
       spreadsheet        management with RBAC  for auto-provisioning

     No system health      Real-time service      Historical uptime
        visibility          health dashboard           chart +
                                                  Prometheus/Grafana

      No audit trail     MongoDB audit log with   Full-text search +
                            90-day retention     export to compliance
                                                        tools

  Manual role assignment   Self-service role    Role request/approval
      via IT tickets       change in Admin UI          workflow

       No new user            (Not built)             Email/push
   registration alerts                           notification on new
                                                     registration
  ---------------------- ---------------------- ----------------------

**4. STORE MANAGER USER JOURNEY**

**4.1 Primary Goal**

The Store Manager\'s primary goal is to maintain adequate stock levels,
procure goods from suppliers via Purchase Orders, receive and verify
deliveries, and dispatch materials to kitchens and canteens via Transfer
Challans. Their operational day starts with a stock review and ends with
ledger reconciliation.

**4.2 Journey Map --- Morning Stock Review & PO Creation**

  ------------ -------------- -------------------- -------------- ---------------- -----------------
   **Phase /       **User     **System Response /      **User      **Pain Point**   **Opportunity**
     Step**       Action**        Touchpoint**       Emotion**                     

  **1. Login**   Opens CMS,       JWT issued →       Energized    No biometric/SSO  SSO integration
                   enters     redirected to Store                      login           (future)
                credentials        Dashboard                                       

   **2. Store   Views Store   Dashboard aggregates    Informed     Dashboard may      Background
   Dashboard   Dashboard ---       data from                      load slowly with prefetch on login
    Review**   stock summary   store-service APIs                    many items    
                by location,                                                       
                pending POs,                                                       
                  pending                                                          
                  challans                                                         

      **3.         Views      System has published   Concerned       Currently      Scheduled daily
    Identify     low-stock     stock-low events;                   stock-low only   stock check job
   Low-Stock   alerts (stock  email alert already                   triggers on    
    Items**    below reorder    sent. Dashboard                   consumption, not 
                   level)       shows red badge.                    on schedule    
               highlighted in                                                      
                 dashboard                                                         

      **4.         Clicks       PO creation form     Purposeful          No        Auto-populate PO
  Navigate to  \'Create PO\'    loads. Supplier                    auto-suggested  with items below
       PO       from Store →   dropdown populated                  items based on    reorder level
   Creation**   PO Creation           from                           low stock     
                    menu       supplier-service.                                   

  **5. Select     Selects      System shows last      Focused      Cannot compare   Multi-supplier
   Supplier &    supplier →   purchase price from                  prices across    comparison view
    Items**      adds line     item_price_history                     multiple     
                items (item,      as reference                      suppliers on   
                 qty, unit                                          same screen    
               price) → sets                                                       
                  expected                                                         
               delivery date                                                       

  **6. Save as Clicks \'Save      System calls       Satisfied       No inline      Live validation
    Draft**      as Draft\'    store-service → PO                    validation     with estimated
                              created with status                   before save       total cost
                              DRAFT → shows in PO                                  
                                      list                                         

  **7. Review  Opens draft PO Status changes DRAFT   Confident     No PDF preview  PO PDF preview +
  & Send PO**  → reviews line    → SENT → Kafka                    before sending    email preview
               items → clicks   po-sent event →                                    
                 \'Send to     email notification                                  
                 Supplier\'        triggered                                       

      **8.         Clicks     System generates PO   Professional  PDF template not   Organization
  Download PO   export/print   PDF with all line                  yet customizable  branding on PDF
     PDF**       icon on PO     items, supplier                                    
                   detail       details, and PO                                    
                                     number                                        
  ------------ -------------- -------------------- -------------- ---------------- -----------------

**4.3 Journey Map --- Goods Receipt (GRN)**

  ------------ ------------ --------------------- ------------ ------------- -----------------
   **Phase /      **User     **System Response /     **User       **Pain      **Opportunity**
     Step**      Action**       Touchpoint**       Emotion**      Point**    

      **1.       Physical    No system event yet   Attentive    No delivery   Supplier portal
    Supplier   goods arrive   (manual trigger)                  scheduling   for delivery slot
    Delivery     at store                                       integration  booking (future)
   Arrives**                                                                 

   **2. Open   Navigates to PO detail page shows   Systematic   Cannot scan   Barcode scanner
      PO**      Store → PO   expected line items                barcode to      integration
                  list →    vs. current received                  find PO        (future)
                filters by       quantities                                  
               SENT status                                                   
                 → opens                                                     
               relevant PO                                                   

  **3. Record     Enters    System updates stock,  Satisfied    If quantity       Max qty
   Receipt**      actual    recalculates weighted                 exceeds    validation on GRN
                 received   avg price, updates PO                ordered,          input
                quantities         status                       system must  
                 per line    (PARTIALLY_RECEIVED                reject (not  
               item → saves  or FULLY_RECEIVED),                    yet      
                   GRN      publishes po-received               validated)   
                                 Kafka event                                 

   **4. View   Navigates to Stock levels updated   Confirmed    No physical     Label print
    Updated       stock     in real-time post-GRN                  label        integration
    Stock**    dashboard to                                      printing        (future)
                verify new                                      integration  
                 balance                                                     

   **5. View   Opens Ledger   Ledger shows: IN,     Assured    Ledger export  Add PDF export
     Ledger    → filters by       quantity,                    currently CSV with organization
    Entry**      item and     balance_after, PO                    only           header
               date → sees  reference, timestamp                             
               IN movement                                                   
  ------------ ------------ --------------------- ------------ ------------- -----------------

**4.4 Journey Map --- Transfer Challan Dispatch**

  ---------------- -------------- -------------------- ----------- -------------- -----------------
  **Phase / Step**     **User     **System Response /    **User    **Pain Point**  **Opportunity**
                      Action**        Touchpoint**      Emotion**                 

    **1. Receive      Kitchen        Store Manager        Ready      No in-app       In-app bell
  Kitchen Material    Manager     notified (email) of               notification    notification
     Request**       submits a      incoming challan               --- only email 
                      material          request                                   
                    request (via                                                  
                      canteen                                                     
                      transfer                                                    
                       route)                                                     

    **2. Create     Navigates to    Challan saved as    Organized        No         Auto-populate
      Transfer       Challan →           DRAFT                      auto-suggest    challan from
     Challan**        Create →                                      of requested   kitchen request
                   selects source                                    items from   
                      (store),                                        kitchen     
                    destination                                                   
                     (kitchen),                                                   
                     adds line                                                    
                       items                                                      

   **3. Submit &   Clicks Submit   Approval by Admin     Patient    Approval can  Delegate approval
   Get Approval**    → DRAFT →      generates email                 only be done  to Store Manager
                    SUBMITTED →     notification to                 by Admin ---   for intra-store
                    Admin/Senior     store manager                   bottleneck       challans
                     approves →                                                   
                      APPROVED                                                    

     **4. Pack       Physically     Status updated,       Busy       No packing    Digital packing
      Items**      packs items →   staff can prepare                 checklist     checklist with
                   marks challan        dispatch                      feature         sign-off
                     PACKING in                                                   
                       system                                                     

  **5. Dispatch**      Clicks            Kafka          Satisfied      No GPS      Driver tracking
                   \'Dispatch\' →  challan-dispatched                 tracking       integration
                       status       event → email to                                  (future)
                    DISPATCHED →      destination                                 
                   system deducts                                                 
                       stock                                                      

   **6. Receiver    Destination    Stock credited at    Complete      Shortage     Quality flag on
   Acknowledges**    (kitchen)      destination. If                  detection         receipt
                   receives goods  shortage detected,              currently only 
                      → marks       challan-received                on quantity,  
                     RECEIVED →      event triggers                 not quality   
                     verifies →     shortage alert.                               
                      VERIFIED                                                    
  ---------------- -------------- -------------------- ----------- -------------- -----------------

**4.5 Store Manager Pain Points Summary**

  ---------------------- ---------------------- ----------------------
  **Current Pain Point**    **CMS Solution**    **Future Enhancement**

  Paper-based PO process Digital PO with status        Supplier
                               lifecycle            e-confirmation
                                                     integration

  Manual stock counting  Real-time stock after    Periodic physical
                           every GRN/dispatch    count reconciliation
                                                         tool

    No low-stock early       Email alert on       Predictive reorder
         warning            stock-low event      based on consumption
                                                        trend

      Manual challan      Digital challan with     QR code scan for
        paperwork            full lifecycle      challan verification

   Ledger maintained in   Append-only digital    Automated month-end
          Excel            ledger with export     ledger PDF report
  ---------------------- ---------------------- ----------------------

**5. KITCHEN MANAGER USER JOURNEY**

**5.1 Primary Goal**

The Kitchen Manager\'s primary goal is to plan daily production, manage
raw material stock received from the store, execute production orders
for recipes, log actual consumption and yield, and distribute
finished/semi-finished goods to canteens.

**5.2 Journey Map --- Daily Production Planning**

  -------------- -------------- --------------------- ------------ ----------------- -----------------
    **Phase /        **User      **System Response /     **User     **Pain Point**    **Opportunity**
      Step**        Action**        Touchpoint**       Emotion**                     

   **1. Login**    Opens CMS,       JWT issued →        Focused      No daily task       Today\'s
                     enters     redirected to Kitchen              summary at login  production target
                  credentials         Dashboard                                        auto-shown at
                                                                                           login

   **2. Kitchen    Views raw    Dashboard loads data    Informed    Dashboard shows     Filterable
    Dashboard    material stock from kitchen-service               all items --- too dashboard by item
     Review**       levels,             APIs                        many to scroll    type (RAW/SEMI)
                    pending                                             through      
                   production                                                        
                 orders, recent                                                      
                 kitchen ledger                                                      

  **3. Check Raw  Navigates to    Table shows item,    Systematic     Cannot see        Production
     Material     Raw Material   available quantity,                   projected      planning tool:
     Stock**     Stock view ---  reorder level, date               consumption based  \'Can I make X
                     checks        of last receipt                    on planned     batches of Recipe
                  availability                                          recipes            Y?\'
                 of ingredients                                                      
                     needed                                                          

   **4. Create      Goes to       System calculates     Decisive     No automatic        Real-time
    Production     Production   required ingredients                  ingredient        ingredient
     Order**        Orders →     and checks against                 shortfall check    availability
                    Create →        stock. Shows                   at creation time   check on recipe
                 selects recipe   shortfall if any.                                       select
                    → enters                                                         
                  target batch                                                       
                    quantity                                                         

    **5. Start       Clicks     System records start   Energized       No mobile       WhatsApp/push
   Production**   \'Start\' on   timestamp. Kitchen                 notification to   notification to
                   production      staff notified.                   kitchen floor     kitchen staff
                   order ---                                             staff           (future)
                 status PENDING                                                      
                 → IN_PROGRESS                                                       

     **6. Log    Enters actual     System updates      Meticulous    Manual entry     Unit of measure
   Production**   raw material    semi-finished or                  prone to errors    validation +
                   consumed,       finished stock,                  without barcode       barcode
                  actual yield   records production                    scanning         integration
                   achieved,    log, updates kitchen                                 
                    wastage            ledger                                        
                    recorded                                                         

  **7. Complete      Clicks     Stock updated. Batch   Satisfied        No cost       Show actual vs.
   Production**   \'Complete\'   distribution modal                calculation shown  estimated cost
                   --- status   opens automatically.                 at completion     per batch at
                 IN_PROGRESS →                                                          completion
                   COMPLETED                                                         

       **8.          Enters        System records      Organized          No          Canteen manager
  Distribute to   distribution   batch_distributions                acknowledgement   acknowledgement
    Canteens**   quantities per  --- each canteen\'s                from canteen on        flow
                   canteen in        share noted                        receipt      
                     batch                                                           
                  distribution                                                       
                 modal → saves                                                       
  -------------- -------------- --------------------- ------------ ----------------- -----------------

**5.3 Journey Map --- Inter-Kitchen Transfer**

  ------------ ---------------- --------------- ------------- ------------------ --------------------
   **Phase /   **User Action**     **System        **User       **Pain Point**     **Opportunity**
     Step**                       Response /      Emotion**                      
                                 Touchpoint**                                    

      **1.       Kitchen B is         No          Reactive            No          Kitchen-to-kitchen
    Identify      short on a     system-driven                 system-to-system    transfer request
     Need**     semi-finished       trigger                    transfer request        feature
                item. Kitchen      currently                                     
                  Manager B                                                      
               contacts Kitchen                                                  
                  Manager A.                                                     

  **2. Create  Kitchen Manager  Transfer saved,  Cooperative     No approval      Admin approval for
   Transfer**     A creates     status updated                   workflow for       large-quantity
                   kitchen                                    kitchen transfers       transfers
                  transfer:                                                      
                source=Kitchen                                                   
               A, dest=Kitchen                                                   
                 B, items+qty                                                    

      **3.     Items physically Stock deducted    Complete    No partial receipt   Support partial
   Dispatch &  moved. Kitchen B     from A,                        handling          receive with
   Receive**    marks transfer  credited to B.                                      shortage note
                  received.     Kitchen ledger                                   
                                updated at both                                  
                                     ends.                                       
  ------------ ---------------- --------------- ------------- ------------------ --------------------

**5.4 Kitchen Manager Pain Points Summary**

  ---------------------- ---------------------- ----------------------
  **Current Pain Point**    **CMS Solution**    **Future Enhancement**

  Paper recipe notebooks     Digital recipe       Recipe costing and
                            repository with        nutritional info
                              ingredients       

  No production tracking    Production order    Live production status
                         lifecycle with logging   on kitchen display

  Ingredient shortfalls   Pre-check ingredient  Automated raw material
         mid-cook          availability at PO      request to store
                                creation        

     Manual ledger in     Append-only kitchen   Shift-wise consumption
         notebook            digital ledger             report

   Distribution tracked    Batch distribution      Canteen receipt
     via phone calls             module              confirmation
  ---------------------- ---------------------- ----------------------

**6. CANTEEN MANAGER USER JOURNEY**

**6.1 Primary Goal**

The Canteen Manager\'s primary goal is to receive finished/semi-finished
goods from the kitchen, manage finished goods stock at the outlet,
record consumption and wastage at the counter, and submit an accurate
daily report at end of day.

**6.2 Journey Map --- Morning Opening & Receiving Materials**

  --------------- -------------------- ----------------- ------------ ------------- -----------------
     **Phase /      **User Action**    **System Response    **User       **Pain      **Opportunity**
      Step**                            / Touchpoint**    Emotion**      Point**    

   **1. Login**   Opens CMS on canteen   JWT issued →       Ready      No session      Remember me
                    desktop, enters      redirected to                 persistence  option with 7-day
                      credentials      Canteen Dashboard              --- must log     token (with
                                                                        in daily      explicit user
                                                                                        consent)

   **2. Canteen   Views finished goods  Dashboard loads    Informed     All items    Priority view:
    Dashboard**      stock, pending          from                       shown ---   items running low
                  preparation orders,   canteen-service                  hard to      or with zero
                    today\'s challan         APIs                     identify what       stock
                      from kitchen                                        needs     
                                                                        attention   

   **3. Receive      Opens pending     Stock credited to  Organized    No quality      Add quality
      Kitchen      kitchen-to-canteen  canteen finished                  defect     rejection flag on
    Transfer**    transfer → verifies    goods stock.                   reporting        receipt
                   quantities → marks   Canteen ledger                   option     
                        RECEIVED           updated.                                 

    **4. Create       Navigates to       System checks    Purposeful  No daily menu  Daily menu plan
    Preparation   Preparation Orders →    canteen raw                   planning         feature
      Order**       Create → selects    material stock,                 template     auto-generating
                  menu item → quantity     displays                                    preparation
                       to prepare      shortfall if any                                  orders

   **5. Start &   Starts preparation →  Finished goods    Productive   No portion   Standard portion
     Complete         logs actual      stock increases.                   size       size constraint
   Preparation**   quantities used →    Preparation log                validation      enforcement
                     marks Complete        recorded.                                
  --------------- -------------------- ----------------- ------------ ------------- -----------------

**6.3 Journey Map --- Counter Operations (Mid-Day)**

  --------------- ---------------- ----------------- ------------- ------------------ --------------------
     **Phase /    **User Action**  **System Response    **User       **Pain Point**     **Opportunity**
      Step**                        / Touchpoint**     Emotion**                      

    **1. Record   After each meal   System deducts      Steady      Manual entry per    Bulk consumption
   Consumption**  service, enters    from finished                   item --- time    entry with quantity
                     quantities      goods stock.                  consuming at busy        presets
                    consumed per      Consumption                       counters      
                     menu item       record saved.                                    

    **2. Record    Records items    Wastage record    Accountable   Reason codes not   Admin-configurable
     Wastage**    wasted (spoiled,  saved. Impacts                  yet configurable  wastage reason code
                      expired,       daily report                   per organization         master
                   over-prepared)       totals.                                       
                  with reason code                                                    

   **3. Request    If stock runs   Transfer request    Proactive    Transfer request     Priority flag:
    Additional      low mid-day,   raised → Kitchen                      has no         urgent / routine
    Material**       initiates     Manager notified                 urgency/priority  
                  material request    → approval                          flag        
                   to kitchen via      workflow                                       
                  canteen transfer                                                    

   **4. Monitor     Periodically      Live stock       Vigilant        No minimum         Configurable
     Finished     checks finished    numbers from                  threshold alert at min-threshold alert
      Goods**     goods stock from  canteen-service                  canteen level     per menu item per
                      Canteen                                                               canteen
                     Dashboard                                                        
  --------------- ---------------- ----------------- ------------- ------------------ --------------------

**6.4 Journey Map --- End-of-Day Daily Report**

  ------------ --------------- ----------------- ------------ --------------- -----------------
   **Phase /   **User Action** **System Response    **User    **Pain Point**   **Opportunity**
     Step**                     / Touchpoint**    Emotion**                   

      **1.     Clicks Canteen       System         Focused    If consumption  Inline prompt to
  Navigate to  → Daily Report   auto-populates                was not entered  record missing
     Daily     → today\'s date  report with all               during the day,    consumption
    Report**    auto-selected      today\'s                      report is      before report
                                 consumption,                   inaccurate       submission
                                   wastage,                                   
                               preparation, and                               
                                opening/closing                               
                                     stock                                    

  **2. Review      Reviews     System calculates  Meticulous   Discrepancies  Add remarks/notes
     Report     line-by-line:   closing stock =               have no inline   field per line
     Data**    opening stock,      opening +                    explanation         item
                  prepared,       received +                       field      
                  received,       prepared -                                  
                  consumed,    consumed - wasted                              
               wasted, closing                                                
                    stock                                                     

  **3. Submit  Clicks \'Submit System locks the    Relieved   Once submitted,   Allow manager
    Report**   Daily Report\'   report for the                manager cannot    edit request
                   button        day (status =                 edit even if    workflow before
                               SUBMITTED). Admin                error found    Admin approval
                                can now review.                               

   **4. Admin   Admin reviews  Status changes to   Complete   No notification    Push/email
   Approval**     submitted    APPROVED. Report                 to canteen     notification on
                  report →     frozen. Cannot be                manager on       approval or
                 approves or        changed                      approval         rejection
                 sends back     post-approval.                                

      **5.      Clicks Logout  JWT blacklisted.      Done      No end-of-day     End-of-day
    Logout**                     Redirected to                summary screen      dashboard
                                    login.                                     snapshot before
                                                                                   logout
  ------------ --------------- ----------------- ------------ --------------- -----------------

**6.5 Canteen Manager Pain Points Summary**

  ---------------------- ---------------------- ----------------------
  **Current Pain Point**    **CMS Solution**    **Future Enhancement**

   Paper daily register  Auto-calculated daily      Auto-submit at
     (20 min nightly)            report          midnight if manager
                                                        forgot

  No real-time finished   Live finished goods      Counter display
      goods tracking             stock               integration

   No wastage tracking    Wastage records with  Wastage trend analysis
                              reason codes            dashboard

     Manual material        Digital transfer       Priority-flagged
    request via phone      request to kitchen      urgent requests

  No end-of-day snapshot      (Not built)           Printable/PDF
                                                  end-of-day summary
  ---------------------- ---------------------- ----------------------

**7. CROSS-CUTTING JOURNEY TOUCHPOINTS**

**7.1 Password Reset Journey (All Roles)**

  ------------ ------------- ---------------------- ------------ -------------- -----------------
   **Phase /      **User      **System Response /      **User    **Pain Point**  **Opportunity**
     Step**      Action**         Touchpoint**       Emotion**                  

      **1.      User clicks   Forgot password form   Frustrated  Rate limit not Show \'3 attempts
   Trigger**     \'Forgot      appears with email                shown to user     per hour\'
               Password\' on         field                       until breached      message
                login page                                                         proactively

  **2. Submit     Enters        System validates      Waiting     OTP delivery   Show estimated
    Email**     registered   email, generates OTP,                time varies     delivery time
                  email →    stores in Redis (5 min                with email   
               clicks Submit   TTL), publishes to                 server load   
                                     Kafka                                      

  **3. Receive  User checks   Notification-service    Anxious    OTP email may    Show \'check
     OTP**      email inbox  sends email within 30                land in spam  spam\' tip on UI
               for OTP email        seconds                                     
                 from CMS                                                       

   **4. Enter  Navigates to   System validates OTP    Relieved   OTP expires in   Extend to 10
   OTP & New       reset         from Redis. On                  5 minutes ---    minutes with
   Password**  password page   success: password                  tight window   3-attempt limit
                (or link in   updated, all tokens                               
                 email) →         invalidated.                                  
               enters OTP +                                                     
               new password                                                     
                    × 2                                                         

   **5. Login   Returns to    New JWT issued. All     Restored         No          Send \'Your
    with New   login page →    old sessions dead.                 confirmation    password was
   Password**     enters                                            email on        changed\'
                credentials                                         password     security email
                                                                     change     
  ------------ ------------- ---------------------- ------------ -------------- -----------------

**7.2 Notification Journey**

Notifications in CMS are event-driven, asynchronous, and delivered via
email. The following table describes the notification journey for the
key system events:

  -------------- --------------- -------------------- --------------- ------------------
    **Event**      **Producer      **Kafka Topic**     **Recipient**  **Email Content**
                    Service**                                         

    **Password    user-service      otp-generated       User (self)   Subject: Your OTP
     Reset**                                                            Code \| Body:
                                                                         6-digit OTP,
                                                                       expires in 5 min

   **Low Stock    store-service       stock-low        Store Manager  Subject: Low Stock
     Alert**                                                           Alert --- {Item
                                                                        Name} \| Body:
                                                                        Current stock,
                                                                        reorder level,
                                                                           location

   **PO Sent**    store-service        po-sent         Store Manager  Subject: Purchase
                                                                       Order {PO#} Sent
                                                                      \| Body: Supplier,
                                                                       items, expected
                                                                           delivery

     **Goods      store-service      po-received      Store Manager +    Subject: GRN
    Received**                                           Accounts      Recorded for PO
                                                                        {PO#} \| Body:
                                                                       Items received,
                                                                      quantities, amount

    **Challan     store-service   challan-dispatched    Destination   Subject: Material
   Dispatched**                                           Manager       Dispatched ---
                                                                       Challan {CH#} \|
                                                                      Body: Items, qty,
                                                                       expected arrival

    **Challan     store-service    challan-received    Store Manager  Subject: Shortage
    Shortage**                                                           Detected in
                                                                       Challan {CH#} \|
                                                                         Body: Item,
                                                                        expected qty,
                                                                         received qty
  -------------- --------------- -------------------- --------------- ------------------

**7.3 Error Handling Journey**

The following table describes how the system and UI handle common error
scenarios:

  ---------------------- -------------- -------------- --------------------
       **Scenario**      **HTTP Code**       **UI       **Recovery Path**
                                          Behavior**   

  **Invalid credentials       401        Error toast:  User retries. After
        on login**        Unauthorized    \'Invalid       5 attempts, IP
                                           email or    blocked for 15 min.
                                          password\'   

     **Token expired          401           Axios      User logs in again.
      mid-session**       Unauthorized   interceptor     Previous unsaved
                                        triggers. Auth    work is lost.
                                        store cleared. 
                                         Redirect to   
                                           /login.     

  **Unauthorized access  403 Forbidden  Access Denied  User contacts Admin
       to forbidden                       page shown   to check their role
        endpoint**                        with role    
                                         explanation   

   **Duplicate email on   409 Conflict    Form shows   User tries login or
      registration**                       \'Email     uses forgot password
                                           already     
                                         registered\'  
                                         under email   
                                            field      

  **Rate limit exceeded   429 Too Many   Error: \'Too     User waits and
        (login)**           Requests    many attempts.    retries after
                                         Try after X     cooldown period
                                          seconds.\'   

        **Service        503 / Network      Toast:        User retries.
      unavailable**          Error        \'Service      Operations team
                                         temporarily       alerted via
                                         unavailable.      monitoring.
                                         Try again.\'  

    **Validation error      400 Bad      Field-level   User corrects fields
     (form fields)**        Request     error messages    and resubmits
                                         shown inline  
                                          below each   
                                            field      

   **Stock insufficient     400 Bad      Modal shows       User adjusts
           for              Request      which items    quantity or waits
   challan/production**                   are below        for restock
                                           required    
                                           quantity    
  ---------------------- -------------- -------------- --------------------

**8. SUCCESS PATH DEFINITIONS**

A success path is achieved when the user completes their primary
workflow without encountering errors, system downtime, or confusion. The
following defines the success criteria for each primary user journey:

  --------------- --------------------- ----------------------------
      **User      **Success Criteria**       **Measurable KPI**
     Journey**                          

    **Admin ---    Role changed, user   Role change completion in \<
     User Role    notified, old session  60 seconds. Zero errors in
   Assignment**     invalidated, new       role assignment flow.
                   session works with   
                        new role        

  **Store --- PO  PO created as draft,   PO creation to sent status
    Creation &      reviewed, sent to      in \< 5 minutes. Email
      Send**         supplier, email    delivery within 30 seconds.
                  notification received 
                       by manager       

  **Store --- GRN    Goods received        GRN recording in \< 3
    Recording**     against PO, stock   minutes per PO. Stock update
                  updated, ledger entry  visible within 2 seconds.
                   visible, PO status   
                         updated        

    **Store ---     Challan created,    Full challan lifecycle in \<
      Challan       approved, packed,      24 hours for standard
    Dispatch**      dispatched, stock           dispatches.
                  deducted, destination 
                        notified        

   **Kitchen ---    Production order     Production logging in \< 5
    Production      created, started,     minutes per batch. Batch
   Completion**     completed, stock        distribution in \< 2
                     updated, batch               minutes.
                     distributed to     
                        canteens        

   **Canteen ---     Consumption and     Daily report submission by
   Daily Report     wastage recorded    22:00 every operational day.
   Submission**    throughout the day,    Zero manual calculation
                      daily report                errors.
                    auto-calculated,    
                    submitted by EoD    

    **Password     OTP received within  End-to-end password reset in
      Reset**     30 seconds, password    \< 5 minutes. 100% token
                  changed, old sessions    invalidation on reset.
                    killed, new login   
                       successful       
  --------------- --------------------- ----------------------------

Deviation from these success paths shall be tracked as defects in the QA
system. User journey testing (UJT) shall be a mandatory part of the UAT
phase, where real end-users execute these journeys end-to-end in the UAT
environment.

  ---------------- ---------------- ---------------- ----------------
  **Prepared By**  **Reviewed By**  **Approved By**      **Date**

  CMS Project Team     UX Lead      Project Sponsor     June 2026
  ---------------- ---------------- ---------------- ----------------
