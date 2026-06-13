<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Order #${order.orderId} - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', system-ui, sans-serif; background: #f8fafc; color: #1e293b; }

        .navbar-ce { background: #1a8a4a; box-shadow: 0 1px 3px rgba(0,0,0,.15); padding: .5rem 1.25rem; }
        .nav-link-ce { color: rgba(255,255,255,.85); text-decoration: none; font-size: .825rem; font-weight: 500; padding: .3rem .6rem; border-radius: .375rem; transition: background .15s; }
        .nav-link-ce:hover { color: white; background: rgba(255,255,255,.15); }
        .nav-notif-btn { color: rgba(255,255,255,.85); font-size: 1rem; padding: .35rem .45rem; border-radius: .375rem; text-decoration: none; transition: background .15s; position: relative; }
        .nav-notif-btn:hover { color: white; background: rgba(255,255,255,.15); }
        .notif-badge { position: absolute; top: 0; right: 0; transform: translate(35%,-30%); background: #ef4444; color: white; font-size: .6rem; font-weight: 700; min-width: 16px; height: 16px; border-radius: 8px; display: flex; align-items: center; justify-content: center; padding: 0 3px; }

        .card-ce { border: none; border-radius: .875rem; background: white; box-shadow: 0 1px 3px rgba(0,0,0,.07); }
        .price { color: #1a8a4a; font-weight: 700; }
        .item-row { border-bottom: 1px solid #f1f5f9; }
        .item-row:last-child { border-bottom: none; }

        .sp { display: inline-flex; align-items: center; gap: .3rem; padding: .3rem .75rem; border-radius: 999px; font-size: .8rem; font-weight: 600; }
        .sp-pending   { background: #fef3c7; color: #92400e; }
        .sp-confirmed { background: #dbeafe; color: #1e40af; }
        .sp-preparing { background: #e0f2fe; color: #075985; }
        .sp-ready     { background: #dcfce7; color: #166534; }
        .sp-collected { background: #f1f5f9; color: #475569; }
        .sp-cancelled { background: #fee2e2; color: #991b1b; }
    </style>
</head>
<body>

<nav class="navbar navbar-ce navbar-dark">
    <a class="navbar-brand fw-bold d-flex align-items-center gap-2"
       href="${pageContext.request.contextPath}/student/menu">
        <i class="bi bi-bag-heart-fill"></i> CampusEats
    </a>
    <div class="d-flex align-items-center gap-1">
        <a href="${pageContext.request.contextPath}/student/menu" class="nav-link-ce">Home</a>
        <a href="${pageContext.request.contextPath}/student/orders" class="nav-link-ce">My Orders</a>
        <a href="${pageContext.request.contextPath}/student/cart" class="nav-link-ce">Cart</a>
        <span class="text-white-50 mx-1 small">|</span>
        <span class="text-white small" style="font-size:.825rem;">Hello, <strong>${sessionScope.userName}</strong></span>
        <a href="${pageContext.request.contextPath}/student/notifications"
           class="nav-notif-btn ms-1" title="Notifications">
            <i class="bi bi-bell-fill"></i>
            <c:if test="${notifCount > 0}">
                <span class="notif-badge">${notifCount}</span>
            </c:if>
        </a>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm ms-1">
            <i class="bi bi-box-arrow-right me-1"></i>Logout
        </a>
    </div>
</nav>

<div class="container py-4" style="max-width:600px;">

    <nav aria-label="breadcrumb" class="mb-3">
        <ol class="breadcrumb" style="font-size:.875rem;">
            <li class="breadcrumb-item">
                <a href="${pageContext.request.contextPath}/student/orders"
                   class="text-decoration-none" style="color:#1a8a4a;">Order History</a>
            </li>
            <li class="breadcrumb-item active">Order #${order.orderId}</li>
        </ol>
    </nav>

    <!-- Order meta -->
    <div class="card-ce p-4 mb-3">
        <div class="d-flex justify-content-between align-items-start">
            <div>
                <h5 class="fw-bold mb-2">Order #${order.orderId}</h5>
                <div class="text-muted mb-1" style="font-size:.85rem;">
                    <i class="bi bi-shop-window me-1"></i>${order.stallName}
                </div>
                <div class="text-muted mb-1" style="font-size:.82rem;">
                    <i class="bi bi-clock me-1"></i><fmt:formatDate value="${order.createdAt}" pattern="dd MMM yyyy, HH:mm"/>
                </div>
                <c:if test="${not empty order.pickupTime}">
                    <div class="text-muted" style="font-size:.82rem;">
                        <i class="bi bi-alarm me-1"></i>Pickup: <fmt:formatDate value="${order.pickupTime}" pattern="dd MMM yyyy, HH:mm"/>
                    </div>
                </c:if>
            </div>
            <div>
                <c:choose>
                    <c:when test="${order.status == 'PENDING'}">
                        <span class="sp sp-pending">Pending</span>
                    </c:when>
                    <c:when test="${order.status == 'CONFIRMED'}">
                        <span class="sp sp-confirmed">Confirmed</span>
                    </c:when>
                    <c:when test="${order.status == 'PREPARING'}">
                        <span class="sp sp-preparing">Preparing</span>
                    </c:when>
                    <c:when test="${order.status == 'READY'}">
                        <span class="sp sp-ready"><i class="bi bi-check-circle-fill"></i> Ready</span>
                    </c:when>
                    <c:when test="${order.status == 'COLLECTED'}">
                        <span class="sp sp-collected">Collected</span>
                    </c:when>
                    <c:otherwise>
                        <span class="sp sp-cancelled">${order.status}</span>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>

    <!-- Line items -->
    <div class="card-ce mb-3">
        <div class="px-4 py-2 border-bottom fw-semibold" style="font-size:.875rem; color:#475569;">Order Items</div>
        <c:forEach var="oi" items="${order.items}">
            <div class="item-row px-4 py-3 d-flex justify-content-between align-items-center">
                <div>
                    <div class="fw-semibold" style="font-size:.9rem;">${oi.itemName}</div>
                    <div class="text-muted" style="font-size:.8rem;">&#xa5;${oi.price} &times; ${oi.quantity}</div>
                </div>
                <div class="d-flex align-items-center gap-2">
                    <span class="price">&#xa5;${oi.subtotal}</span>
                    <c:if test="${order.status == 'COLLECTED'}">
                        <a href="${pageContext.request.contextPath}/student/review?itemId=${oi.itemId}"
                           class="btn btn-outline-warning btn-sm" style="white-space:nowrap; font-size:.78rem;">
                            <i class="bi bi-star me-1"></i>Review
                        </a>
                    </c:if>
                </div>
            </div>
        </c:forEach>
        <div class="px-4 py-3 d-flex justify-content-between fw-bold border-top" style="background:#f8fafc; border-radius: 0 0 .875rem .875rem;">
            <span>Total</span>
            <span class="price" style="font-size:1.1rem;">&#xa5;${order.totalPrice}</span>
        </div>
    </div>

    <a href="${pageContext.request.contextPath}/student/orders"
       class="btn btn-outline-secondary">
        <i class="bi bi-arrow-left me-1"></i>Back to Orders
    </a>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
