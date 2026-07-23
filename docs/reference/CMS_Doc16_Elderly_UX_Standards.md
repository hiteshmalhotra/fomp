**CANTEEN MANAGEMENT SYSTEM**

**Elderly-Friendly UI/UX Standards**

Design Guidelines for Users 70+ Years of Age

Document No: CMS-UXS-007-E \| Version: 1.0 \| July 2026

1\. Why This Matters

The CMS serves operational staff across canteen outlets, central
kitchen, and stores. A significant portion of these users ---
particularly frontline canteen workers, cooks, and store assistants ---
are 70 years of age or older. These users interact with the system daily
for 4--8 hours in high-pressure environments (kitchen heat, busy serving
counters).

Aging introduces predictable visual, motor, and cognitive changes that
the current CMS UI (designed for enterprise efficiency) does not
adequately address. Without targeted adjustments, these users will
struggle with small text, low contrast, complex navigation, and
time-pressured interactions --- leading to errors, frustration, and low
adoption.

This document defines the minimum UI/UX standards the CMS must meet to
be usable by 70+ age users, mapped directly to the current Ant Design
5.x implementation.

2\. Key Challenges of 70+ Age Users

+-----------------+-----------------+---------------------+----------------+
| > **Challenge** | > **Physical    | > **Impact on CMS** | > **Severity** |
|                 | > Cause**       |                     |                |
+=================+=================+=====================+================+
| > Reduced       | > Lens          | > Cannot read       | > Critical     |
| > visual acuity | > thickening,   | > 12--14px text in  |                |
|                 | > reduced pupil | > tables and labels |                |
|                 | > size          |                     |                |
+-----------------+-----------------+---------------------+----------------+
| > Lower         | > Reduced       | > Struggles with    | > Critical     |
| > contrast      | > photoreceptor | > light grey text   |                |
| > sensitivity   | > density       | > on white          |                |
|                 |                 | > (#00000040)       |                |
+-----------------+-----------------+---------------------+----------------+
| > Slower hand   | > Reduced fine  | > Misses small      | > High         |
| > tremors /     | > motor control | > click targets     |                |
| > imprecise     |                 | > (\<40px)          |                |
| > pointing      |                 |                     |                |
+-----------------+-----------------+---------------------+----------------+
| > Reduced       | > Cognitive     | > Loses context in  | > High         |
| > working       | > aging         | > multi-step forms; |                |
| > memory        |                 | > forgets           |                |
|                 |                 | > breadcrumb trail  |                |
+-----------------+-----------------+---------------------+----------------+
| > Slower        | > Visual +      | > Information-dense | > High         |
| > reading speed | > cognitive     | > tables become     |                |
|                 |                 | > overwhelming      |                |
+-----------------+-----------------+---------------------+----------------+
| > Difficulty    | > Age-related   | > Cannot            | > Medium       |
| > with          | > color         | > distinguish       |                |
| > color-only    | > blindness     | > success green vs  |                |
| > cues          | > (red-green    | > error red by      |                |
|                 | > most common)  | > color alone       |                |
+-----------------+-----------------+---------------------+----------------+
| > Fatigue in    | > Physical and  | > Errors increase   | > Medium       |
| > long sessions | > cognitive     | > after 2--3 hours  |                |
|                 |                 | > at a counter      |                |
+-----------------+-----------------+---------------------+----------------+
| > Unfamiliarity | > Digital       | > Confused by       | > High         |
| > with UI       | > literacy gap  | > icon-only         |                |
| > patterns      |                 | > buttons, hover    |                |
|                 |                 | > tooltips,         |                |
|                 |                 | > hamburger menus   |                |
+-----------------+-----------------+---------------------+----------------+

3\. Typography Standards

The current CMS spec uses 12--14px as base text sizes. For 70+ users,
this is the single highest-impact change to make.

+---------------+-------------+-----------------+----------------+
| > **Element** | > **Current | > **Recommended | > **Notes**    |
|               | > Spec**    | > (70+)**       |                |
+===============+=============+=================+================+
| > Page Title  | > 20px /    | > 24px / 700    | > Increase     |
| > (H1)        | > 600       |                 | > weight for   |
|               |             |                 | > faster       |
|               |             |                 | > scanning     |
+---------------+-------------+-----------------+----------------+
| > Section     | > 16px /    | > 20px / 700    | > ---          |
| > Title (H2)  | > 600       |                 |                |
+---------------+-------------+-----------------+----------------+
| > Sub-section | > 14px /    | > 18px / 600    | > ---          |
| > (H3)        | > 600       |                 |                |
+---------------+-------------+-----------------+----------------+
| > Body /      | > 14px /    | > 16px / 400    | > This is the  |
| > Table cells | > 400       |                 | > most         |
|               |             |                 | > critical     |
|               |             |                 | > change       |
+---------------+-------------+-----------------+----------------+
| > Labels /    | > 12px /    | > 14px / 400    | > Never go     |
| > Captions    | > 400       |                 | > below 14px   |
|               |             |                 | > for 70+      |
|               |             |                 | > users        |
+---------------+-------------+-----------------+----------------+
| > Button text | > 14px /    | > 16px / 500    | > Add medium   |
|               | > 400       |                 | > weight for   |
|               |             |                 | > legibility   |
+---------------+-------------+-----------------+----------------+
| > Badge /     | > 12px /    | > 14px / 600    | > Pair with    |
| > Status text | > 500       |                 | > icon ---     |
|               |             |                 | > don\'t rely  |
|               |             |                 | > on text      |
|               |             |                 | > alone        |
+---------------+-------------+-----------------+----------------+
| > Input       | > 14px /    | > 16px / 400    | > Placeholder  |
| > placeholder | > 400       |                 | > disappears   |
|               |             |                 | > on focus --- |
|               |             |                 | > see form     |
|               |             |                 | > guidelines   |
+---------------+-------------+-----------------+----------------+
| > Error /     | > 14px /    | > 16px / 400    | > Critical     |
| > Alert text  | > 400       |                 | > path ---     |
|               |             |                 | > must be      |
|               |             |                 | > readable     |
|               |             |                 | > under stress |
+---------------+-------------+-----------------+----------------+

> 💡 *Use rem units (1rem = 16px) so users who increase browser font
> size via accessibility settings get the benefit automatically.*
>
> 💡 *Line height for body text should be 1.6 (not Ant Design default of
> 1.4) to improve readability for slower readers.*
>
> 💡 *Avoid ALL CAPS for body content --- it reduces reading speed by
> \~13% for older adults.*

4\. Color & Contrast

WCAG 2.1 AA requires 4.5:1 contrast for normal text, 3:1 for large text.
For 70+ users, aim for WCAG AAA (7:1 for normal text) wherever possible.

4.1 Current Palette Issues

+---------------+-------------+--------------+---------------+-----------+
| > **Color     | > **Current | > **Contrast | > **Issue**   | > **Fix** |
| > Use**       | > Value**   | > Ratio**    |               |           |
+===============+=============+==============+===============+===========+
| > Text        | > #000000D9 | > \~10:1     | > Pass ---    | > No      |
| > Primary     | > (85%      |              | > keep        | > change  |
|               | > opacity)  |              |               | > needed  |
+---------------+-------------+--------------+---------------+-----------+
| > Text        | > #00000073 | > \~4.6:1    | > Borderline  | > Use     |
| > Secondary   | > (45%      |              | > --- fails   | > #595959 |
|               | > opacity)  |              | > for 70+     | > (solid) |
|               |             |              | > users       |           |
+---------------+-------------+--------------+---------------+-----------+
| > Placeholder | > #00000040 | > \~2.3:1    | > Fails WCAG  | > Use     |
| > / Disabled  | > (25%      |              | > ---         | > #8C8C8C |
|               | > opacity)  |              | > invisible   | > minimum |
|               |             |              | > to older    |           |
|               |             |              | > eyes        |           |
+---------------+-------------+--------------+---------------+-----------+
| > Table       | > #FAFAFA   | > ---        | > Near-white  | > Use     |
| > Header bg   |             |              | > --- row     | > #E6F0FF |
|               |             |              | > distinction | > or      |
|               |             |              | > poor        | > #F0F0F0 |
+---------------+-------------+--------------+---------------+-----------+
| > Success     | > #52C41A   | > \~2.4:1    | > Fails ---   | > Add     |
| > badge       | > on white  |              | > green is    | > icon +  |
|               |             |              | > hardest for | > darken  |
|               |             |              | > aging eyes  | > to      |
|               |             |              |               | > #389E0D |
+---------------+-------------+--------------+---------------+-----------+
| > Warning     | > #FAAD14   | > \~2.1:1    | > Fails ---   | > Use     |
| > badge       | > on white  |              | > yellow on   | > text    |
|               |             |              | > white is    | > #AD6800 |
|               |             |              | > very low    | > on      |
|               |             |              | > contrast    | > #FFFBE6 |
|               |             |              |               | > bg      |
+---------------+-------------+--------------+---------------+-----------+
| > Error badge | > #FF4D4F   | > \~3.9:1    | > Borderline  | > Add     |
|               | > on white  |              |               | > icon;   |
|               |             |              |               | > use     |
|               |             |              |               | > #CF1322 |
|               |             |              |               | > text    |
+---------------+-------------+--------------+---------------+-----------+

4.2 Recommended Accessible Palette

Replace opacity-based text colors with solid equivalents:

- Primary text: #1A1A1A (not rgba black)

- Secondary text: #595959 --- readable but clearly secondary

- Disabled / placeholder: #8C8C8C minimum, with italic style to
  reinforce disabled state

- Success: Icon (✓) + #237804 text on #F6FFED background

- Warning: Icon (⚠) + #AD6800 text on #FFFBE6 background

- Error: Icon (✕) + #A8071A text on #FFF1F0 background

- Info: Icon (ℹ) + #003EB3 text on #E6F4FF background

> 💡 *Never use color as the ONLY means of communicating status. Always
> pair with an icon and a text label (e.g., not just a red dot, but a
> red dot + \'Low Stock\' text).*

5\. Touch & Click Targets

Older users have reduced motor precision. Small targets --- especially
on tablets in the kitchen --- cause repeated misclicks, frustration, and
errors.

+-----------------+-------------+----------------+-------------------+
| > **Component** | > **Ant     | > **Required   | > **Notes**       |
|                 | > Design    | > for 70+**    |                   |
|                 | > Default** |                |                   |
+=================+=============+================+===================+
| > Primary       | > 32px      | > 48px minimum | > Wider padding   |
| > buttons       | > height    | > (56px        | > too: 24px       |
|                 |             | > recommended) | > horizontal      |
+-----------------+-------------+----------------+-------------------+
| > Secondary /   | > 32px      | > 48px minimum | > ---             |
| > ghost buttons | > height    |                |                   |
+-----------------+-------------+----------------+-------------------+
| > Icon-only     | > 32x32px   | > 48x48px      | > Always add a    |
| > buttons       |             | > minimum      | > visible text    |
|                 |             |                | > label alongside |
+-----------------+-------------+----------------+-------------------+
| > Table row     | > Small     | > 48px tall    | > Or move to a    |
| > actions       | > inline    | > action       | > dedicated       |
|                 | > icons     | > buttons in   | > action panel    |
|                 |             | > each row     |                   |
+-----------------+-------------+----------------+-------------------+
| > Form inputs   | > 32px      | > 48px height  | > Easier for      |
|                 | > height    |                | > tremor-affected |
|                 |             |                | > users           |
+-----------------+-------------+----------------+-------------------+
| > Checkboxes    | > 16x16px   | > 24x24px      | > Increase hit    |
|                 |             | > minimum      | > area to 44x44px |
|                 |             |                | > via CSS padding |
+-----------------+-------------+----------------+-------------------+
| > Radio buttons | > 16x16px   | > 24x24px      | > Same hit area   |
|                 |             | > minimum      | > rule            |
+-----------------+-------------+----------------+-------------------+
| > Dropdown      | > 32px      | > 48px height  | > ---             |
| > triggers      | > height    |                |                   |
+-----------------+-------------+----------------+-------------------+
| > Navigation    | > 40px      | > 56px height  | > Sidebar items   |
| > menu items    | > height    |                | > need more       |
|                 |             |                | > vertical        |
|                 |             |                | > spacing         |
+-----------------+-------------+----------------+-------------------+
| > Date picker   | > Standard  | > Use large    | > Provide         |
|                 |             | > mode; avoid  | > calendar picker |
|                 |             | > inline       | > always          |
|                 |             | > keyboard     |                   |
|                 |             | > date entry   |                   |
+-----------------+-------------+----------------+-------------------+

> 💡 *Apple HIG and Material Design both specify 44px as the minimum
> touch target. For 70+ users on tablets (Kitchen Manager uses Android
> tablet), treat 48px as the minimum.*

6\. Form Design

Forms are used heavily in CMS --- Purchase Orders, Goods Receipt Notes,
Daily Consumption Reports, Production Orders. Poor form UX is the
highest risk area for elderly users.

6.1 Label Placement

- Always place labels ABOVE the field, not inside (placeholder-only) or
  to the left

- Labels disappear on focus if used as placeholders --- catastrophic for
  users who lose their place

- Use persistent labels + greyed placeholder hint text (e.g., Label:
  \'Item Name\', Placeholder: \'e.g. Rice -- Basmati 1kg\')

6.2 Validation & Errors

- Show errors inline, directly below the field --- not in a top-of-form
  summary only

- Error messages must be in plain language: \'Quantity cannot be empty\'
  not \'Required field\'

- Use red border + error icon + red text --- all three cues together

- Never auto-clear a form on error --- preserve entered data

- Do not use timeout-based error dismissal --- elderly users read more
  slowly

6.3 Progressive Disclosure

- Break long forms into clearly numbered steps: \'Step 1 of 3 --- Item
  Details\'

- Show a persistent step indicator at the top (not just a progress bar)

- Allow saving drafts and returning later --- critical for users who get
  interrupted at the counter

6.4 Confirmation Before Destructive Actions

- Any Delete, Cancel Order, or Submit Final action must show a
  confirmation modal

- Confirmation modal must state plainly what will happen: \'This will
  permanently delete Purchase Order PO-2024-0045. This cannot be
  undone.\'

- Use large buttons in confirmation dialogs (48px+) --- misclicks on
  \'Confirm Delete\' are unrecoverable

> 💡 *Consider a 3-second undo window instead of a confirmation dialog
> for low-stakes deletions --- it\'s faster and less cognitively
> demanding.*

7\. Navigation & Orientation

7.1 Sidebar Navigation

- Keep the sidebar always visible (no collapse to icon-only on main
  devices)

- Current active item must have a strongly differentiated state: bold
  text + left border highlight + background fill

- Limit top-level nav items to 7 or fewer --- cognitive load increases
  with each additional item

- Expand submenus by default for the user\'s primary module --- don\'t
  make them discover it

- Add text labels to ALL nav icons --- never icon-only navigation

7.2 Breadcrumbs

- Always show breadcrumbs at the top of every page

- Each breadcrumb item must be a clickable link (not just text)

- Current page breadcrumb should not be a link --- visually
  differentiate it

- Minimum breadcrumb text size: 14px

7.3 Page Titles & Context

- Every page must have a clear, large H1 title visible immediately on
  load

- Show contextual info in the page header: \'Viewing: Store → Purchase
  Orders → October 2026\'

- Avoid single-page app navigation that changes content without a full
  page reload indicator --- older users lose orientation

7.4 Search & Filters

- Provide a persistent, visible search bar on all list/table pages

- Search input should be minimum 48px tall and full-width on
  mobile/tablet

- Show active filters as clearly visible chips/tags with an × to remove
  --- not hidden in a filter drawer

- Default sorts should show newest/most recent first for operational
  tables (POs, challans, reports)

8\. Data Tables

CMS uses tables extensively across all modules. Tables are particularly
challenging for older users due to horizontal scrolling, small text, and
information density.

+-----------------+-------------------------------------------+
| > **Issue**     | > **Recommendation**                      |
+=================+===========================================+
| > Row height    | > Set minimum row height to 56px (Ant     |
| > too compact   | > Design \'middle\' size) --- use         |
|                 | > \'large\' for 70+ focused views         |
+-----------------+-------------------------------------------+
| > Too many      | > Show only essential columns by default; |
| > columns       | > let users expand to see more. For 70+   |
|                 | > users: max 5--6 columns visible         |
+-----------------+-------------------------------------------+
| > Horizontal    | > Avoid it. If unavoidable, add a visible |
| > scrolling     | > scroll hint (\'Scroll right for more    |
|                 | > →\')                                    |
+-----------------+-------------------------------------------+
| > Action icons  | > Replace icon-only row actions with text |
| > in rows       | > buttons (\'View\', \'Edit\',            |
|                 | > \'Delete\') or an \'Actions\' dropdown  |
+-----------------+-------------------------------------------+
| > Pagination    | > Use large pagination (48px buttons),    |
| > controls too  | > show \'Page X of Y\', increase          |
| > small         | > items-per-page to 20 default            |
+-----------------+-------------------------------------------+
| > Zebra         | > Use #FFFFFF / #F0F5FF alternating rows  |
| > striping too  | > (current #FAFAFA is too subtle)         |
| > subtle        |                                           |
+-----------------+-------------------------------------------+
| > Column        | > Headers should be bold, minimum 14px,   |
| > headers       | > with clear sort indicator (not just an  |
| > unclear       | > up-down arrow)                          |
+-----------------+-------------------------------------------+
| > Empty state   | > When a table is empty, show a large     |
|                 | > icon + plain text explanation +         |
|                 | > suggested action --- never just a blank |
|                 | > table                                   |
+-----------------+-------------------------------------------+

9\. Notifications & Alerts

CMS sends low-stock alerts, approval notifications, and status updates.
For 70+ users these must be unmissable and actionable.

- Toast notifications (Ant Design message/notification): minimum
  4-second display duration (current default 3s is too fast)

- Increase toast font size to 16px and minimum width to 320px

- For critical alerts (low stock, PO approval required): use a
  persistent banner, not a toast that auto-dismisses

- Notification bell badge: minimum 24px badge size; show count + short
  text (\'3 Low Stock Alerts\') on hover

- Use sound cues (optional, user-configurable) for high-priority alerts
  --- beneficial for users with reduced visual attention

- Alert messages must include a direct action button: \'View Stock\' or
  \'Approve Now\' --- don\'t make users navigate separately

> 💡 *The Kitchen Manager (tablet user) should see a full-screen alert
> overlay for critical stock shortages that affect today\'s production
> --- they may not notice a sidebar notification while cooking.*

10\. Module-Specific Recommendations

10.1 Kitchen Manager (Tablet --- Vikram, Age 35, Low-Medium Digital
Proficiency)

While the documented persona is age 35, the kitchen environment has many
70+ cooks and assistants who use the tablet. Key considerations:

- Use large-tile layout instead of table layout for Production Orders on
  tablet

- Each production item tile: item image (if available) + large item name
  (18px+) + quantity in large font (24px+) + status badge

- Recipe view should be full-screen with step-by-step mode --- one step
  at a time, large font, high contrast

- Avoid typing where possible --- use steppers (+/−) for quantity entry
  with 56px tap targets

- Auto-save every field change --- kitchen users get interrupted
  constantly

10.2 Canteen Manager (Counter --- Priya, but 70+ staff operate the
counter)

- Daily Consumption Report: pre-populate all fields from previous day as
  a starting point

- Submit button must be prominent, fixed at bottom of screen, large
  (56px+), clearly labeled \'Submit Daily Report\'

- Confirmation after submit: large success screen with today\'s date and
  submitted items --- gives users confidence

- Material Request to Kitchen: reduce to 3 fields max (Item, Quantity,
  Urgency) on the primary form

10.3 Store Manager (Desktop --- Sunita, Age 42, Moderate Proficiency)

- Purchase Order creation: use a guided wizard (3 steps) not a single
  long form

- Stock dashboard: use large number cards for key metrics (Current
  Stock, Low Stock Items, Pending POs)

- Barcode scanner integration: confirm scan with large visual feedback
  (green flash + item name in 24px font)

- Supplier list dropdown: show supplier name + code + category --- not
  code alone

11\. Interaction Patterns to Avoid

+-------------------+-----------------+-----------------------------+
| > **Pattern**     | > **Problem**   | > **Better Alternative**    |
+===================+=================+=============================+
| > Icon-only       | > Older users   | > Text label always         |
| > buttons         | > don\'t        | > visible; icon as a visual |
|                   | > recognize     | > aid alongside             |
|                   | > icons         |                             |
|                   | > reliably      |                             |
+-------------------+-----------------+-----------------------------+
| > Hover-only      | > Motor         | > Show hints as visible     |
| > tooltips        | > difficulty    | > text or use a help icon   |
|                   | > makes hover   | > (?) that opens on click   |
|                   | > unreliable;   |                             |
|                   | > no hover on   |                             |
|                   | > touch         |                             |
+-------------------+-----------------+-----------------------------+
| > Auto-dismissing | > Slower        | > Require explicit dismiss; |
| > modals/toasts   | > reading means | > minimum 4s display;       |
|                   | > they miss the | > persistent for errors     |
|                   | > message       |                             |
+-------------------+-----------------+-----------------------------+
| > Inline editing  | > Small click   | > Use a dedicated Edit      |
| > in tables       | > target, easy  | > page/modal                |
|                   | > to trigger    |                             |
|                   | > accidentally  |                             |
+-------------------+-----------------+-----------------------------+
| > Drag-and-drop   | > Requires      | > Use Up/Down arrow buttons |
| > reordering      | > precise motor | > instead                   |
|                   | > control       |                             |
+-------------------+-----------------+-----------------------------+
| > Keyboard        | > Not           | > Always provide a visible  |
| > shortcuts only  | > discoverable  | > button alternative        |
|                   | > for low       |                             |
|                   | > digital       |                             |
|                   | > literacy      |                             |
|                   | > users         |                             |
+-------------------+-----------------+-----------------------------+
| > Infinite scroll | > No sense of   | > Use paginated navigation  |
|                   | > position;     | > with clear \'Page X of    |
|                   | > hard to       | > Y\'                       |
|                   | > return to a   |                             |
|                   | > previous      |                             |
|                   | > record        |                             |
+-------------------+-----------------+-----------------------------+
| > Multi-select    | > Ctrl key      | > Use checkboxes in table   |
| > with Ctrl+Click | > combination   | > rows for multi-select     |
|                   | > is hard to    |                             |
|                   | > execute with  |                             |
|                   | > tremors       |                             |
+-------------------+-----------------+-----------------------------+
| > Password with   | > Hard to spot  | > Add \'Show Password\'     |
| > hidden          | > typos         | > toggle by default         |
| > characters      |                 |                             |
+-------------------+-----------------+-----------------------------+
| > Error message   | > Color-blind   | > Red border + icon + text  |
| > in red text     | > users (common | > --- all three             |
| > only            | > with aging)   |                             |
|                   | > miss it       |                             |
+-------------------+-----------------+-----------------------------+

12\. Implementation Checklist

Use this checklist before each sprint release to verify elderly-friendly
compliance:

Typography

- No text below 14px anywhere in the application

- Body text minimum 16px

- Line height 1.6 for all body and form text

- Bold used for headings and key data; not for decorative purposes

Color & Contrast

- All text meets WCAG AA (4.5:1) --- aim for AAA (7:1)

- No color-only status indicators --- always paired with icon + text

- Tested with a contrast checker tool (e.g., WebAIM Contrast Checker)

Interaction

- All clickable elements minimum 48x48px

- No hover-only interactions

- All destructive actions have confirmation dialogs

- Forms preserve data on errors and browser back

Navigation

- Breadcrumbs visible and functional on every page

- Every page has a clear H1 title

- Sidebar never collapses to icon-only on primary user devices

Notifications

- All toasts display minimum 4 seconds

- Critical alerts use persistent banners, not toasts

- Alert messages include a direct action button

Forms

- Labels above every field (never placeholder-only)

- Inline error messages below each field

- Multi-step forms have numbered step indicators

- Draft save available on all long forms

13\. Quick Wins --- Implement in Sprint 1

These changes have the highest impact for 70+ users and can be
implemented without design changes:

+----------+--------------------------+-------------------+--------------+
| > **\#** | > **Change**             | > **Effort**      | > **Impact** |
+==========+==========================+===================+==============+
| > 1      | > Increase base font     | > Low (1 CSS      | > Critical   |
|          | > size from 14px to 16px | > variable        |              |
|          | > globally               | > change)         |              |
+----------+--------------------------+-------------------+--------------+
| > 2      | > Replace #00000073      | > Low (token      | > Critical   |
|          | > secondary text with    | > update)         |              |
|          | > #595959 solid          |                   |              |
+----------+--------------------------+-------------------+--------------+
| > 3      | > Increase all button    | > Low (theme      | > High       |
|          | > heights from 32px to   | > override)       |              |
|          | > 48px                   |                   |              |
+----------+--------------------------+-------------------+--------------+
| > 4      | > Add text labels to all | > Medium          | > High       |
|          | > icon-only buttons      | > (per-component) |              |
+----------+--------------------------+-------------------+--------------+
| > 5      | > Increase toast         | > Low (1 config   | > Medium     |
|          | > duration from 3s to 5s | > change)         |              |
+----------+--------------------------+-------------------+--------------+
| > 6      | > Add icons to all       | > Medium          | > High       |
|          | > status badges          | > (per-badge)     |              |
|          | > (success, warning,     |                   |              |
|          | > error)                 |                   |              |
+----------+--------------------------+-------------------+--------------+
| > 7      | > Increase table row     | > Low (1 prop     | > Medium     |
|          | > height to \'large\'    | > change)         |              |
|          | > size in Ant Design     |                   |              |
+----------+--------------------------+-------------------+--------------+
| > 8      | > Set line-height to 1.6 | > Low (CSS        | > Medium     |
|          | > for all body and form  | > variable)       |              |
|          | > text                   |                   |              |
+----------+--------------------------+-------------------+--------------+
| > 9      | > Make sidebar           | > Low (config)    | > Medium     |
|          | > non-collapsible on     |                   |              |
|          | > tablet/desktop         |                   |              |
+----------+--------------------------+-------------------+--------------+
| > 10     | > Add persistent \'Page  | > Low (component  | > Low        |
|          | > X of Y\' text to all   | > config)         |              |
|          | > table paginators       |                   |              |
+----------+--------------------------+-------------------+--------------+

14\. References & Standards

- WCAG 2.1 --- Web Content Accessibility Guidelines (w3.org/WAI/WCAG21)

- WCAG 2.2 --- Updated guidelines including focus visible and target
  size (44x44px minimum)

- NNG (Nielsen Norman Group) --- Usability for Senior Citizens (2022
  report)

- WHO --- Global report on ageing and health (2015) --- cognitive and
  physical aging baselines

- Apple Human Interface Guidelines --- Accessibility, Typography, Touch
  Targets

- Google Material Design 3 --- Accessibility guidelines for older adults

- Ant Design 5.x --- Token customization documentation
  (ant.design/docs/react/customize-theme)

- CMS-UXS-007 --- CMS UI/UX Specification Document (current version this
  document extends)

Document: CMS-UXS-007-E \| Version 1.0 \| July 2026 \| Status: Draft
