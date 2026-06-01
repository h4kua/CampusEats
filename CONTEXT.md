# CampusEats — Project Context

**Student:** Juan Javier Samuel Zaluchu (东万) · L25020002 · IT-2  
**Course:** J2EE Course Design — Nanjing Xiaozhuang University 2026  
**Stack:** Jakarta EE 10 · Servlet/JSP/JSTL · JDBC · BCrypt · MySQL 8 · Tomcat 10/11  
**Build:** Maven WAR · Java 17 · `.\mvnw.cmd`  
**Branch:** `master`

---

## Module Status

| # | Module | Status | Key files |
|---|--------|--------|-----------|
| 1 | Authentication & RBAC | ✅ Done | `LoginServlet`, `RegisterServlet`, `LogoutServlet`, `AuthService`, `UserDAO`, `LoginFilter`, `StudentFilter`, `OperatorFilter`, `AdminFilter` |
| 2 | Menu Browsing | ✅ Done | `StudentMenuServlet`, `MenuService`, `MenuItemDAO`, `StallDAO`, `stalls.jsp`, `stall-menu.jsp` |
| 3 | Cart & Order | ✅ Done | `CartServlet`, `Cart{Add,Update,Remove}Servlet`, `OrderPlaceServlet`, `OrderHistoryServlet`, `CancelOrderServlet`, `CartDAO`, `OrderDAO`, `CartService`, `OrderService`, `cart.jsp`, `order-history.jsp`, `order-detail.jsp` |
| 4 | Operator Dashboard | ✅ Done | `OperatorDashboardServlet`, `OrderStatusServlet`, `MenuManageServlet`, `MenuItemServlet`, `OperatorOrderDAO`, `OperatorService`, `operator/dashboard.jsp`, `menu-manage.jsp`, `menu-form.jsp` |
| 5 | Review & Rating | ✅ Done | `ReviewServlet`, `ReviewDAO`, `ReviewService`, `review.jsp` |
| 6 | Notification | ✅ Done | `NotificationServlet`, `NotifCountFilter`, `NotificationDAO`, `NotificationService`, `notifications.jsp` |
| 7a | Sales Report (Operator) | ✅ Done | `SalesReportServlet`, `SalesReportDAO`, `SalesReportService`, `ItemSalesSummary`, `DailySalesSummary`, `operator/report.jsp` |
| 7b | Sales Report (Admin) | ✅ Done (in-app) | `AdminSalesReportServlet` at `/admin/report`, `StallReport`, `admin/report.jsp` — **replaces Spring Boot port 8081 link** |
| 8 | Admin Dashboard | ✅ Done | `AdminDashboardServlet`, `AdminUserServlet`, `AdminStallServlet`, `admin/dashboard.jsp` |

---

## Architecture

```
Browser
  └── Tomcat 10 (port 8080) — main WAR
        ├── filter/     LoginFilter (/*), StudentFilter (/student/*),
        │               OperatorFilter (/operator/*), AdminFilter (/admin/*),
        │               NotifCountFilter (/student/*)
        ├── servlet/
        │   ├── auth/     LoginServlet, RegisterServlet, LogoutServlet
        │   ├── student/  StudentMenuServlet, Cart{Add,Update,Remove}Servlet,
        │   │             OrderPlaceServlet, OrderHistoryServlet, CancelOrderServlet,
        │   │             ReviewServlet, NotificationServlet
        │   ├── operator/ OperatorDashboardServlet, OrderStatusServlet,
        │   │             MenuManageServlet, MenuItemServlet, SalesReportServlet
        │   └── admin/    AdminDashboardServlet, AdminUserServlet, AdminStallServlet,
        │                 AdminSalesReportServlet
        ├── service/    AuthService, MenuService, CartService, OrderService,
        │               OperatorService, ReviewService, NotificationService,
        │               SalesReportService
        ├── dao/        UserDAO, StallDAO, MenuItemDAO, CartDAO, OrderDAO,
        │               OperatorOrderDAO, ReviewDAO, NotificationDAO, SalesReportDAO
        ├── model/      User, Stall, MenuItem, CartItem, Order, OrderItem,
        │               Review, Notification, ItemSalesSummary, DailySalesSummary,
        │               StallReport
        ├── config/     DBUtil (MySQL, password=1234)
        └── views/      WEB-INF/views/{auth,student,operator,admin}/*.jsp

  └── Spring Boot 3.2 (port 8081) — sales-report/ subproject (legacy, unused by app)
        Kept for reference only. Admin report is now served in-app at /admin/report.
```

---

## Database

**Name:** `campuseats` · **Host:** `localhost:3306` · **User:** `root` · **Password:** `1234`

