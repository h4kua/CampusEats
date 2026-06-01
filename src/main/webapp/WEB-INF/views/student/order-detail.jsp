<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Order Detail #${order.orderId} - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background: #f4f6f9; }
        .navbar-ce { background: #1a8a4a; }
        .card-main { border: none; border-radius: .75rem; }
        .price-tag { color: #1a8a4a; font-weight: 700; }
    </style>
</head>
<body>

<nav class="navbar navbar-ce navbar-dark px-3">
    <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/student/menu">CampusEats</a>
    <div class="d-flex align-items-center gap-3">
        <a href="${pageContext.request.contextPath}/student/menu"
           class="text-white text-decoration-none small">Home</a>
        <a href="${pageContext.request.contextPath}/student/orders"
           class="text-white text-decoration-none small">My Orders</a>
        <a href="${pageContext.request.contextPath}/student/cart"
           class="text-white text-decoration-none small">Cart</a>
        <span class="text-white small">Hello, <strong>${sessionScope.userName}</strong></span>
        <a href="${pageContext.request.contextPath}/student/notifications"
           class="position-relative text-white text-decoration-none" title="Notifications">
            &#x1F514;<c:if test="${notifCount > 0}"><sup class="badge bg-danger rounded-pill" style="font-size:.6rem;">${notifCount}</sup></c:if>
        </a>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm">Logout</a>
    </div>
</nav>

<div class="container py-4" style="max-width:620px;">

    <nav aria-label="breadcrumb" class="mb-3">
        <ol class="breadcrumb">
            <li class="breadcrumb-item">
                <a href="${pageContext.request.contextPath}/student/orders"
                   class="text-decoration-none" style="color:#1a8a4a;">Order History</a>
            </li>
            <li class="breadcrumb-item active">Order #${order.orderId}</li>
        </ol>
    </nav>

    <!-- Order meta -->
    <div class="card card-main shadow-sm mb-3">
        <div class="card-body">
            <div class="d-flex justify-content-between align-items-start">
                <div>
                    <h5 class="fw-bold mb-1">Order #${order.orderId}</h5>
                    <div class="text-muted small">${order.stallName}</div>
                    <div class="text-muted small">${order.createdAt}</div>
                    <c:if test="${not empty order.pickupTime}">
                        <div class="text-muted small">Pickup: ${order.pickupTime}</div>
                    </c:if>
                </div>
                <div>
                    <c:choose>
                        <c:when test="${order.status == 'PENDING'}">
                            <span class="badge bg-warning text-dark fs-6">PENDING</span>
                        </c:when>
                        <c:when test="${order.status == 'CONFIRMED'}">
                            <span class="badge bg-primary fs-6">CONFIRMED</span>
                        </c:when>
                        <c:when test="${order.status == 'PREPARING'}">
                            <span class="badge bg-info text-dark fs-6">PREPARING</span>
                        </c:when>
                        <c:when test="${order.status == 'READY'}">
                            <span class="badge bg-success fs-6">READY &#x2714;</span>
                        </c:when>
                        <c:when test="${order.status == 'COLLECTED'}">
                            <span class="badge bg-secondary fs-6">COLLECTED</span>
                        </c:when>
                        <c:otherwise>
                            <span class="badge bg-danger fs-6">${order.status}</span>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </div>

    <!-- Line items -->
    <div class="card card-main shadow-sm mb-3">
        <div class="card-header bg-white fw-semibold"
             style="border-radius:.75rem .75rem 0 0;">Order Items</div>
        <div class="card-body p-0">
            <c:forEach var="oi" items="${order.items}" varStatus="st">
                <div class="d-flex justify-content-between align-items-center px-3 py-2
                             ${!st.last ? 'border-bottom' : ''}">
                    <div>
                        <div class="fw-semibold">${oi.itemName}</div>
                        <div class="text-muted small">
                            &#xa5;${oi.price} &times; ${oi.quantity}
                        </div>
                    </div>
                    <div class="d-flex align-items-center gap-2">
                        <span class="price-tag">&#xa5;${oi.subtotal}</span>
                        <c:if test="${order.status == 'COLLECTED'}">
                            <a href="${pageContext.request.contextPath}/student/review?itemId=${oi.itemId}"
                               class="btn btn-outline-warning btn-sm" style="white-space:nowrap;">
                                &#9733; Review
                            </a>
                        </c:if>
                    </div>
                </div>
            </c:forEach>
        </div>
        <div class="card-footer bg-white d-flex justify-content-between fw-bold fs-5"
             style="border-radius:0 0 .75rem .75rem;">
            <span>Total</span>
            <span class="price-tag">&#xa5;${order.totalPrice}</span>
        </div>
    </div>

    <a href="${pageContext.request.contextPath}/student/orders"
       class="btn btn-outline-secondary">&larr; Back to Order History</a>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
