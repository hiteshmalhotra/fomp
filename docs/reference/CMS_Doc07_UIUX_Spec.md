**CANTEEN MANAGEMENT SYSTEM (CMS)**

**UI/UX SPECIFICATION DOCUMENT**

Document No: CMS-UXS-007

Version: 1.0 \| Status: Draft \| Date: June 2026

  ---------------- ---------------- ---------------- -----------------
    **Version**        **Date**        **Author**     **Description**

        1.0           June 2026       CMS UX Team      Initial Draft
  ---------------- ---------------- ---------------- -----------------

**1. DESIGN SYSTEM FOUNDATION**

**1.1 Design Philosophy**

The CMS UI follows the principles of Clarity, Efficiency, and
Consistency. The interface is designed for operational users who
interact with it for 4--8 hours daily. Design decisions prioritize task
completion speed over aesthetics, scannable data tables over decorative
elements, and predictable interaction patterns over novelty. The UI must
feel familiar to users of enterprise tools like ERP systems.

**1.2 Color Palette**

  ---------------- ------------ ---------------------- -------------------
   **Color Role**  **Hex Code**  **Ant Design Token**       **Usage**

  **Primary Blue**   #1677FF         colorPrimary       Primary buttons,
                                                        active nav items,
                                                           links, key
                                                           highlights

   **Dark Navy**     #001529       Menu background     Sidebar navigation
                                                           background

     **Success       #52C41A         colorSuccess         Active status
      Green**                                            badges, success
                                                        toasts, positive
                                                             metrics

     **Warning       #FAAD14         colorWarning       Low stock alerts,
      Amber**                                            pending status
                                                        badges, warnings

   **Error Red**     #FF4D4F          colorError          Error toasts,
                                                        critical alerts,
                                                        negative status,
                                                         delete actions

   **Info Blue**     #1677FF          colorInfo           Info toasts,
                                                          informational
                                                             badges

       **Page        #F5F5F5        colorBgLayout       Main content area
    Background**                                           background

       **Card        #FFFFFF       colorBgContainer      Cards, tables,
    Background**                                          modals, forms

  **Table Header**   #FAFAFA        colorFillAlter      Table header rows

  **Border Color**   #D9D9D9     colorBorderSecondary  Table borders, card
                                                        borders, dividers

  **Text Primary**  #000000D9         colorText          Primary content
                                                         text, headings

       **Text       #00000073     colorTextSecondary    Placeholder text,
    Secondary**                                         labels, secondary
                                                              info

       **Text       #00000040     colorTextDisabled       Disabled form
     Disabled**                                         fields, read-only
                                                             labels
  ---------------- ------------ ---------------------- -------------------

