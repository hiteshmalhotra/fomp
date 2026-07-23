**CANTEEN MANAGEMENT SYSTEM (CMS)**

**USER ROLES & PERMISSIONS MATRIX**

Document No: CMS-RPM-004

Version: 1.0

Status: Draft

Date: June 2026

Prepared By: CMS Project Team

  ---------------- ---------------- ---------------- -----------------
    **Version**        **Date**        **Author**     **Description**

        1.0           June 2026     CMS Project Team  Initial Release
  ---------------- ---------------- ---------------- -----------------

**1. INTRODUCTION**

**1.1 Purpose**

This document defines the complete User Roles and Permissions Matrix for
the Canteen Management System (CMS). It specifies every functional
capability of the system and the precise access rights granted to each
user role for each capability. This document is the authoritative
reference for developers implementing RBAC (Role-Based Access Control),
for QA engineers writing authorization test cases, and for business
stakeholders validating that role boundaries align with operational
needs.

**1.2 Scope**

This document covers all roles defined in the CMS system across all
modules: Authentication, Admin/User Management, Store & Inventory,
Kitchen, Canteen, Notifications, Audit, and the planned Accounts module.
Every screen, data entity, and operation is mapped to its permitted
roles.

**1.3 Permission Definitions**

The following permission types are used throughout this document:

  ------------ -------------- ----------------------------------------
   **Symbol**   **Permission               **Definition**
                   Type**     

    **YES**        **Full     The role has unrestricted access to this
                  Access**           operation for all records.

     **NO**    **No Access**   The role is completely prohibited from
                              this operation. Attempts return HTTP 403
                                             Forbidden.

    **OWN**    **Own Records  The role can only access or modify their
                   Only**         own records (e.g., own profile).
                                 Accessing other users\' records is
                                            prohibited.
  ------------ -------------- ----------------------------------------

**1.4 Role Definitions Summary**

  ----------------- ---------------------- -----------------------------
      **Role**      **Spring Security Role        **Description**
                            Name**         

       **Super            ROLE_ADMIN        Full system access. Manages
   Administrator**                         users, views all modules, and
                                              monitors system health.

  **Store Manager**   ROLE_STORE_MANAGER     Manages store operations:
                                            items, suppliers, purchase
                                            orders, stock, and transfer
                                                     challans.

      **Kitchen      ROLE_KITCHEN_MANAGER   Manages kitchen operations:
      Manager**                             recipes, production orders,
                                              raw material stock, and
                                                kitchen transfers.

      **Canteen      ROLE_CANTEEN_MANAGER   Manages canteen operations:
      Manager**                                 menus, preparation,
                                             consumption, wastage, and
                                                  daily reports.

      **Account      ROLE_ACCOUNT_MANAGER  Manages financial operations:
      Manager**                               supplier bills, payment
                                            records, and vendor ledger.
                                                     (Planned)

   **Basic User**         ROLE_USER          Self-registered user with
                                            access to own profile only.
  ----------------- ---------------------- -----------------------------

**2. AUTHENTICATION MODULE PERMISSIONS**

Authentication endpoints that are publicly accessible (no role required)
are marked as PUBLIC. All other endpoints require a valid JWT token with
the specified role.

  ---------------------------- ----------- --------- ----------- ----------- --------- ---------- ------------
         **Operation**          **Admin**   **Store   **Kitchen   **Canteen   **Acct    **User**   **Public**
                                             Mgr**      Mgr**       Mgr**      Mgr**              

         Register (POST          **YES**    **YES**    **YES**     **YES**    **YES**   **YES**     **YES**
      /api/auth/register)                                                                         

  Login (POST /api/auth/login)   **YES**    **YES**    **YES**     **YES**    **YES**   **YES**     **YES**

          Logout (POST           **YES**    **YES**    **YES**     **YES**    **YES**   **YES**      **NO**
       /api/auth/logout)                                                                          

     Forgot Password (POST       **YES**    **YES**    **YES**     **YES**    **YES**   **YES**     **YES**
   /api/auth/forgot-password)                                                                     

      Reset Password (POST       **YES**    **YES**    **YES**     **YES**    **YES**   **YES**     **YES**
   /api/auth/reset-password)                                                                      

     View Own Profile (GET       **YES**    **YES**    **YES**     **YES**    **YES**   **YES**      **NO**
       /api/user/profile)                                                                         

   Update Own Profile (PATCH     **OWN**    **OWN**    **OWN**     **OWN**    **OWN**   **OWN**      **NO**
       /api/user/profile)                                                                         
  ---------------------------- ----------- --------- ----------- ----------- --------- ---------- ------------

