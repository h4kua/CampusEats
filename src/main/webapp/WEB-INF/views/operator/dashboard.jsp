<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Operator Dashboard - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background: #f4f6f9; }
        .navbar-ce { background: #1a8a4a; }
        .btn-ce       { background: #1a8a4a; color:#fff; border:none; }
        .btn-ce:hover { background: #156b3a; color:#fff; }
        .order-card { border-radius:.75rem; border:none; border-left-width:4px; border-left-style:solid; }
        .order-pending   { border-left-color:#ffc107; background:#fff3cd; }
        .order-confirmed { border-left-color:#0d6efd; background:#cce5ff; }
        .order-preparing { border-left-color:#0dcaf0; background:#d1ecf1; }
        .order-ready     { border-left-color:#198754; background:#d4edda; }
        .order-done      { border-left-color:#adb5bd; background:#f8f9fa; opacity:.75; }
        .item-row { font-size:.85rem; padding:.15rem 0; }
        .badge-veg   { background:#28a745 !important; font-size:.65rem; }
        .badge-halal { background:#17a2b8 !important; font-size:.65rem; }
        .badge-spicy { background:#dc3545 !important; font-size:.65rem; }
    </style>
</head>
<body>

<nav class="navbar navbar-ce navbar-dark px-3">
    <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/operator/dashboard">CampusEats — Operator</a>
    <div class="d-flex align-items-center gap-3">
        <span class="text-white small fw-semibold">Dashboard</span>
        <a href="${pageContext.request.contextPath}/operator/menu"
           class="text-white text-decoration-none small">Manage Menu</a>
        <a href="${pageContext.request.contextPath}/operator/report"
           class="text-white text-decoration-none small">Report</a>
        <span class="text-white small">Hello, <strong>${sessionScope.userName}</strong></span>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm">Logout</a>
    </div>
</nav>

<div class="container py-4">

    <c:if test="${not empty flashMsg}">
        <div class="alert alert-success alert-dismissible">
            ${flashMsg}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

    <c:if test="${not empty stall}">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h4 class="fw-bold mb-0">${stall.name}</h4>
                <small class="text-muted">Incoming Orders — sorted by urgency</small>
            </div>
            <a href="${pageContext.request.contextPath}/operator/menu" class="btn btn-ce btn-sm">
                Manage Menu
            </a>
        </div>

        <c:choose>
            <c:when test="${empty orders}">
                <div class="text-center py-5 text-muted fs-5">No orders yet.</div>
            </c:when>
            <c:otherwise>
                <div class="d-flex flex-column gap-3" id="orderList">
                    <c:forEach var="order" items="${orders}">

                        <%-- Card colour class by status --%>
                        <c:set var="cardClass" value="order-done"/>
                        <c:if test="${order.status == 'PENDING'}">  <c:set var="cardClass" value="order-pending"/></c:if>
                        <c:if test="${order.status == 'CONFIRMED'}"><c:set var="cardClass" value="order-confirmed"/></c:if>
                        <c:if test="${order.status == 'PREPARING'}"><c:set var="cardClass" value="order-preparing"/></c:if>
                        <c:if test="${order.status == 'READY'}">    <c:set var="cardClass" value="order-ready"/></c:if>

                        <div class="card shadow-sm order-card ${cardClass} p-3 dismissible-order">

                            <%-- Header row: order info + dismiss button --%>
                            <div class="d-flex justify-content-between align-items-start flex-wrap gap-2 mb-2">
                                <div>
                                    <div class="fw-bold">
                                        Order #${order.orderId}
                                        <span class="text-muted fw-normal ms-1">${order.userName}</span>
                                    </div>
                                    <div class="text-muted small">${order.createdAt}</div>
                                    <c:if test="${not empty order.pickupTime}">
                                        <div class="text-muted small">&#x23F0; Pickup: ${order.pickupTime}</div>
                                    </c:if>
                                    <div class="fw-bold mt-1" style="color:#1a8a4a;">
                                        &#xa5;${order.totalPrice}
                                    </div>
                                </div>

                                <%-- Status action buttons + X dismiss --%>
                                <div class="d-flex flex-wrap gap-1 align-items-center">
                                    <c:choose>
                                        <c:when test="${order.status == 'PENDING'}">
                                            <form method="post" action="${pageContext.request.contextPath}/operator/order/status">
                                                <input type="hidden" name="orderId" value="${order.orderId}">
                                                <input type="hidden" name="status"  value="CONFIRMED">
                                                <button class="btn btn-primary btn-sm">&#x2713; Confirm</button>
                                            </form>
                                            <form method="post" action="${pageContext.request.contextPath}/operator/order/status">
                                                <input type="hidden" name="orderId" value="${order.orderId}">
                                                <input type="hidden" name="status"  value="CANCELLED">
                                                <button class="btn btn-outline-danger btn-sm">Reject</button>
                                            </form>
                                        </c:when>
                                        <c:when test="${order.status == 'CONFIRMED'}">
                                            <form method="post" action="${pageContext.request.contextPath}/operator/order/status">
                                                <input type="hidden" name="orderId" value="${order.orderId}">
                                                <input type="hidden" name="status"  value="PREPARING">
                                                <button class="btn btn-info btn-sm text-dark">&#x1F373; Prepare</button>
                                            </form>
                                        </c:when>
                                        <c:when test="${order.status == 'PREPARING'}">
                                            <form method="post" action="${pageContext.request.contextPath}/operator/order/status">
                                                <input type="hidden" name="orderId" value="${order.orderId}">
                                                <input type="hidden" name="status"  value="READY">
                                                <button class="btn btn-success btn-sm">&#x1F514; Ready</button>
                                            </form>
                                        </c:when>
                                        <c:when test="${order.status == 'READY'}">
                                            <form method="post" action="${pageContext.request.contextPath}/operator/order/status">
                                                <input type="hidden" name="orderId" value="${order.orderId}">
                                                <input type="hidden" name="status"  value="COLLECTED">
                                                <button class="btn btn-secondary btn-sm">&#x2705; Collected</button>
                                            </form>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-secondary">${order.status}</span>
                                        </c:otherwise>
                                    </c:choose>

                                    <%-- X dismiss button (hide card from view) --%>
                                    <button type="button" class="btn-close ms-1"
                                            onclick="this.closest('.dismissible-order').remove()"
                                            title="Dismiss"></button>
                                </div>
                            </div>

                            <%-- Items list with dietary badges --%>
                            <c:if test="${not empty order.items}">
                                <div class="border-top pt-2">
                                    <c:forEach var="oi" items="${order.items}">
                                        <div class="item-row d-flex align-items-center gap-2">
                                            <span class="text-muted">${oi.quantity}&times;</span>
                                            <span class="fw-semibold">${oi.itemName}</span>
                                            <c:if test="${oi.vegetarian}">
                                                <span class="badge badge-veg">V</span>
                                            </c:if>
                                            <c:if test="${oi.halal}">
                                                <span class="badge badge-halal">H</span>
                                            </c:if>
                                            <c:if test="${oi.spicy}">
                                                <span class="badge badge-spicy">&#x1F336;</span>
                                            </c:if>
                                            <span class="text-muted ms-auto">&#xa5;${oi.subtotal}</span>
                                        </div>
                                    </c:forEach>
                                </div>
                            </c:if>

                        </div>

                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </c:if>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