| Table | Purpose |
|-------|---------|
| `users` | All accounts — ROLE ENUM: `STUDENT`, `OPERATOR`, `ADMIN` (uppercase) |
| `stalls` | Canteen stalls, each owned by one OPERATOR |
| `menu_items` | Items with `is_vegetarian`, `is_halal`, `is_spicy`, `is_available`, `avg_rating` |
| `cart_items` | Student cart — UNIQUE(user_id, item_id) |
| `orders` | Orders with status lifecycle + `pickup_time TIMESTAMP NULL` |
| `order_items` | Line items with price locked at order time |
| `reviews` | Per-item reviews — UNIQUE(user_id, item_id) |
| `notifications` | Per-user order status change messages, `is_read` flag |

**Setup script:** `campuseats_setup.sql`

### Seed accounts

| Role | Email | Password |
|------|-------|----------|
| Admin | `admin@campuseats.com` | `admin123` |
| Operator | `operator@campuseats.com` | `operator123` |
| Student | `student@campuseats.com` | `student123` |

> BCrypt hashes use `$2a$` prefix (jbcrypt 0.4 only accepts `$2a$`, not `$2b$`).

---

## Key Implementation Details

### Order Status Lifecycle

```
PENDING → CONFIRMED → PREPARING → READY → COLLECTED
       ↘ CANCELLED (operator reject or student cancel)
```

- Student can cancel only while `PENDING`
- Operator advances: Confirm → Prepare → Ready → Collected; or Reject (→ CANCELLED)
- Every status change triggers a `Notification` record for the student

### Active Order Banner (Student Home)
- `StudentMenuServlet.showStallList()` loads `OrderService.getActiveOrders(userId)` (status NOT IN COLLECTED, CANCELLED)
- Displayed in `stalls.jsp` above the stall grid
- Each card has a JS × dismiss button (`element.remove()`) — client-side only, does not cancel the order
- Auto-refresh removed; user refreshes manually to see status updates

### Pickup Time (Cart → Order)
- Input: `<input type="time">` in `cart.jsp` — student selects hour:minute only
- `OrderPlaceServlet` combines `LocalDate.now()` + `LocalTime.parse(param)` → full `Timestamp`
- Operator and admin see the stored full timestamp (date + time)

### Notification System
- `NotifCountFilter` runs on all `/student/*` → injects `notifCount` into request
- `NotificationServlet` POST actions: `read`, `readAll`, `delete`, `deleteAll`
- Notifications page has per-item 🗑 delete + "Delete all" button

### Remember Me Cookie
- Cookie name: `rememberMeId`, value: `userId`, maxAge: 7 days
- Set in `LoginServlet.doPost()` when checkbox `remember=on`
- Auto-login in `LoginFilter.doFilter()` — reads cookie, loads user from `UserDAO.findById()`
- Cleared in `LogoutServlet.doPost()`

### Operator Dashboard — Order Cards
Each card shows:
- Order # + student name + timestamp + pickup time (if set) + total
- Item list with quantity, name, dietary badges: **V** (vegetarian, green), **H** (halal, blue), 🌶 (spicy, red)
- Status action buttons (context-sensitive per status)
- × button to dismiss card from view (JS `element.remove()`, does not mutate DB)
- Dietary data loaded via `OperatorOrderDAO.findByStallOrderedWithItems()` — single LEFT JOIN query

### Operator Menu CRUD
- Add: GET/POST `/operator/menu/item` (no `itemId` param)
- Edit: GET `/operator/menu/item?itemId=X` pre-fills form; POST saves
- Toggle availability: POST `/operator/menu` with `available=0|1`
- **Delete**: POST `/operator/menu` with `action=delete&itemId=X` — scoped to stall_id

### Admin Dashboard — Full CRUD
**Stalls:**
- Create: modal → `AdminStallServlet` `action=create`
- Edit: JS pre-fills modal → `action=update` (name, description, operatorId)
- Toggle active/inactive: `action=toggle`
- Delete: confirm dialog → `action=delete`

**Users/Students/Operators:**
- Create: modal → `AdminUserServlet` `action=create` (role: STUDENT | OPERATOR | ADMIN)
- Edit: JS pre-fills modal → `action=update` (name, email, role)
- Suspend/Restore: `action=toggle`
- Delete: confirm dialog → `action=delete`

### Admin Sales Report (`/admin/report`)
- Replaces the former Spring Boot port-8081 link
- Same layout as operator report: KPI cards + Top 5 Items + Daily Revenue + per-stall breakdown
- KPI/Top Items/Daily Revenue scope: **all stalls combined**
- `SalesReportDAO` has two sets of methods: `getTotalOrders(stallId, period)` (operator) and `getTotalOrdersAll(period)` (admin)
- Period filter: today / 7 days / 30 days / all (defaults to "month"; null-safe)