Note: Self-registration assigns ROLE_USER. An Admin must explicitly
change the role to grant module access.

**3. ADMIN / USER MANAGEMENT MODULE PERMISSIONS**

User management operations are exclusively restricted to ROLE_ADMIN. No
other role has visibility into or control over user management
functions. These permissions are enforced by
\@PreAuthorize(\"hasRole(\'ADMIN\')\") annotations on the
AdminController.

  ------------------------------- ----------- --------- ----------- ----------- -------- ---------- ------------
           **Operation**           **Admin**   **Store   **Kitchen   **Canteen   **Acct   **User**   **Public**
                                                Mgr**      Mgr**       Mgr**     Mgr**              

        View All Users (GET         **YES**    **NO**     **NO**      **NO**     **NO**    **NO**      **NO**
         /api/admin/users)                                                                          

       View User Count (GET         **YES**    **NO**     **NO**      **NO**     **NO**    **NO**      **NO**
      /api/admin/users/count)                                                                       

       View Single User (GET        **YES**    **NO**     **NO**      **NO**     **NO**    **NO**      **NO**
      /api/admin/users/{id})                                                                        

         Create User (POST          **YES**    **NO**     **NO**      **NO**     **NO**    **NO**      **NO**
     /api/admin/users/create)                                                                       

      Change User Role (PATCH       **YES**    **NO**     **NO**      **NO**     **NO**    **NO**      **NO**
    /api/admin/users/{id}/role)                                                                     

     Toggle User Status (PATCH      **YES**    **NO**     **NO**      **NO**     **NO**    **NO**      **NO**
   /api/admin/users/{id}/status)                                                                    

        Delete User (DELETE         **YES**    **NO**     **NO**      **NO**     **NO**    **NO**      **NO**
      /api/admin/users/{id})                                                                        

     View Service Health (GET       **YES**    **NO**     **NO**      **NO**     **NO**    **NO**      **NO**
    /api/admin/services/health)                                                                     

          View Audit Log            **YES**    **NO**     **NO**      **NO**     **NO**    **NO**      **NO**

     View Admin Dashboard KPIs      **YES**    **NO**     **NO**      **NO**     **NO**    **NO**      **NO**
  ------------------------------- ----------- --------- ----------- ----------- -------- ---------- ------------

**4. STORE & INVENTORY MODULE PERMISSIONS**

Store operations are accessible to ROLE_ADMIN (read and write, full
oversight) and ROLE_STORE_MANAGER (full operational control). All other
roles have no access to store endpoints.

**4.1 Item & Category Master Permissions**

  ------------------- ----------- --------- ----------- ----------- --------- ---------- ------------
     **Operation**     **Admin**   **Store   **Kitchen   **Canteen   **Acct    **User**   **Public**
                                    Mgr**      Mgr**       Mgr**      Mgr**              

       View Item        **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**
      Categories                                                                         

      Create Item       **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**
       Category                                                                          

      Update Item       **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**
       Category                                                                          

   Delete/Deactivate    **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**
     Item Category                                                                       

   View Items (Item     **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**
        Master)                                                                          

      Create Item       **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**

      Update Item       **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**

    Deactivate Item     **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**

    View Item Price     **YES**    **YES**    **NO**      **NO**     **YES**    **NO**      **NO**
        History                                                                          

      View Store        **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**
       Locations                                                                         

  Create/Update Store   **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**
       Location                                                                          
  ------------------- ----------- --------- ----------- ----------- --------- ---------- ------------

**4.2 Supplier Management Permissions**

  --------------- ----------- --------- ----------- ----------- --------- ---------- ------------
   **Operation**   **Admin**   **Store   **Kitchen   **Canteen   **Acct    **User**   **Public**
                                Mgr**      Mgr**       Mgr**      Mgr**              

  View Suppliers    **YES**    **YES**    **NO**      **NO**     **YES**    **NO**      **NO**

  Create Supplier   **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**

  Update Supplier   **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**

    Deactivate      **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**
     Supplier                                                                        

   View Supplier    **YES**    **YES**    **NO**      **NO**     **YES**    **NO**      **NO**
  Items (pricing)                                                                    

  Associate Item    **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**
    to Supplier                                                                      
  --------------- ----------- --------- ----------- ----------- --------- ---------- ------------

**4.3 Purchase Order Permissions**

  --------------- ----------- --------- ----------- ----------- --------- ---------- ------------
   **Operation**   **Admin**   **Store   **Kitchen   **Canteen   **Acct    **User**   **Public**
                                Mgr**      Mgr**       Mgr**      Mgr**              

   View Purchase    **YES**    **YES**    **NO**      **NO**     **YES**    **NO**      **NO**
      Orders                                                                         

     Create PO      **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**
      (DRAFT)                                                                        

  Edit PO (DRAFT    **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**
       only)                                                                         

  Send PO (DRAFT    **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**
      → SENT)                                                                        

   Record Goods     **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**
   Receipt (GRN)                                                                     

     Cancel PO      **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**

   Export PO as     **YES**    **YES**    **NO**      **NO**     **YES**    **NO**      **NO**
        PDF                                                                          

   View PO Line     **YES**    **YES**    **NO**      **NO**     **YES**    **NO**      **NO**
       Items                                                                         
  --------------- ----------- --------- ----------- ----------- --------- ---------- ------------

**4.4 Transfer Challan Permissions**

  ------------------ ----------- --------- ----------- ----------- -------- ---------- ------------
    **Operation**     **Admin**   **Store   **Kitchen   **Canteen   **Acct   **User**   **Public**
                                   Mgr**      Mgr**       Mgr**     Mgr**              

    View Challans      **YES**    **YES**    **NO**      **NO**     **NO**    **NO**      **NO**
   (Received/Packed                                                                    
        list)                                                                          

    Create Challan     **YES**    **YES**    **NO**      **NO**     **NO**    **NO**      **NO**
       (DRAFT)                                                                         

    Submit Challan     **YES**    **YES**    **NO**      **NO**     **NO**    **NO**      **NO**
       (DRAFT →                                                                        
      SUBMITTED)                                                                       

   Approve Challan     **YES**    **YES**    **NO**      **NO**     **NO**    **NO**      **NO**
     (SUBMITTED →                                                                      
      APPROVED)                                                                        

     Pack Challan      **YES**    **YES**    **NO**      **NO**     **NO**    **NO**      **NO**
     (APPROVED →                                                                       
       PACKING)                                                                        

   Dispatch Challan    **YES**    **YES**    **NO**      **NO**     **NO**    **NO**      **NO**
      (PACKING →                                                                       
     DISPATCHED)                                                                       

   Mark In Transit     **YES**    **YES**    **NO**      **NO**     **NO**    **NO**      **NO**
    (DISPATCHED →                                                                      
     IN_TRANSIT)                                                                       

   Receive Challan     **YES**    **YES**    **NO**      **NO**     **NO**    **NO**      **NO**
    (IN_TRANSIT →                                                                      
      RECEIVED)                                                                        

    Verify Challan     **YES**    **YES**    **NO**      **NO**     **NO**    **NO**      **NO**
     (RECEIVED →                                                                       
      VERIFIED)                                                                        

  View Challan Line    **YES**    **YES**    **NO**      **NO**     **NO**    **NO**      **NO**
        Items                                                                          

    Export Challan     **YES**    **YES**    **NO**      **NO**     **NO**    **NO**      **NO**
  ------------------ ----------- --------- ----------- ----------- -------- ---------- ------------

**4.5 Stock & Ledger Permissions**

  --------------- ----------- --------- ----------- ----------- --------- ---------- ------------
   **Operation**   **Admin**   **Store   **Kitchen   **Canteen   **Acct    **User**   **Public**
                                Mgr**      Mgr**       Mgr**      Mgr**              

   View Current     **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**
   Stock Levels                                                                      

    View Store      **YES**    **YES**    **NO**      **NO**     **YES**    **NO**      **NO**
      Ledger                                                                         

   View Day Book    **YES**    **YES**    **NO**      **NO**     **YES**    **NO**      **NO**

   Export Ledger    **YES**    **YES**    **NO**      **NO**     **YES**    **NO**      **NO**
     (CSV/PDF)                                                                       

    View Store      **YES**    **YES**    **NO**      **NO**     **NO**     **NO**      **NO**
     Dashboard                                                                       
  --------------- ----------- --------- ----------- ----------- --------- ---------- ------------

**5. KITCHEN MANAGEMENT MODULE PERMISSIONS**

Kitchen operations are restricted to ROLE_ADMIN (read-only oversight)
and ROLE_KITCHEN_MANAGER (full operational access). No other roles can
access kitchen endpoints.

**5.1 Recipe & Item Master Permissions**

  --------------- ----------- --------- ----------- ----------- -------- ---------- ------------
   **Operation**   **Admin**   **Store   **Kitchen   **Canteen   **Acct   **User**   **Public**
                                Mgr**      Mgr**       Mgr**     Mgr**              

    View Recipe     **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
       Items                                                                        

   Create Recipe    **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
       Item                                                                         

   Update Recipe    **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
       Item                                                                         

    Deactivate      **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
    Recipe Item                                                                     

   View Recipes     **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**

   Create Recipe    **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**

   Update Recipe    **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**

   Manage Recipe    **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
    Ingredients                                                                     

   View Kitchen     **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
     Locations                                                                      

  Manage Kitchen    **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
  Transfer Routes                                                                   
  --------------- ----------- --------- ----------- ----------- -------- ---------- ------------

**5.2 Production Order Permissions**

  --------------- ----------- --------- ----------- ----------- -------- ---------- ------------
   **Operation**   **Admin**   **Store   **Kitchen   **Canteen   **Acct   **User**   **Public**
                                Mgr**      Mgr**       Mgr**     Mgr**              

  View Production   **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
      Orders                                                                        

      Create        **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
    Production                                                                      
       Order                                                                        

       Start        **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
    Production                                                                      
    (PENDING →                                                                      
   IN_PROGRESS)                                                                     

     Complete       **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
    Production                                                                      
  (IN_PROGRESS →                                                                    
    COMPLETED)                                                                      

      Cancel        **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
    Production                                                                      
       Order                                                                        

  View Production   **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
       Logs                                                                         

  View Production   **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
      Batches                                                                       

   Manage Batch     **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
   Distribution                                                                     

     View Raw       **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
  Material Stock                                                                    

       View         **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
   Semi-Finished                                                                    
       Stock                                                                        

   View Kitchen     **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
      Ledger                                                                        
  --------------- ----------- --------- ----------- ----------- -------- ---------- ------------

**5.3 Kitchen Transfer Permissions**

  ------------------ ----------- --------- ----------- ----------- -------- ---------- ------------
    **Operation**     **Admin**   **Store   **Kitchen   **Canteen   **Acct   **User**   **Public**
                                   Mgr**      Mgr**       Mgr**     Mgr**              

     View Kitchen      **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
      Transfers                                                                        

    Create Kitchen     **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
       Transfer                                                                        

   Approve/Dispatch    **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
   Kitchen Transfer                                                                    

   Receive Kitchen     **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
       Transfer                                                                        

     View Kitchen      **YES**    **NO**     **YES**     **NO**     **NO**    **NO**      **NO**
      Dashboard                                                                        
  ------------------ ----------- --------- ----------- ----------- -------- ---------- ------------

**6. CANTEEN MANAGEMENT MODULE PERMISSIONS**

Canteen operations are restricted to ROLE_ADMIN (oversight) and
ROLE_CANTEEN_MANAGER (full operational access). No other roles can
access canteen endpoints.

**6.1 Menu & Preparation Permissions**

  --------------- ----------- --------- ----------- ----------- -------- ---------- ------------
   **Operation**   **Admin**   **Store   **Kitchen   **Canteen   **Acct   **User**   **Public**
                                Mgr**      Mgr**       Mgr**     Mgr**              

   View Canteen     **YES**    **NO**     **NO**      **YES**    **NO**    **NO**      **NO**
     Locations                                                                      

  View Menu Items   **YES**    **NO**     **NO**      **YES**    **NO**    **NO**      **NO**

    Create Menu     **YES**    **NO**     **NO**      **YES**    **NO**    **NO**      **NO**
       Item                                                                         

    Update Menu     **YES**    **NO**     **NO**      **YES**    **NO**    **NO**      **NO**
       Item                                                                         

  Deactivate Menu   **YES**    **NO**     **NO**      **YES**    **NO**    **NO**      **NO**
       Item                                                                         

       View         **YES**    **NO**     **NO**      **YES**    **NO**    **NO**      **NO**
    Preparation                                                                     
      Orders                                                                        

      Create        **YES**    **NO**     **NO**      **YES**    **NO**    **NO**      **NO**
    Preparation                                                                     
       Order                                                                        

       Start        **YES**    **NO**     **NO**      **YES**    **NO**    **NO**      **NO**
    Preparation                                                                     
    (PENDING →                                                                      
   IN_PROGRESS)                                                                     

     Complete       **YES**    **NO**     **NO**      **YES**    **NO**    **NO**      **NO**
    Preparation                                                                     
  (IN_PROGRESS →                                                                    
    COMPLETED)                                                                      

      Cancel        **YES**    **NO**     **NO**      **YES**    **NO**    **NO**      **NO**
    Preparation                                                                     
       Order                                                                        

       View         **YES**    **NO**     **NO**      **YES**    **NO**    **NO**      **NO**
    Preparation                                                                     
       Logs                                                                         

   View Finished    **YES**    **NO**     **NO**      **YES**    **NO**    **NO**      **NO**
    Goods Stock                                                                     
  --------------- ----------- --------- ----------- ----------- -------- ---------- ------------

**6.2 Consumption, Wastage & Reporting Permissions**

  --------------- ----------- --------- ----------- ----------- --------- ---------- ------------
   **Operation**   **Admin**   **Store   **Kitchen   **Canteen   **Acct    **User**   **Public**
                                Mgr**      Mgr**       Mgr**      Mgr**              

      Record        **YES**    **NO**     **NO**      **YES**    **NO**     **NO**      **NO**
    Consumption                                                                      

  Record Wastage    **YES**    **NO**     **NO**      **YES**    **NO**     **NO**      **NO**

       View         **YES**    **NO**     **NO**      **YES**    **NO**     **NO**      **NO**
    Consumption                                                                      
      Records                                                                        

   View Wastage     **YES**    **NO**     **NO**      **YES**    **NO**     **NO**      **NO**
      Records                                                                        

    View Daily      **YES**    **NO**     **NO**      **YES**    **NO**     **NO**      **NO**
      Report                                                                         

   Submit Daily     **YES**    **NO**     **NO**      **YES**    **NO**     **NO**      **NO**
      Report                                                                         

   Approve Daily    **YES**    **NO**     **NO**      **NO**     **NO**     **NO**      **NO**
      Report                                                                         

   View Canteen     **YES**    **NO**     **NO**      **YES**    **YES**    **NO**      **NO**
      Ledger                                                                         

  Export Canteen    **YES**    **NO**     **NO**      **YES**    **YES**    **NO**      **NO**
      Ledger                                                                         

   View Canteen     **YES**    **NO**     **NO**      **YES**    **NO**     **NO**      **NO**
     Dashboard                                                                       

      Request       **YES**    **NO**     **NO**      **YES**    **NO**     **NO**      **NO**
     Material                                                                        
    (Canteen →                                                                       
     Kitchen)                                                                        

      Receive       **YES**    **NO**     **NO**      **YES**    **NO**     **NO**      **NO**
  Transfer (from                                                                     
     Kitchen)                                                                        
  --------------- ----------- --------- ----------- ----------- --------- ---------- ------------

**7. ACCOUNTS MODULE PERMISSIONS (PLANNED)**

The Accounts Module is planned for a future phase (account-service). The
permissions defined below are tentative and subject to review during the
Accounts Module requirements gathering phase.

  --------------- ----------- --------- ----------- ----------- --------- ---------- ------------
   **Operation**   **Admin**   **Store   **Kitchen   **Canteen   **Acct    **User**   **Public**
                                Mgr**      Mgr**       Mgr**      Mgr**              

   View Pending     **YES**    **NO**     **NO**      **NO**     **YES**    **NO**      **NO**
       Bills                                                                         

  Verify Supplier   **YES**    **NO**     **NO**      **NO**     **YES**    **NO**      **NO**
       Bill                                                                          

  Approve Payment   **YES**    **NO**     **NO**      **NO**     **YES**    **NO**      **NO**

   View Payment     **YES**    **NO**     **NO**      **NO**     **YES**    **NO**      **NO**
      History                                                                        

    View Vendor     **YES**    **NO**     **NO**      **NO**     **YES**    **NO**      **NO**
      Ledger                                                                         

      Export        **YES**    **NO**     **NO**      **NO**     **YES**    **NO**      **NO**
     Financial                                                                       
      Reports                                                                        

   View Accounts    **YES**    **NO**     **NO**      **NO**     **YES**    **NO**      **NO**
     Dashboard                                                                       
  --------------- ----------- --------- ----------- ----------- --------- ---------- ------------

**8. NAVIGATION MENU VISIBILITY MATRIX**

The following table defines which navigation menu items are visible to
each user role. Menu visibility is enforced client-side in the React
frontend via role-based conditional rendering, and server-side via RBAC
on all API calls.

+:--------------------------:+:----------:+:----------:+:----------:+:----------:+:----------:+:----------:+
| **Menu Item**              | **Admin**  | **Store    | **Kitchen  | **Canteen  | **Acct     | **Basic    |
|                            |            | Mgr**      | Mgr**      | Mgr**      | Mgr**      | User**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| **Main Navigation**                                                                                      |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Dashboard (Admin)          | **YES**    | **NO**     | **NO**     | **NO**     | **NO**     | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Store Dashboard            | **YES**    | **YES**    | **NO**     | **NO**     | **NO**     | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Kitchen Dashboard          | **YES**    | **NO**     | **YES**    | **NO**     | **NO**     | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Canteen Dashboard          | **YES**    | **NO**     | **NO**     | **YES**    | **NO**     | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Accounts Dashboard         | **YES**    | **NO**     | **NO**     | **NO**     | **YES**    | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Profile                    | **YES**    | **YES**    | **YES**    | **YES**    | **YES**    | **YES**    |
+----------------------------+------------+------------+------------+------------+------------+------------+
| **Store Sub-Menu**                                                                                       |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Store → Day Book           | **YES**    | **YES**    | **NO**     | **NO**     | **NO**     | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Store → Ledger             | **YES**    | **YES**    | **NO**     | **NO**     | **YES**    | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Store → PO Creation        | **YES**    | **YES**    | **NO**     | **NO**     | **NO**     | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Store → Challan            | **YES**    | **YES**    | **NO**     | **NO**     | **NO**     | **NO**     |
| (Packed/Received)          |            |            |            |            |            |            |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Store → Challan            | **YES**    | **YES**    | **NO**     | **NO**     | **NO**     | **NO**     |
| (Draft/Submitted/Approved) |            |            |            |            |            |            |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Store → Suppliers          | **YES**    | **YES**    | **NO**     | **NO**     | **YES**    | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Store → Item Master        | **YES**    | **YES**    | **NO**     | **NO**     | **NO**     | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| **Kitchen Sub-Menu**                                                                                     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Kitchen → Recipes          | **YES**    | **NO**     | **YES**    | **NO**     | **NO**     | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Kitchen → Production       | **YES**    | **NO**     | **YES**    | **NO**     | **NO**     | **NO**     |
| Orders                     |            |            |            |            |            |            |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Kitchen → Raw Material     | **YES**    | **NO**     | **YES**    | **NO**     | **NO**     | **NO**     |
| Stock                      |            |            |            |            |            |            |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Kitchen → Kitchen          | **YES**    | **NO**     | **YES**    | **NO**     | **NO**     | **NO**     |
| Transfers                  |            |            |            |            |            |            |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Kitchen → Kitchen Ledger   | **YES**    | **NO**     | **YES**    | **NO**     | **NO**     | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| **Canteen Sub-Menu**                                                                                     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Canteen → Menus            | **YES**    | **NO**     | **NO**     | **YES**    | **NO**     | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Canteen → Preparation      | **YES**    | **NO**     | **NO**     | **YES**    | **NO**     | **NO**     |
| Orders                     |            |            |            |            |            |            |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Canteen → Consumption      | **YES**    | **NO**     | **NO**     | **YES**    | **NO**     | **NO**     |
| Records                    |            |            |            |            |            |            |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Canteen → Wastage Records  | **YES**    | **NO**     | **NO**     | **YES**    | **NO**     | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Canteen → Daily Report     | **YES**    | **NO**     | **NO**     | **YES**    | **NO**     | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Canteen → Challan          | **YES**    | **NO**     | **NO**     | **YES**    | **NO**     | **NO**     |
| (Request/Transfer)         |            |            |            |            |            |            |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Canteen → Ledger           | **YES**    | **NO**     | **NO**     | **YES**    | **YES**    | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| **Accounts Sub-Menu (Planned)**                                                                          |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Accounts → Pending Bills   | **YES**    | **NO**     | **NO**     | **NO**     | **YES**    | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Accounts → Bill            | **YES**    | **NO**     | **NO**     | **NO**     | **YES**    | **NO**     |
| Verification               |            |            |            |            |            |            |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Accounts → Payment         | **YES**    | **NO**     | **NO**     | **NO**     | **YES**    | **NO**     |
| Approval                   |            |            |            |            |            |            |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Accounts → Payment History | **YES**    | **NO**     | **NO**     | **NO**     | **YES**    | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+
| Accounts → Vendor Ledger   | **YES**    | **NO**     | **NO**     | **NO**     | **YES**    | **NO**     |
+----------------------------+------------+------------+------------+------------+------------+------------+

**9. RBAC IMPLEMENTATION DETAILS**

**9.1 Spring Security Authorization**

Role-Based Access Control is implemented using Spring Security with
JWT-based stateless authentication. The following technical
specifications govern the RBAC implementation:

  ----------------------------- -------------------------------------------------------------
          **Component**                           **Implementation Detail**

   **JwtAuthenticationFilter**      Intercepts every incoming HTTP request (except public
                                 endpoints). Extracts JWT from Authorization: Bearer header.
                                Validates token signature, expiry, and blacklist status. Sets
                                          UserDetails as SecurityContext principal.

       **SecurityConfig**       Defines HttpSecurity rules. Public endpoints (auth, swagger)
                                use permitAll(). All other endpoints require authentication.
                                   CORS is disabled at service level; handled by gateway.

       **\@PreAuthorize**        Applied at method level on all controller methods. Example:
                                    \@PreAuthorize(\'hasRole(\"ADMIN\")\') for admin-only
                                                         endpoints.
                                 \@PreAuthorize(\'hasAnyRole(\"ADMIN\",\"STORE_MANAGER\")\')
                                                     for shared access.

    **Redis Blacklist Check**   JwtAuthenticationFilter checks Redis key blacklist:{jti} and
                                  blacklist:user:{userId} on every authenticated request. A
                                   match results in immediate 401 Unauthorized rejection.

          **Role Enum**                 Roles defined in Role.java enum: ROLE_ADMIN,
                                          ROLE_STORE_MANAGER, ROLE_KITCHEN_MANAGER,
                                   ROLE_CANTEEN_MANAGER, ROLE_ACCOUNT_MANAGER, ROLE_USER.

     **Token Invalidation**       On role change: blacklist:user:{userId} set with 24h TTL,
                                invalidating all sessions. User must re-login to receive new
                                                  token with updated role.

     **common-security JAR**          JwtService, JwtAuthenticationFilter, OtpService,
                                         RateLimiterService, TokenBlacklistService,
                                 GlobalExceptionHandler, and CorrelationIdFilter are shared
                                  via common-security dependency across all microservices.
  ----------------------------- -------------------------------------------------------------

**9.2 Frontend Role Enforcement**

  --------------------- -------------------------------------------------
      **Component**                 **Implementation Detail**

    **PrivateRoute**       React component wrapping all authenticated
                           routes. Checks Zustand auth store for valid
                         token. Redirects to /login if no token present.

      **RoleRoute**     React component for role-specific routes. Accepts
                        \'allowedRoles\' prop. Renders 403 Forbidden page
                         or redirects if user role not in allowed list.

   **roleRedirect.ts**      Utility function mapping role to default
                        dashboard route. Invoked after login. ROLE_ADMIN
                            → /dashboard/admin, ROLE_STORE_MANAGER →
                                     /dashboard/store, etc.

   **Navigation Menu**    Ant Design Sider/Menu component conditionally
                        renders menu items based on decoded JWT role from
                                         Zustand store.

  **Axios Interceptor** Attaches Authorization: Bearer {token} header to
                         all API calls. On 401 response, clears Zustand
                               auth store and redirects to /login.
  --------------------- -------------------------------------------------

**9.3 Permission Legend Summary**

  ------------ ------------- ----------------------------------- ---------
   **Symbol**   **Meaning**     **HTTP Response if Violated**     **Color
                                                                  Code**

    **YES**     Full Access       N/A --- access permitted         Green
                  Granted                                        

     **NO**      No Access     HTTP 403 Forbidden --- \'Access      Red
                                   Denied\' in ApiResponse       

    **OWN**     Own Records  HTTP 403 Forbidden if attempting to   Amber
                   Only        access another user\'s records    
  ------------ ------------- ----------------------------------- ---------

  ---------------- ---------------- ---------------- ----------------
  **Prepared By**  **Reviewed By**  **Approved By**      **Date**

  CMS Project Team     Solution     Project Sponsor     June 2026
                      Architect                      
  ---------------- ---------------- ---------------- ----------------
