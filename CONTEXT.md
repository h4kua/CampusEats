# CampusEats — Project Context

**Student:** Juan Javier Samuel Zaluchu (东万) · L25020002 · IT-2  
**Course:** J2EE Course Design — Nanjing Xiaozhuang University 2026  
**Stack:** Jakarta EE 10 · Servlet/JSP/JSTL · JDBC · BCrypt · MySQL 8 · Tomcat 11  
**Build:** Maven WAR · Java 17 · `.\mvnw.cmd`  
**Branch:** `master`

---

## Module Status

| # | Module | Status | Key files |
|---|--------|--------|-----------|
| 1 | Authentication & RBAC | ✅ Done | `LoginServlet`, `RegisterServlet`, `LogoutServlet`, `AuthService`, `UserDAO`, `LoginFilter`, `StudentFilter`, `OperatorFilter`, `AdminFilter` |
| 2 | Menu Browsing | ✅ Done | `StudentMenuServlet`, `MenuService`, `MenuItemDAO`, `StallDAO`, `stalls.jsp`, `stall-menu.jsp` |
| 3 | Cart & Order | ✅ Done | `CartServlet`, `CartAddServlet`, `CartUpdateServlet`, `CartRemoveServlet`, `OrderPlaceServlet`, `OrderHistoryServlet`, `CancelOrderServlet`, `CartDAO`, `OrderDAO`, `CartService`, `OrderService`, `cart.jsp`, `order-history.jsp`, `order-detail.jsp` |
| 4 | Operator Dashboard | ✅ Done | `OperatorDashboardServlet`, `OrderStatusServlet`, `MenuManageServlet`, `MenuItemServlet`, `OperatorOrderDAO`, `OperatorService`, `operator/dashboard.jsp`, `menu-manage.jsp`, `menu-form.jsp` |
| 5 | Review & Rating | ✅ Done | `ReviewServlet`, `ReviewDAO`, `ReviewService`, `review.jsp` |
| 6 | Notification | ✅ Done | `NotificationServlet`, `NotifCountFilter`, `NotificationDAO`, `NotificationService`, `notifications.jsp` |
| 7 | Sales Report (Operator) | ✅ Done | `SalesReportServlet`, `SalesReportDAO`, `SalesReportService`, `ItemSalesSummary`, `DailySalesSummary`, `operator/report.jsp` |
| 7b | Sales Report (Admin — Spring Boot) | ✅ Done | `sales-report/` subproject — see section below |
| Admin | Admin Dashboard | ✅ Done | `AdminDashboardServlet`, `AdminUserServlet`, `AdminStallServlet`, `admin/dashboard.jsp` |

---

## Architecture

