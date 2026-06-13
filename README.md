# CampusEats

A campus canteen food-ordering web application built with **pure Jakarta EE 9 + Servlet API** — no Spring, no JPA, no ORM. Students browse menus, add items to cart, and pay via simulated Alipay / WeChat Pay. Operators manage their stall menu and process orders. Admins oversee the whole platform.

> **Academic project** — Nanjing Xiaozhuang University · Information Technology · J2EE Course
> Author: Juan Javier Samuel Zaluchu (L25020002, IT-2)

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Language | Java 17 |
| Web framework | Jakarta EE 9 — Servlet 6.0, JSTL 3.0 |
| Server | Apache Tomcat 10.1.52 |
| Database | MySQL 8.0 |
| Build | Maven (WAR packaging) |
| Password hashing | jBCrypt |
| Frontend | Bootstrap 5.3, Bootstrap Icons, Google Fonts (Inter) |

---

## Features

### Student
- Browse menus by stall with dietary filters (Halal · Vegetarian · Spicy) and keyword search
- Add to cart, adjust quantity, remove items
- Place order (ACID transaction) with Alipay or WeChat Pay (sandbox)
- Real-time order tracking: `AWAITING_PAYMENT → PENDING → CONFIRMED → PREPARING → READY → COLLECTED`
- Cancel orders in `PENDING` state
- Leave star ratings and text reviews per order
- Notification badge on navbar — auto-updated on every page load

### Operator
- Dashboard showing pending and active orders with real-time status controls
- Full menu CRUD: create, edit, toggle availability, soft-delete items
- Dietary label management per menu item
- Sales report: daily revenue chart + top-selling items breakdown

### Admin
- User management: activate / deactivate student and operator accounts
- Stall management: activate / deactivate stalls (soft delete — history preserved)
- Platform-wide sales summary

---

## Architecture

The application follows a strict **5-layer pipeline**. Every HTTP request passes through all layers in order:

```
Browser
  │
  ▼
Filter Chain          LoginFilter · StudentFilter · OperatorFilter · AdminFilter · NotifCountFilter
  │
  ▼
Servlet (Controller)  Reads request params, delegates to Service, forwards to JSP
  │
  ▼
Service (Business)    All business rules, validations, and GoF design patterns live here
  │
  ▼
DAO (Data Access)     Raw JDBC + PreparedStatement — SQL only, no ORM
  │
  ▼
MySQL Database        9 normalised tables, FK constraints, soft-delete columns
```

---

## 10 GoF Design Patterns

| # | Pattern | Category | Where |
|---|---------|----------|-------|
| 1 | **Singleton** | Creational | `DBUtil` — Bill Pugh holder; one DB connection pool for the whole app |
| 2 | **Observer** | Behavioral | `OrderStatusSubject` / `NotificationObserver` — auto-notify student on every status change |
| 3 | **Strategy** | Behavioral | `MenuFilterStrategy` + `CompositeFilterStrategy` — combinable Halal/Vegetarian/Keyword filters |
| 4 | **Factory Method** | Creational | `NotificationMessageFactory` / `OrderStatusMessageFactory` — generate correct message text per status |
| 5 | **Decorator** | Structural | `HalalDecorator` / `VegetarianDecorator` / `SpicyDecorator` — stack dietary badges on menu items |
| 6 | **Template Method** | Behavioral | `BaseServlet` — defines `doGet`/`doPost` skeleton with shared error handling; subclasses fill `processGet`/`processPost` |
| 7 | **Command** | Behavioral | `ConfirmOrderCommand`, `PrepareOrderCommand`, etc. — each operator button = one encapsulated command object |
| 8 | **Builder** | Creational | `MenuItemBuilder` — fluent API for 9-field `MenuItem`; `build()` validates required fields |
| 9 | **Iterator** | Behavioral | `StallMenuCollection.createCategoryIterator()` — traverse menu items by category without exposing internal Map |
| 10 | **Composite** | Structural | `MenuCategoryGroup` + `MenuLeaf` — render category tree uniformly via `MenuComponent.print()` |

---

## Database Schema

```
users            id, username, email, password_hash, role (STUDENT|OPERATOR|ADMIN), is_active
stalls           id, operator_id, name, description, is_active
menu_items       id, stall_id, name, price, category, description, is_halal, is_vegetarian, is_spicy, is_available
cart             id, user_id, menu_item_id, quantity
orders           id, user_id, stall_id, status, total_amount, pickup_time, created_at
order_items      id, order_id, item_name*, item_price*, quantity   (* price snapshot at order time)
payments         id, order_id, method (ALIPAY|WECHAT), amount, transaction_id, paid_at
reviews          id, order_id, user_id, rating (1-5), comment, created_at
notifications    id, user_id, message, is_read, created_at
```

---

## Getting Started

### Prerequisites