**1.3 Typography**

  ---------------- --------------------- ---------- --------------------------------
    **Element**       **Font Family**     **Size /             **Usage**
                                          Weight**  

    **Page Title      -apple-system,     20px / 600    Page-level headings (e.g.,
       (H1)**       BlinkMacSystemFont,                   \'Purchase Orders\')
                       \'Segoe UI\'                 

  **Section Title    Same system font    16px / 600   Card titles, section headers
       (H2)**              stack                             within a page

   **Sub-section     Same system font    14px / 600 Sub-sections, form group labels
       (H3)**              stack                    

   **Body Text**     Same system font    14px / 400 Table cell content, description
                           stack                           text, form values

     **Label /       Same system font    12px / 400 Form field labels, table column
     Caption**             stack                          headers, timestamps

      **Code /         Courier New,      13px / 400   IDs, reference numbers, API
    Monospace**          monospace                       paths in documentation

  **Button Text**    Same system font    14px / 400        All button labels
                           stack                    

   **Badge Text**    Same system font    12px / 500    Status badges, count chips
                           stack                    
  ---------------- --------------------- ---------- --------------------------------

**1.4 Component Library --- Ant Design 5.x**

All UI components are sourced from Ant Design 5.x. The following
components are used across the CMS:

  ----------------- -------------------------------------------------
    **Component**                   **Usage in CMS**

  **Layout (Sider,   Main app shell. Sider = role-aware navigation.
       Header,      Header = breadcrumb + user avatar. Content = page
     Content)**                           area.

      **Menu**         Role-filtered navigation sidebar. Supports
                    multi-level (submenu for Store, Kitchen, Canteen
                                        modules).

      **Table**      All data listing screens. Supports pagination,
                        sorting, row selection, expandable rows.

      **Form /      All create/edit forms. Input, Select, DatePicker,
     Form.Item**       TimePicker, InputNumber, TextArea, Switch.

     **Button**        Primary (main action), Default (secondary),
                    Danger (delete), Link (navigation), Icon button.

      **Modal**        Confirmations (delete, role change, submit
                        report), create forms within list pages.

     **Drawer**     Detail panels (e.g., PO detail from list), filter
                                    panels on mobile.

      **Tabs**        Sub-navigation within screens (e.g., Challan:
                               Outgoing / Incoming tabs).

      **Card**       Dashboard KPI cards, profile card, detail info
                                         panels.

   **Tag / Badge**      Status indicators (PO status, user role,
                            active/inactive, service health).

      **Alert**        Page-level warnings (e.g., negative closing
                              stock, ingredient shortage).

       **Toast       Success/error notifications for API responses.
     (message)**    

   **Breadcrumb**    Navigation hierarchy indicator in page header.

   **DatePicker /     Date filters on list screens, date fields in
    RangePicker**                        forms.

     **Select**       Dropdowns for supplier, item, location, role,
                                     status filters.

   **InputNumber**      Quantity, price, and numeric inputs with
                                min/max/step constraints.

    **Statistic**            KPI card numbers on dashboards.

    **Timeline**     Challan/production order status history panel.

   **Popconfirm**      Inline confirmation for destructive actions
                       (delete, status change) without full modal.

     **Tooltip**         Help text on form fields, icon buttons.

    **Skeleton**    Loading state placeholder for dashboard cards and
                                     table content.
  ----------------- -------------------------------------------------

**1.5 Spacing & Layout Grid**

  ---------------- -------------------------------------------------
      **Rule**                     **Specification**

   **Base Unit**    8px --- all spacing values are multiples of 8px

  **Page Padding**   24px (top, sides) --- the Ant Design standard
                                    content padding

  **Card Padding** 24px internal padding on all dashboard and detail
                                         cards

    **Table Row     54px default (Ant Design middle density); 38px
      Height**                    for compact tables

    **Form Field     24px vertical gap between Form.Item elements
     Spacing**     

      **Button       8px between adjacent buttons in action groups
     Spacing**     

     **Section     32px vertical margin between major page sections
     Spacing**     

     **Sidebar      256px expanded; 80px collapsed (icon-only mode)
      Width**      

      **Header                        64px fixed
      Height**     

     **Minimum     1024px; horizontal scroll for narrower viewports
  Content Width**  
  ---------------- -------------------------------------------------

**1.6 Responsive Behaviour**

  ---------------- -------------- ---------------------------------------
   **Breakpoint**     **Width                  **Behaviour**
                      Range**     

     **Desktop        ≥ 1280px       Full sidebar expanded. All table
    (Primary)**                    columns visible. Multi-column forms.

     **Laptop**     1024--1279px   Sidebar expanded. Some table columns
                                   may truncate. Single-column forms on
                                              narrow screens.

      **Tablet      768--1023px   Sidebar collapses to icon-only. Tables
      (Limited                          scroll horizontally. Forms
     Support)**                               single-column.

   **Mobile (Not      \< 768px    Not supported in Phase 1. Redirects to
    Supported)**                     \'Please use a desktop browser\'
                                                 message.
  ---------------- -------------- ---------------------------------------

**1.7 Accessibility Guidelines**

  ------------------ -------------------------------------------------
    **Guideline**                    **Specification**

  **WCAG Standard**         WCAG 2.1 Level AA compliance target

  **Color Contrast** Minimum 4.5:1 contrast ratio for normal text; 3:1
                             for large text and UI components

      **Keyboard     All interactive elements (buttons, inputs, table
     Navigation**         rows, dropdowns) reachable via Tab key.
                                 Enter/Space to activate.

       **Focus        Visible focus ring on all interactive elements.
     Indicators**     Do not suppress browser default focus outline.

   **ARIA Labels**      All icon-only buttons must have aria-label.
                      Tables must have aria-label or caption. Modals
                                     must trap focus.

       **Error       Form errors must not rely on color alone; include
   Identification**              icon + text description.

   **Screen Reader      Ant Design components include ARIA roles by
      Support**         default. Custom components must follow ARIA
                                   authoring practices.

  **Status Badges**     Status badges use both color and text label
                     (never color alone). E.g., green \'ACTIVE\', red
                                       \'INACTIVE\'.
  ------------------ -------------------------------------------------

**2. GLOBAL APPLICATION LAYOUT**

**2.1 Application Shell Wireframe**

The CMS uses a fixed sidebar navigation layout (Ant Design Layout with
Sider). The sidebar is role-aware and only renders menu items the
authenticated user can access.

+-----------------------------------------------------------------+
| ┌─────────────────────────────────────────────────────────────┐ |
|                                                                 |
| │ HEADER (height: 64px) │                                       |
|                                                                 |
| │ \[CMS Logo\] \[Breadcrumb: Dashboard \> Store \> PO List\]    |
| \[User Avatar ▼\] │                                             |
|                                                                 |
| ├───────────────┬─────────────────────────────────────────────┤ |
|                                                                 |
| │ SIDER │ CONTENT AREA │                                        |
|                                                                 |
| │ (256px) │ (flex-grow, min-width: 768px) │                     |
|                                                                 |
| │ │ │                                                           |
|                                                                 |
| │ \[Dashboard\] │ PAGE TITLE + ACTION BUTTONS │                 |
|                                                                 |
| │ \[Store ▼\] │ ───────────────────────────── │                 |
|                                                                 |
| │ Day Book │ │                                                  |
|                                                                 |
| │ Ledger │ FILTERS / SEARCH BAR │                               |
|                                                                 |
| │ PO Create │ ───────────────────────────── │                   |
|                                                                 |
| │ Challan │ │                                                   |
|                                                                 |
| │ \[Kitchen ▼\] │ DATA TABLE / FORM / DASHBOARD WIDGETS │       |
|                                                                 |
| │ \[Canteen ▼\] │ │                                             |
|                                                                 |
| │ \[Accounts\] │ │                                              |
|                                                                 |
| │ │ PAGINATION │                                                |
|                                                                 |
| │ ─────────── │ │                                               |
|                                                                 |
| │ \[Profile\] │ │                                               |
|                                                                 |
| │ \[Logout\] │ │                                                |
|                                                                 |
| └───────────────┴─────────────────────────────────────────────┘ |
|                                                                 |
| FOOTER (12px text): CMS v1.0 \| © 2026 \| Support               |
+-----------------------------------------------------------------+

**2.2 Navigation Behaviour Rules**

- Active menu item: highlighted with primary blue background, white
  text, left border accent.

- Submenu: auto-expands on selection of any child item. Collapses when
  another top-level item is clicked.

- Sidebar collapse: click hamburger icon in header to collapse to 80px
  icon-only mode. Hover to show tooltip with menu item name.

- Breadcrumb: max 3 levels visible. Overflow shows ellipsis. Each
  breadcrumb item is a clickable link.

- User dropdown (header): shows Name, Role badge, Go to Profile link,
  Logout button.

- Logout: calls POST /api/auth/logout → clears Zustand store → navigates
  to /login.

**2.3 Common Page Patterns**

  ---------------- -------------------------------------------------
    **Pattern**                    **Specification**

    **List Page     Page Title + Primary Action Button (top right).
     Pattern**       Filter bar below title. Ant Design Table with
                      pagination. Row click = navigate to detail.
                    Inline actions (edit, delete) in last column as
                              icon buttons with Tooltip.

   **Create/Edit   Page Title (\'Create Purchase Order\' or \'Edit:
   Form Pattern**    PO-2024-001\'). Form fields in single column
                    (narrow) or two columns (wide). Required fields
                      marked with red asterisk. Action buttons at
                   bottom: Primary (\'Save\'), Default (\'Cancel\').
                         Cancel navigates back without saving.

   **Detail Page    Page Title + Status badge (top). Info card grid
     Pattern**      (key-value pairs). Related data section (e.g.,
                     line items table). Action buttons relevant to
                      current status. Timeline/history section at
                                        bottom.

    **Dashboard          KPI cards row (4 across on desktop).
     Pattern**      Alert/highlight section. Data tables or feeds.
                   All cards are clickable and navigate to full list
                                       screens.

   **Confirmation  Ant Design Modal. Title: \'Confirm \[Action\]\'.
  Modal Pattern**   Body: plain English explanation of consequence.
                   Two buttons: Cancel (default) and Confirm (danger
                   for destructive, primary for neutral). Enter key
                     does NOT trigger confirm (prevents accidental
                                       submit).
  ---------------- -------------------------------------------------

**3. AUTHENTICATION SCREENS --- UI SPECIFICATION**

**3.1 Login Page (AUTH-001)**

+-----------------------------------------------------------------+
| ┌──────────────────────────────────────────────┐                |
|                                                                 |
| │ │                                                             |
|                                                                 |
| │ \[CMS LOGO + APP NAME\] │                                     |
|                                                                 |
| │ Canteen Management System │                                   |
|                                                                 |
| │ │                                                             |
|                                                                 |
| │ ┌────────────────────────────────────────┐ │                  |
|                                                                 |
| │ │ Email Address │ │                                           |
|                                                                 |
| │ │ \[email@example.com \] │ │                                  |
|                                                                 |
| │ │ │ │                                                         |
|                                                                 |
| │ │ Password │ │                                                |
|                                                                 |
| │ │ \[•••••••••••••••••• 👁\] │ │                                |
|                                                                 |
| │ │ │ │                                                         |
|                                                                 |
| │ │ \[ LOG IN (Primary) \] │ │                                  |
|                                                                 |
| │ │ │ │                                                         |
|                                                                 |
| │ │ Forgot your password? │ │                                   |
|                                                                 |
| │ └────────────────────────────────────────┘ │                  |
|                                                                 |
| │ │                                                             |
|                                                                 |
| └──────────────────────────────────────────────┘                |
|                                                                 |
| Background: gradient #001529 → #1677FF                          |
+-----------------------------------------------------------------+

  --------------- --------------------------------------------------
  **Layout**      Centered login card on full-screen background.
                  Card width: 400px. Vertically centered with
                  padding-top: 120px.

  **Logo**        CMS text logo (or SVG). App name below in 18px
                  font. Both centered.

  **Email Field** Ant Design Input with prefix icon (MailOutlined).
                  Placeholder: \'Enter your email\'. Type: email.

  **Password      Ant Design Input.Password with visibility toggle
  Field**         (eye icon). Placeholder: \'Enter your password\'.

  **Login         Full-width primary button. Label: \'Log In\'.
  Button**        Loading spinner replaces text during API call.
                  Disabled while loading.

  **Forgot        Link below button. Text: \'Forgot your password?\'
  Password**      Right-aligned. Navigates to AUTH-002.

  **Error         Ant Design Alert (type=\'error\') above the form
  Display**       on API error. Red background. Dismissible.

  **Keyboard**    Tab order: Email → Password → Login Button. Enter
                  key in Password field submits form.

  **Validation    Validate email format on blur. Validate password
  Timing**        (non-empty) on submit.

  **Rate Limit    After 5 failed attempts: button disabled with
  UI**            countdown timer (\'Try again in 14:32\').
  --------------- --------------------------------------------------

**3.2 Forgot Password Page (AUTH-002)**

+-----------------------------------------------------------------+
| ┌──────────────────────────────────────────────┐                |
|                                                                 |
| │ ← Back to Login │                                             |
|                                                                 |
| │ │                                                             |
|                                                                 |
| │ Reset Password │                                              |
|                                                                 |
| │ Enter your email to receive an OTP │                          |
|                                                                 |
| │ │                                                             |
|                                                                 |
| │ Email Address │                                               |
|                                                                 |
| │ \[email@example.com \] │                                      |
|                                                                 |
| │ │                                                             |
|                                                                 |
| │ \[ SEND OTP (Primary button) \] │                             |
|                                                                 |
| │ │                                                             |
|                                                                 |
| │ ✅ \[SUCCESS STATE\] │                                        |
|                                                                 |
| │ OTP sent! Check your email. │                                 |
|                                                                 |
| │ Didn\'t receive it? Resend OTP (disabled 57s)│                |
|                                                                 |
| │ │                                                             |
|                                                                 |
| └──────────────────────────────────────────────┘                |
+-----------------------------------------------------------------+

  --------------- --------------------------------------------------
  **Success       After submit: form hides; success message shown
  State**         with green checkmark icon. Resend OTP link appears
                  with 60-second countdown.

  **Resend        60-second timer after send. Resend link disabled
  Countdown**     during timer. Re-enabled after. Max 3 total sends
                  per session.

  **Email         System always returns success even if email not
  Behavior**      found (to prevent email enumeration). UI always
                  shows \'Check your email\' message.
  --------------- --------------------------------------------------

**3.3 Reset Password Page (AUTH-003)**

+-----------------------------------------------------------------+
| ┌──────────────────────────────────────────────┐                |
|                                                                 |
| │ ← Back │                                                      |
|                                                                 |
| │ │                                                             |
|                                                                 |
| │ Set New Password │                                            |
|                                                                 |
| │ │                                                             |
|                                                                 |
| │ Email Address (read-only if pre-filled) │                     |
|                                                                 |
| │ \[email@example.com \] │                                      |
|                                                                 |
| │ │                                                             |
|                                                                 |
| │ OTP Code ⏳ Expires in 4:32 │                                 |
|                                                                 |
| │ \[ □ □ □ □ □ □ \] 6-digit OTP │                               |
|                                                                 |
| │ │                                                             |
|                                                                 |
| │ New Password │                                                |
|                                                                 |
| │ \[•••••••••••• 👁\] │                                          |
|                                                                 |
| │ ████░░░░ Password strength: Medium │                          |
|                                                                 |
| │ │                                                             |
|                                                                 |
| │ Confirm New Password │                                        |
|                                                                 |
| │ \[•••••••••••• 👁\] │                                          |
|                                                                 |
| │ │                                                             |
|                                                                 |
| │ \[ RESET PASSWORD (Primary) \] │                              |
|                                                                 |
| │ │                                                             |
|                                                                 |
| └──────────────────────────────────────────────┘                |
+-----------------------------------------------------------------+

  --------------- --------------------------------------------------
  **OTP Input**   6-character input (Ant Design Input with
                  maxLength=6). Numeric only. Auto-advance when 6
                  digits entered.

  **OTP Expiry    Countdown from 5:00 shown in amber. At 0:00: OTP
  Timer**         expired warning, resend link active.

  **Password      Live password strength indicator bar
  Strength**      (Weak/Medium/Strong) below new password field.
                  Based on length, mixed chars, special chars.

  **Confirm       Real-time validation: shows checkmark when Confirm
  Match**         Password matches New Password. Error if mismatch
                  on blur.
  --------------- --------------------------------------------------

**4. ADMIN MODULE --- UI SPECIFICATION**

**4.1 Admin Dashboard (ADMIN-001)**

+----------------------------------------------------------------------+
| ┌─────────────────────────────────────────────────────────────────┐  |
|                                                                      |
| │ Admin Dashboard \[↻ Refresh\] │                                    |
|                                                                      |
| ├──────────────┬────────────────┬──────────────┬──────────────────┤  |
|                                                                      |
| │ 👥 USERS │ ✅ SERVICES │ 📋 PEND. PO │ 🔔 ALERTS │                 |
|                                                                      |
| │ Total: 48 │ 8 / 9 UP │ 3 Pending │ 2 Low Stock │                   |
|                                                                      |
| │ Active: 42 │ 1 DOWN ⚠ │ ────────── │ ────────────── │              |
|                                                                      |
| │ Inactive: 6 │ ──────────── │ │ │                                   |
|                                                                      |
| ├──────────────┴────────────────┴──────────────┴──────────────────┤  |
|                                                                      |
| │ SYSTEM HEALTH │                                                    |
|                                                                      |
| │ Service Port Status Response Last Checked │                        |
|                                                                      |
| │ user-service 8081 ✅ UP 42ms 14:32:01 │                            |
|                                                                      |
| │ store-service 8082 ✅ UP 38ms 14:32:01 │                           |
|                                                                      |
| │ kitchen-service 8084 ✅ UP 51ms 14:32:01 │                         |
|                                                                      |
| │ account-service 8087 ❌ DOWN - 14:32:01 │                          |
|                                                                      |
| ├──────────────────────────────────────────────────────────────────┤ |
|                                                                      |
| │ USER MANAGEMENT (Recent) \[View All Users →\] │                    |
|                                                                      |
| │ Name Email Role Status Actions │                                   |
|                                                                      |
| │ Sunita Sharma sunita@org.com Store Mgr Active \[⚙\] \[🗑\] │        |
|                                                                      |
| │ Vikram Nair vikram@org.com Kitchen Mgr Active \[⚙\] \[🗑\] │        |
|                                                                      |
| └──────────────────────────────────────────────────────────────────┘ |
+----------------------------------------------------------------------+

  ------------------ --------------------------------------------------
  **KPI Cards**      4-column grid on desktop. Each card: icon (top),
                     metric title, large number, sub-metrics below.
                     Clickable to navigate to detail.

  **System Health    Embedded table (not paginated, max 10 rows).
  Table**            Status shown as icon + text. DOWN services
                     highlighted with red row background.

  **Auto-Refresh**   Every 60 seconds, all API calls re-fired. Refresh
                     button triggers immediate reload. Spinner shown
                     during refresh.

  **Recent Users     Shows last 5 users by createdAt. \'View All\' link
  Table**            navigates to full ADMIN-002.
  ------------------ --------------------------------------------------

**4.2 User Management List (ADMIN-002)**

+---------------------------------------------------------------------+
| ┌─────────────────────────────────────────────────────────────────┐ |
|                                                                     |
| │ User Management \[+ Create User\] │                               |
|                                                                     |
| │ \[🔍 Search name or email \] \[Role ▼\] \[Status ▼\] \[Export     |
| CSV\] │                                                             |
|                                                                     |
| ├────────────┬──────────────────┬──────────┬────────┬────────────┤  |
|                                                                     |
| │ Name │ Email │ Role │ Status │ Actions │                          |
|                                                                     |
| ├────────────┼──────────────────┼──────────┼────────┼────────────┤  |
|                                                                     |
| │ Sunita S. │ sunita@org.com │ STORE MGR│ ✅ ACT │ \[⚙\]\[🗑\] │     |
|                                                                     |
| │ Vikram N. │ vikram@org.com │ KIT MGR │ ✅ ACT │ \[⚙\]\[🗑\] │      |
|                                                                     |
| │ Priya M. │ priya@org.com │ CNT MGR │ ❌ INA │ \[⚙\]\[🗑\] │        |
|                                                                     |
| ├────────────┴──────────────────┴──────────┴────────┴────────────┤  |
|                                                                     |
| │ \< Previous Page 1 of 4 Next \> Showing 1--20 of 48 │             |
|                                                                     |
| └─────────────────────────────────────────────────────────────────┘ |
+---------------------------------------------------------------------+

  ---------------- --------------------------------------------------
  **Search         300ms debounce on search input. Minimum 2
  Debounce**       characters before API call. Clear \'x\' button on
                   search field.

  **Role Badge     ADMIN: red. STORE_MANAGER: blue. KITCHEN_MANAGER:
  Colors**         green. CANTEEN_MANAGER: orange. ACCOUNT_MANAGER:
                   purple. USER: gray.

  **Status Badge** ACTIVE: green tag. INACTIVE: gray tag.

  **Action         Settings icon (⚙) → ADMIN-003 detail. Trash icon
  Buttons**        (🗑) → Popconfirm \'Delete user? This will
                   deactivate the account.\' Yes (danger) / No
                   (default).

  **Pagination**   Server-side pagination. 20 per page default. Ant
                   Design Pagination component at bottom.

  **Export**       Exports all filtered users (not just current page)
                   as CSV. Includes: Name, Email, Role, Status, Last
                   Login, Created At.
  ---------------- --------------------------------------------------

**5. STORE MODULE --- UI SPECIFICATION**

**5.1 Purchase Order Create (STORE-007)**

+---------------------------------------------------------------------+
| ┌─────────────────────────────────────────────────────────────────┐ |
|                                                                     |
| │ Create Purchase Order │                                           |
|                                                                     |
| │ Breadcrumb: Store \> Purchase Orders \> Create │                  |
|                                                                     |
| ├─────────────────────────────────────────────────────────────────┤ |
|                                                                     |
| │ Supplier \* \[Select Supplier ▼\] │                               |
|                                                                     |
| │ Store Location \* \[Select Location ▼\] │                         |
|                                                                     |
| │ Expected Delivery \* \[📅 2026-07-15\] Notes: \[ \] │             |
|                                                                     |
| ├──────────┬──────────────┬───────┬──────────────┬───────┬──────┤   |
|                                                                     |
| │ \# │ Item \* │ Unit │ Qty \* │ Price │ Total│                     |
|                                                                     |
| ├──────────┼──────────────┼───────┼──────────────┼───────┼──────┤   |
|                                                                     |
| │ 1 │ \[Rice ▼\] │ kg │ \[ 500 \] │ 45.00 │22500 │                  |
|                                                                     |
| │ 2 │ \[Dal ▼\] │ kg │ \[ 200 \] │ 90.00 │18000 │                   |
|                                                                     |
| │ \[+ Add Item\] │                                                  |
|                                                                     |
| ├─────────────────────────────────────────────────────────────────┤ |
|                                                                     |
| │ Order Total: ₹40,500 │                                            |
|                                                                     |
| ├─────────────────────────────────────────────────────────────────┤ |
|                                                                     |
| │ \[Cancel\] \[Save as Draft\] \[Send PO →\] │                      |
|                                                                     |
| └─────────────────────────────────────────────────────────────────┘ |
+---------------------------------------------------------------------+

  ---------------- --------------------------------------------------
  **Supplier       On supplier change: auto-loads supplier items for
  Select**         item dropdown and pre-fills unit price. Loading
                   spinner in dropdown during fetch.

  **Item           Searchable select. Filtered to active items. On
  Dropdown**       item select: auto-fills Unit (read-only) and Unit
                   Price from supplier_items (editable).

  **Price          Unit price pre-filled from supplier-items but
  Editable**       editable. Changed price highlights in amber.

  **Line Total**   Calculated client-side: Qty × Unit Price. Updates
                   on keystroke. Order Total = sum of all line
                   totals.

  **Add Item Row** Clicking \'+ Add Item\' appends a new empty row.
                   Remove icon at end of each row (except first).

  **Save as        Saves with status DRAFT. Redirects to STORE-008
  Draft**          detail page. No email sent.

  **Send PO**      Saves and transitions to SENT. Shows confirmation
                   modal: \'Send this PO to \[Supplier\]? An email
                   notification will be sent.\' Then redirects to
                   detail.

  **Validation**   Supplier, Location, Delivery Date: required before
                   send. Each item row: Item and Qty required. Qty \>
                   0. Price \> 0.
  ---------------- --------------------------------------------------

**5.2 Transfer Challan Detail (STORE-011)**

+---------------------------------------------------------------------+
| ┌─────────────────────────────────────────────────────────────────┐ |
|                                                                     |
| │ Transfer Challan: CH-2024-0042 \[DISPATCHED ●\] │                 |
|                                                                     |
| │ Source: Central Store → Destination: Kitchen Block A │            |
|                                                                     |
| ├─────────────────────────────────────────────────────────────────┤ |
|                                                                     |
| │ CHALLAN DETAILS │                                                 |
|                                                                     |
| │ Created: 14 Jun 2026 10:30 \| Dispatched: 14 Jun 2026 15:00 │     |
|                                                                     |
| │ Created By: Sunita Sharma \| Approved By: Admin (Rajesh K.) │     |
|                                                                     |
| ├──────────────────┬────────────┬───────────────┬─────────────────┤ |
|                                                                     |
| │ Item │ Ordered Qty│ Dispatched Qty│ Received Qty │                |
|                                                                     |
| ├──────────────────┼────────────┼───────────────┼─────────────────┤ |
|                                                                     |
| │ Rice (kg) │ 100 │ 100 │ - │                                       |
|                                                                     |
| │ Dal (kg) │ 50 │ 48 │ - │                                          |
|                                                                     |
| ├──────────────────┴────────────┴───────────────┴─────────────────┤ |
|                                                                     |
| │ STATUS TIMELINE │                                                 |
|                                                                     |
| │ ● DRAFT (Jun 14, 09:00, Sunita) │                                 |
|                                                                     |
| │ ● SUBMITTED (Jun 14, 09:15, Sunita) │                             |
|                                                                     |
| │ ● APPROVED (Jun 14, 10:00, Admin) │                               |
|                                                                     |
| │ ● PACKING (Jun 14, 11:00, Sunita) │                               |
|                                                                     |
| │ ● DISPATCHED (Jun 14, 15:00, Sunita) │                            |
|                                                                     |
| │ ○ IN_TRANSIT │                                                    |
|                                                                     |
| │ ○ RECEIVED │                                                      |
|                                                                     |
| │ ○ VERIFIED │                                                      |
|                                                                     |
| │ \[Mark IN_TRANSIT →\] │                                           |
|                                                                     |
| └─────────────────────────────────────────────────────────────────┘ |
+---------------------------------------------------------------------+

  --------------- --------------------------------------------------
  **Status        Ant Design Timeline component. Completed steps:
  Timeline**      filled circle + timestamp + user. Future steps:
                  hollow circle. Current step highlighted in blue.

  **Action        Only the NEXT valid action button is shown. Label
  Button**        dynamically set: \'Mark In Transit\', \'Record
                  Receipt\', \'Verify\'. Position: bottom right.

  **Receive       On \'Record Receipt\' click: modal opens with
  Modal**         actual received qty inputs per line item.
                  Pre-filled with dispatched qty. User edits if
                  shortage. Submit records receipt.

  **Shortage      If received \< dispatched for any item: amber
  Detection**     warning row in receipt table. On save: shortage
                  alert Kafka event published.
  --------------- --------------------------------------------------

**6. KITCHEN MODULE --- UI SPECIFICATION**

**6.1 Production Order Detail & Log (KTCHN-007)**

+---------------------------------------------------------------------+
| ┌─────────────────────────────────────────────────────────────────┐ |
|                                                                     |
| │ Production Order: PO-K-2024-0018 \[IN_PROGRESS ●\] │              |
|                                                                     |
| │ Recipe: Chapati Dough \| Target: 200kg \| Kitchen: Block A │      |
|                                                                     |
| ├─────────────────────────────────────────────────────────────────┤ |
|                                                                     |
| │ INGREDIENT CONSUMPTION LOG │                                      |
|                                                                     |
| ├───────────────────┬─────────┬──────────────┬────────────────────┤ |
|                                                                     |
| │ Ingredient │ Req Qty │ Actual Qty \* │ Wastage (kg) │             |
|                                                                     |
| ├───────────────────┼─────────┼──────────────┼────────────────────┤ |
|                                                                     |
| │ Wheat Flour (kg) │ 210 │ \[ 208 \] │ \[ 2 \] │                    |
|                                                                     |
| │ Salt (kg) │ 2.1 │ \[ 2 \] │ \[ 0.1 \] │                           |
|                                                                     |
| │ Water (litre) │ 105 │ \[ 103 \] │ \[ 2 \] │                       |
|                                                                     |
| ├───────────────────┴─────────┴──────────────┴────────────────────┤ |
|                                                                     |
| │ Actual Yield (kg): \[ 196 \] Notes: \[Slight dry dough\] │        |
|                                                                     |
| │ │                                                                 |
|                                                                     |
| │ \[Cancel Order\] \[Save Log\] \[✅ Complete Production\] │        |
|                                                                     |
| ├─────────────────────────────────────────────────────────────────┤ |
|                                                                     |
| │ BATCH DISTRIBUTION (appears on Complete) │                        |
|                                                                     |
| │ Distribute 196kg to: │                                            |
|                                                                     |
| │ Canteen A: \[ 80 \] Canteen B: \[ 76 \] Retain: \[ 40 \] │        |
|                                                                     |
| │ Total Distributed: 196kg ✅ │                                     |
|                                                                     |
| │ \[Confirm Distribution\] │                                        |
|                                                                     |
| └─────────────────────────────────────────────────────────────────┘ |
+---------------------------------------------------------------------+

  ---------------- --------------------------------------------------
  **Actual Qty     InputNumber. Min: 0. Max: Required Qty × 2 (soft
  Fields**         cap, shows warning beyond required). Step: 0.1 for
                   decimal units.

  **Yield Input**  InputNumber. Cannot exceed Target × 1.5 (hard
                   cap). Below target shows amber warning \'Yield
                   below target\'.

  **Complete       Triggers save + status change. On success: batch
  Button**         distribution panel slides in (or modal opens).
                   Cannot close without distributing.

  **Distribution   One input per canteen (fetched from
  Panel**          canteen_transfer_routes). Total Distributed shown
                   as running sum. Error if total \> yield.
                   \'Retain\' = kept in kitchen stock.

  **Save Log**     Saves log entries without completing. Useful for
                   mid-production state saves.

  **Cancel Order** Popconfirm: \'Cancel this production order? This
                   cannot be undone.\' Cancels order, does not deduct
                   stock.
  ---------------- --------------------------------------------------

**7. CANTEEN MODULE --- UI SPECIFICATION**

**7.1 Daily Report (CNTN-011)**

+---------------------------------------------------------------------+
| ┌─────────────────────────────────────────────────────────────────┐ |
|                                                                     |
| │ Daily Report \[NOT SUBMITTED ●\]│                                 |
|                                                                     |
| │ Date: \[📅 25 Jun 2026\] Canteen: Block A (auto) │                |
|                                                                     |
| ├───────────────┬──────────┬──────────┬──────────┬───────┬────────┤ |
|                                                                     |
| │ Menu Item │ Open. │ Received │ Prepared │Consum.│ Closing│        |
|                                                                     |
| │ │ Stock │ Transfer │ Today │+Waste │ Stock │                      |
|                                                                     |
| ├───────────────┼──────────┼──────────┼──────────┼───────┼────────┤ |
|                                                                     |
| │ Chapati │ 20 │ 80 │ 0 │ 95 │ 5 │                                  |
|                                                                     |
| │ Dal Fry │ 5 │ 0 │ 40 bowls │ 42 │ 3 │                             |
|                                                                     |
| │ Rice │ 10 kg │ 15 kg │ 0 │ 24 kg │ 1 kg │                         |
|                                                                     |
| ├───────────────┴──────────┴──────────┴──────────┴───────┴────────┤ |
|                                                                     |
| │ ⚠ Rice closing stock = 1 kg. Confirm before submit. │             |
|                                                                     |
| │ │                                                                 |
|                                                                     |
| │ Remarks: \[Today\'s service was smooth. Chapati was fast-moving\] |
| │                                                                   |
|                                                                     |
| │ │                                                                 |
|                                                                     |
| │ \[← Back\] \[Submit Daily Report →\] │                            |
|                                                                     |
| └─────────────────────────────────────────────────────────────────┘ |
|                                                                     |
| APPROVED STATE:                                                     |
|                                                                     |
| ┌─────────────────────────────────────────────────────────────────┐ |
|                                                                     |
| │ Daily Report --- 24 Jun 2026 \[APPROVED ✅\] │                    |
|                                                                     |
| │ Approved by: Rajesh Kumar (Admin) at 23:15 │                      |
|                                                                     |
| │ \[Read-only table --- same layout\] │                             |
|                                                                     |
| │ \[Export PDF\] │                                                  |
|                                                                     |
| └─────────────────────────────────────────────────────────────────┘ |
+---------------------------------------------------------------------+

  --------------------- --------------------------------------------------
  **Auto-Population**   All values auto-populated from: consumption
                        records, wastage records, preparation orders, and
                        canteen transfers for the selected date. Read-only
                        cells --- no manual entry.

  **Closing Stock       Closing = Opening + Received + Prepared -
  Calculation**         Consumed - Wasted. Calculated client-side in
                        real-time as underlying records are entered during
                        the day.

  **Negative Closing    If any item shows negative closing stock: amber
  Warning**             Alert banner at top. Submit button still available
                        but requires acknowledgment via checkbox \'I
                        confirm the data is correct\'.

  **Submit              Confirmation modal: \'Submit daily report for 25
  Confirmation**        Jun 2026? Once submitted, you cannot edit without
                        Admin rejection.\' Two buttons: Cancel, Submit.

  **After Submit**      Page refreshes showing SUBMITTED state. All table
                        cells read-only. Submit button replaced with
                        \'Report Submitted\' info text.

  **Admin               Admin sees same page with Approve and Reject
  Approve/Reject**      buttons. Reject shows modal for rejection reason
                        (required field). Rejection unlocks editing for
                        canteen manager.

  **Export PDF**        Available on APPROVED reports. Generated
                        server-side with organization header, manager
                        name, approval details. Downloads as PDF.
  --------------------- --------------------------------------------------

**8. FORM VALIDATION & ERROR STANDARDS**

**8.1 Validation Timing Rules**

  ---------------- -------------------------------------------------
      **Rule**                     **Specification**

     **On Blur      Validate individual fields when user leaves the
    Validation**   field (blur event). Show inline error immediately
                                   below the field.

    **On Submit      Validate all fields on form submit. Scroll to
    Validation**         first error field. Focus error field.

    **Real-time       Password strength, confirm password match,
    Validation**      character count --- update in real-time on
                                      keystroke.

   **Server-side   Map API error codes to field-level or form-level
      Errors**       messages. Field errors shown inline; general
                          errors shown as Alert at form top.

      **Error      Field error clears as soon as user starts typing
     Clearing**    (on change). Error does not re-appear until next
                                    blur or submit.
  ---------------- -------------------------------------------------

**8.2 Standard Error Messages**

  ---------------- --------------------- ---------------------------
    **Scenario**       **HTTP Code**           **UI Message**

  **Required field   400 (client-side)       \'\[Field Name\] is
      empty**                                    required\'

  **Invalid email    400 (client-side)     \'Please enter a valid
      format**                                 email address\'

   **Password too    400 (client-side)   \'Password must be at least
      short**                                  8 characters\'

     **Password      400 (client-side)   \'Passwords do not match\'
     mismatch**                          

     **Invalid              401              \'Invalid email or
   credentials**                            password. Please try
                                                  again.\'

     **Account              401          \'Your account is disabled.
     inactive**                              Please contact the
                                              administrator.\'

   **Unauthorized           403               \'You do not have
      action**                           permission to perform this
                                                  action.\'

   **Resource not           404           \'The requested resource
      found**                                 was not found.\'

    **Duplicate             409          \'\[Field\] already exists.
   (email/code)**                          Please use a different
                                                  value.\'

    **Rate limit            429          \'Too many attempts. Please
     exceeded**                           wait \[X\] seconds before
                                               trying again.\'

  **Server error**          500           \'Something went wrong on
                                          our end. Please try again
                                            or contact support.\'

     **Network         Network Error     \'Unable to connect to the
     timeout**                            server. Please check your
                                           internet connection.\'
  ---------------- --------------------- ---------------------------

**8.3 Loading State Standards**

  ---------------- -------------------------------------------------
    **Context**                  **Loading Behaviour**

   **Page Initial  Ant Design Skeleton component for table rows and
       Load**      card placeholders. Shown for up to 3 seconds; if
                             data not loaded, show error.

    **Button API       Button shows loading spinner. Button text
       Call**      remains. Button and adjacent buttons disabled. No
                                  page-level spinner.

    **Table Data     Spinning overlay on the table only (not whole
     Refresh**      page). Other page elements remain interactive.

  **Form Submit**    Submit button disabled + spinner. Other form
                          fields remain visible but disabled.

     **Dropdown      Ant Design Select: spinning icon in dropdown.
     Fetching**               \'Loading\...\' text shown.

    **Dashboard         Individual card spinners. Cards update
     Refresh**        independently as their API call completes.
  ---------------- -------------------------------------------------

**9. NAVIGATION RULES & ROUTE DEFINITIONS**

  ------------------------------------ --------------------- -----------------------
             **Route Path**                **Component /       **Access Control**
                                             Screen**        

                 /login                 AUTH-001 LoginPage           Public

               /register               AUTH-004 RegisterPage         Public

            /forgot-password                 AUTH-002                Public
                                        ForgotPasswordPage   

            /reset-password                  AUTH-003                Public
                                         ResetPasswordPage   

            /dashboard/admin                 ADMIN-001           ROLE_ADMIN only
                                          AdminDashboard     

              /admin/users              ADMIN-002 UserList       ROLE_ADMIN only

            /admin/users/:id           ADMIN-003 UserDetail      ROLE_ADMIN only

          /admin/users/create          ADMIN-004 CreateUser      ROLE_ADMIN only

             /admin/health                   ADMIN-005           ROLE_ADMIN only
                                           ServiceHealth     

              /admin/audit              ADMIN-006 AuditLog       ROLE_ADMIN only

                /profile               AUTH-005 ProfilePage     All authenticated

            /dashboard/store                 STORE-001        ADMIN, STORE_MANAGER
                                          StoreDashboard     

              /store/items             STORE-003 ItemMaster   ADMIN, STORE_MANAGER

            /store/suppliers            STORE-004 Suppliers   ADMIN, STORE_MANAGER

         /store/purchase-orders          STORE-006 PO List    ADMIN, STORE_MANAGER

     /store/purchase-orders/create      STORE-007 Create PO   ADMIN, STORE_MANAGER

       /store/purchase-orders/:id       STORE-008 PO Detail   ADMIN, STORE_MANAGER

            /store/challans              STORE-009 Challan    ADMIN, STORE_MANAGER
                                               List          

         /store/challans/create          STORE-010 Create     ADMIN, STORE_MANAGER
                                              Challan        

          /store/challans/:id            STORE-011 Challan    ADMIN, STORE_MANAGER
                                              Detail         

              /store/stock             STORE-012 Stock View   ADMIN, STORE_MANAGER

             /store/ledger               STORE-013 Ledger     ADMIN, STORE_MANAGER,
                                                                 ACCOUNT_MANAGER

            /store/day-book             STORE-014 Day Book    ADMIN, STORE_MANAGER,
                                                                 ACCOUNT_MANAGER

           /dashboard/kitchen                KTCHN-001       ADMIN, KITCHEN_MANAGER
                                         KitchenDashboard    

         /kitchen/recipe-items         KTCHN-002 RecipeItems ADMIN, KITCHEN_MANAGER

            /kitchen/recipes             KTCHN-003 Recipes   ADMIN, KITCHEN_MANAGER

          /kitchen/recipes/:id               KTCHN-004       ADMIN, KITCHEN_MANAGER
                                           RecipeDetail      

       /kitchen/production-orders            KTCHN-005       ADMIN, KITCHEN_MANAGER
                                          ProductionList     

   /kitchen/production-orders/create         KTCHN-006       ADMIN, KITCHEN_MANAGER
                                         CreateProduction    

     /kitchen/production-orders/:id          KTCHN-007       ADMIN, KITCHEN_MANAGER
                                         ProductionDetail    

           /kitchen/transfers                KTCHN-008       ADMIN, KITCHEN_MANAGER
                                         KitchenTransfers    

             /kitchen/stock                  KTCHN-009       ADMIN, KITCHEN_MANAGER
                                         RawMaterialStock    

            /kitchen/ledger                  KTCHN-010       ADMIN, KITCHEN_MANAGER
                                           KitchenLedger     

           /dashboard/canteen                CNTN-001        ADMIN, CANTEEN_MANAGER
                                         CanteenDashboard    

             /canteen/menus             CNTN-002 MenuItems   ADMIN, CANTEEN_MANAGER

      /canteen/preparation-orders        CNTN-003 PrepList   ADMIN, CANTEEN_MANAGER

   /canteen/preparation-orders/create   CNTN-004 CreatePrep  ADMIN, CANTEEN_MANAGER

    /canteen/preparation-orders/:id     CNTN-005 PrepDetail  ADMIN, CANTEEN_MANAGER

        /canteen/finished-goods              CNTN-006        ADMIN, CANTEEN_MANAGER
                                           FinishedGoods     

          /canteen/consumption         CNTN-007 Consumption  ADMIN, CANTEEN_MANAGER

            /canteen/wastage             CNTN-008 Wastage    ADMIN, CANTEEN_MANAGER

           /canteen/transfers                CNTN-009        ADMIN, CANTEEN_MANAGER
                                         CanteenTransfers    

            /canteen/ledger                  CNTN-010        ADMIN, CANTEEN_MANAGER,
                                           CanteenLedger         ACCOUNT_MANAGER

         /canteen/daily-report         CNTN-011 DailyReport  ADMIN, CANTEEN_MANAGER

                   \*                    404 NotFound Page      All authenticated
  ------------------------------------ --------------------- -----------------------

PrivateRoute wraps all authenticated routes. RoleRoute wraps
role-restricted routes. Unauthorized access to a role-restricted route
renders a 403 Forbidden page with a \'Go to Dashboard\' button.

  ---------------- ---------------- ---------------- ----------------
  **Prepared By**  **Reviewed By**  **Approved By**      **Date**

    CMS UX Team       Tech Lead     Product Manager     June 2026
  ---------------- ---------------- ---------------- ----------------