### Navbar Consistency

**Student** (6 pages — `stalls`, `stall-menu`, `order-history`, `order-detail`, `cart`, `notifications`):
> Home · My Orders · Cart · Hello [name] · 🔔 · Logout
> Current page shown as `fw-semibold` plain text, others as links.

**Operator** (4 pages — `dashboard`, `menu-manage`, `menu-form`, `report`):
> Dashboard · Manage Menu · Report · Hello [name] · Logout

**Admin** (2 pages — `dashboard`, `report`):
> Dashboard · Sales Report · Hello [name] · Logout

---

## SalesReportDAO Method Map

| Method | Scope | Used by |
|--------|-------|---------|
| `getTotalOrders(stallId, period)` | Single stall | `SalesReportServlet` (operator) |
| `getTotalRevenue(stallId, period)` | Single stall | `SalesReportServlet` |
| `getTopItems(stallId, period, limit)` | Single stall | `SalesReportServlet` |
| `getDailyRevenue(stallId, days)` | Single stall | `SalesReportServlet` |
| `getAllStallsSummary(period)` | All stalls | `AdminSalesReportServlet` |
| `getTotalOrdersAll(period)` | All stalls | `AdminSalesReportServlet` |
| `getTotalRevenueAll(period)` | All stalls | `AdminSalesReportServlet` |
| `getTopItemsAll(period, limit)` | All stalls | `AdminSalesReportServlet` |
| `getDailyRevenueAll(days)` | All stalls | `AdminSalesReportServlet` |

---

## Known Issues / Orphaned Files

| Item | Notes |
|------|-------|
| `menu.jsp` | Orphaned placeholder — `StudentMenuServlet` forwards to `stalls.jsp`, never rendered |
| `HelloServlet.java` | Scaffold leftover in package `campuseats.campuseats` — unused |
| `sales-report/` subproject | Spring Boot app (port 8081) — kept in repo but no longer linked from admin dashboard; admin report is now in-app |
| No test coverage | No JUnit tests written; JUnit 5 dependency present in `pom.xml` |
| Order model `items` field | Initialized as `new ArrayList<>()` in field declaration — safe for all code paths |

---

## How to Run

```bash
# 1. Ensure MySQL is running, database campuseats exists
#    Run campuseats_setup.sql if starting fresh

# 2. Build & deploy main WAR to Tomcat 10 on port 8080
.\mvnw.cmd package
# Deploy target/CampusEats-1.0-SNAPSHOT.war via IntelliJ Tomcat run config

# 3. Access
#    Student:  http://localhost:8080/CampusEats_war_exploded/student/menu
#    Operator: http://localhost:8080/CampusEats_war_exploded/operator/dashboard
#    Admin:    http://localhost:8080/CampusEats_war_exploded/admin/dashboard
```

---

## Recent Changes (this session)

| Area | Change |
|------|--------|
| **Bug fix** | `SalesReportService.normalisePeriod(null)` → NPE fixed (null guard before `Set.contains`) |
| **Bug fix** | `operator/report.jsp` EL list literal `${[...]}` → replaced with hardcoded buttons |
| **Student home** | Active orders banner with × dismiss; `OrderDAO.findActiveByUser()` + `StudentMenuServlet` |
| **Student pickup time** | `datetime-local` → `time` only; servlet auto-prepends today's date |
| **Student notifications** | Per-item delete button + "Delete all"; `NotificationDAO/Service/Servlet` updated |
| **Student navbars** | All 6 pages standardized: Home · My Orders · Cart · 🔔 · Logout |
| **Operator dashboard** | Item list per order + dietary badges (V/H/🌶) + × dismiss per card |
| **Operator dashboard** | `OperatorOrderDAO.findByStallOrderedWithItems()` — one JOIN, no N+1 |
| **Operator menu** | Delete button (🗑) per item; `MenuItemDAO.delete()` scoped to stallId |
| **Operator navbars** | All 4 pages standardized: Dashboard · Manage Menu · Report |
| **Admin report** | In-app `/admin/report` replaces localhost:8081 link; same layout as operator report |
| **Admin stall CRUD** | Edit modal + Delete button; `StallDAO.update/delete()` + `AdminStallServlet` |
| **Admin user CRUD** | Edit modal + Delete button; `UserDAO.update/delete()` + `AdminUserServlet` |
| **Admin navbars** | Both pages standardized: Dashboard · Sales Report |
| **New model** | `StallReport.java` — DTO for admin per-stall revenue summary |
| **New servlet** | `AdminSalesReportServlet` at `/admin/report` |
| **New view** | `admin/report.jsp` |