```
Browser
  └── Tomcat 11 (port 8080) — main WAR
        ├── filter/     LoginFilter (/*), StudentFilter (/student/*),
        │               OperatorFilter (/operator/*), AdminFilter (/admin/*),
        │               NotifCountFilter (/student/*)
        ├── servlet/
        │   ├── auth/   LoginServlet, RegisterServlet, LogoutServlet
        │   ├── student/ StudentMenuServlet, CartServlet, Cart{Add,Update,Remove}Servlet,
        │   │            OrderPlaceServlet, OrderHistoryServlet, CancelOrderServlet,
        │   │            ReviewServlet, NotificationServlet
        │   ├── operator/ OperatorDashboardServlet, OrderStatusServlet,
        │   │             MenuManageServlet, MenuItemServlet, SalesReportServlet
        │   └── admin/   AdminDashboardServlet, AdminUserServlet, AdminStallServlet
        ├── service/    AuthService, MenuService, CartService, OrderService,
        │               OperatorService, ReviewService, NotificationService,
        │               SalesReportService
        ├── dao/        UserDAO, StallDAO, MenuItemDAO, CartDAO, OrderDAO,
        │               OperatorOrderDAO, ReviewDAO, NotificationDAO, SalesReportDAO
        ├── model/      User, Stall, MenuItem, CartItem, Order, OrderItem,
        │               Review, Notification, ItemSalesSummary, DailySalesSummary
        ├── config/     DBUtil (MySQL connection, password=1234)
        └── views/      WEB-INF/views/{auth,student,operator,admin}/*.jsp

  └── Spring Boot 3.2 (port 8081) — sales-report/ subproject
        ├── SalesReportApp (@SpringBootApplication)
        ├── controller/ ReportController (@GetMapping/@PostMapping /report)
        ├── service/    ReportService
        ├── dao/        ReportDAO (JdbcTemplate, 3 queries)
        ├── dto/        ReportFilter, StallRevenue, TopItem, RegistrationTrend
        └── templates/  report.html (Thymeleaf — th:object, th:field, th:each, th:text)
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
**Password fix script:** `fix_passwords.sql`

### Seed accounts

| Role | Email | Password |
|------|-------|----------|
| Admin | `admin@campuseats.com` | `admin123` |
| Operator | `operator@campuseats.com` | `operator123` |
| Student | `student@campuseats.com` | `student123` |

> BCrypt hashes use `$2a$` prefix (jbcrypt 0.4 only accepts `$2a$`, not `$2b$`).

---

## Key Implementation Details

### Remember Me Cookie
- Cookie name: `rememberMeId`, value: `userId`, maxAge: 7 days
- Set in `LoginServlet.doPost()` when checkbox `remember=on`
- Auto-login in `LoginFilter.doFilter()` — reads cookie, loads user from `UserDAO.findById()`
- Cleared in `LogoutServlet.doPost()`

### Order Cancellation
- `POST /student/order/cancel` → `CancelOrderServlet`
- Only cancels if `status = 'PENDING'` (scoped to `user_id`)
- "Cancel Order" button visible in `order-history.jsp` for PENDING orders only

### Notification System
- `NotifCountFilter` runs on all `/student/*` — injects `notifCount` into request attributes
- `NotificationServlet` GET shows list; POST `action=read` (individual) or `action=readAll`
- Notifications are created in `OperatorService.updateOrderStatus()` for every status change

### Sales Report — Spring Boot
- Separate Maven project at `sales-report/` — run with `cd sales-report && ..\mvnw.cmd spring-boot:run`
- Accessible at `http://localhost:8081/report`
- Admin dashboard navbar links to it directly
- Three views: daily revenue per stall, top 10 items across all stalls, student registration trend
- Date range filter uses `th:object`/`th:field` form binding per PDF §3.9

### Admin Dashboard
- KPI cards: total students, operators, active stalls, today's orders + revenue
- Stall table: activate/deactivate + "New Stall" modal (assigns operator)
- User table: suspend/restore accounts (excludes ADMIN from display)
- "New Account" modal: create OPERATOR or ADMIN account (BCrypt via `AuthService.registerWithRole()`)

---

## Pending / Known Issues

| Item | Notes |
|------|-------|
| `menu.jsp` | Orphaned placeholder — `StudentMenuServlet` forwards to `stalls.jsp` directly, this file is never rendered |
| `HelloServlet.java` | Scaffold leftover in wrong package (`campuseats.campuseats`) — unused |
| Operator Sales Report | `operator/report.jsp` + `SalesReportServlet` show per-stall data only (not PDF §3.9 Spring Boot admin version — that's `sales-report/`) |
| No test coverage | No JUnit tests written; JUnit 5 dependency present in pom.xml |

---

## How to Run

```bash
# 1. Ensure MySQL is running with database campuseats
#    Run campuseats_setup.sql if starting fresh

# 2. Main J2EE app — deploy WAR to Tomcat 11
#    IntelliJ: Run configuration targeting Tomcat on port 8080
.\mvnw.cmd package   # produces target/CampusEats-1.0-SNAPSHOT.war

# 3. Spring Boot Sales Report (Admin analytics)
cd sales-report
..\mvnw.cmd spring-boot:run   # starts on port 8081
# Access: http://localhost:8081/report
```

---

## Git Log (summary)

```
e84c4a4  fix: set MySQL password to 1234 in DBUtil + translate login error to English
241b004  fix: set MySQL password to 1234 in DBUtil + translate login error to English
43b769c  chore: add corrected database setup SQL
8384444  fix: close all PDF spec gaps + translate entire UI to English
7e0e044  feat: implement Module 7 — Sales Report
d736e61  feat: implement Module 6 — Notification
9c3609b  feat: implement Module 5 — Review & Rating
4740a97  feat: implement Module 4 — Stall Operator Order Management
b835c1c  feat: implement Module 3 — Cart & Order Placement
8f0e735  feat: implement Module 2 — Menu Browsing & Stall Discovery
7f50301  feat: scaffold project and implement Module 1 authentication
```