- Java 17+
- Maven 3.8+
- MySQL 8.0
- Apache Tomcat 10.1.x

### 1 — Database setup

```sql
-- Run campuseats_setup.sql in MySQL Workbench or CLI
mysql -u root -p < campuseats_setup.sql
```

The SQL file creates the `campuseats` schema, all tables, and sample seed data (3 stalls, menus, one operator per stall).

Default DB credentials used in `DBUtil.java`:

```
URL:      jdbc:mysql://localhost:3306/campuseats?useSSL=false&serverTimezone=Asia/Shanghai&allowPublicKeyRetrieval=true&characterEncoding=UTF-8
User:     root
Password: 1234
```

Change in [`src/main/java/com/campuseats/config/DBUtil.java`](src/main/java/com/campuseats/config/DBUtil.java) if your MySQL credentials differ.

### 2 — Build

```bash
mvn clean package -DskipTests
```

Output: `target/CampusEats-1.0-SNAPSHOT.war`

### 3 — Deploy

Copy the WAR to Tomcat's `webapps/` directory and start Tomcat:

```bash
cp target/CampusEats-1.0-SNAPSHOT.war $CATALINA_HOME/webapps/CampusEats.war
$CATALINA_HOME/bin/startup.sh    # or startup.bat on Windows
```

### 4 — Open

```
http://localhost:8080/CampusEats/
```

### Default accounts (from seed data)

| Role | Username | Password |
|------|----------|----------|
| Admin | `admin` | `admin123` |
| Operator | `operator1` | `operator123` |
| Student | `student1` | `student123` |

---

## Project Structure

```
src/
└── main/
    ├── java/com/campuseats/
    │   ├── config/          DBUtil (Singleton)
    │   ├── filter/          LoginFilter, StudentFilter, OperatorFilter, AdminFilter, NotifCountFilter
    │   ├── model/           User, Stall, MenuItem, Order, OrderItem, Cart, Payment, Review, Notification …
    │   ├── dao/             UserDAO, MenuItemDAO, OrderDAO, CartDAO, PaymentDAO, ReviewDAO …
    │   ├── service/         AuthService, MenuService, OrderService, CartService, PaymentService …
    │   ├── servlet/
    │   │   ├── auth/        LoginServlet, RegisterServlet, LogoutServlet
    │   │   ├── student/     StudentMenuServlet, CartServlet, OrderPlaceServlet, PaymentServlet …
    │   │   ├── operator/    OperatorDashboardServlet, MenuManageServlet, OrderStatusServlet …
    │   │   └── admin/       AdminDashboardServlet, AdminUserServlet, AdminStallServlet …
    │   └── pattern/
    │       ├── observer/    OrderStatusSubject, OrderStatusObserver, NotificationObserver
    │       ├── strategy/    MenuFilterStrategy, HalalFilterStrategy, VegetarianFilterStrategy …
    │       ├── factory/     NotificationMessageFactory, OrderStatusMessageFactory
    │       ├── decorator/   MenuItemDisplay, HalalDecorator, VegetarianDecorator, SpicyDecorator …
    │       ├── command/     OrderCommand, ConfirmOrderCommand, CancelOrderCommand, OrderCommandInvoker …
    │       ├── builder/     MenuItemBuilder
    │       ├── iterator/    MenuItemCollection, StallMenuCollection
    │       ├── composite/   MenuComponent, MenuLeaf, MenuCategoryGroup, MenuTreeBuilder
    │       └── template/    BaseServlet
    └── webapp/
        └── WEB-INF/views/
            ├── auth/        login.jsp, register.jsp
            ├── student/     menu.jsp, cart.jsp, order-history.jsp, notifications.jsp …
            ├── operator/    dashboard.jsp, menu-manage.jsp, menu-form.jsp, sales-report.jsp …
            └── admin/       dashboard.jsp, users.jsp, stalls.jsp, report.jsp …
```

---

## Security Notes

- Passwords hashed with **BCrypt** (cost factor 12) — never stored in plain text
- All SQL via **PreparedStatement** — no string concatenation, SQL injection prevented
- Filter chain enforces authentication and role-based access on every request
- Service layer performs **ownership validation** (operators cannot modify another stall's data)
- Payment gateway is a **sandbox simulation** — no real money involved

---

## Intentional Scope Limitations

| Feature | Why excluded |
|---------|-------------|
| Spring / Spring Boot | Course requires pure Jakarta EE — demonstrates fundamental servlet knowledge |
| JPA / Hibernate | Raw JDBC shows explicit SQL proficiency |
| Real payment gateway | Requires merchant registration; sandbox proves the concept |
| Image uploads | Out of scope for architecture-focused assignment |
| GPS / delivery tracking | Campus canteen = self-pickup only, no routing needed |

---

## License

Academic use only. Not for commercial deployment.
