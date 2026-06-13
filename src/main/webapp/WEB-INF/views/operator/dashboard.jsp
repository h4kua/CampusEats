<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Operator Dashboard - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', system-ui, sans-serif; background: #f8fafc; color: #1e293b; }

        .navbar-ce { background: #1a8a4a; box-shadow: 0 1px 3px rgba(0,0,0,.15); padding: .5rem 1.25rem; }
        .nav-link-ce { color: rgba(255,255,255,.85); text-decoration: none; font-size: .825rem; font-weight: 500; padding: .3rem .6rem; border-radius: .375rem; transition: background .15s; }
        .nav-link-ce:hover { color: white; background: rgba(255,255,255,.15); }
        .nav-link-ce.current { color: white; font-weight: 600; background: rgba(255,255,255,.12); }

        .btn-ce { background: #1a8a4a; color: white; border: none; font-weight: 500; border-radius: .5rem; }
        .btn-ce:hover { background: #156b3a; color: white; }

        .order-card {
            border-radius: .875rem; border: none;
            border-left-width: 4px; border-left-style: solid;
            box-shadow: 0 1px 3px rgba(0,0,0,.07);
        }
        .order-pending   { border-left-color: #f59e0b; background: #fffbeb; }
        .order-confirmed { border-left-color: #3b82f6; background: #eff6ff; }
        .order-preparing { border-left-color: #06b6d4; background: #ecfeff; }
        .order-ready     { border-left-color: #16a34a; background: #f0fdf4; }

        .item-row { font-size: .83rem; padding: .18rem 0; }
        .badge-veg   { background: #dcfce7 !important; color: #166534 !important; font-size: .65rem; font-weight: 700; }
        .badge-halal { background: #e0f2fe !important; color: #075985 !important; font-size: .65rem; font-weight: 700; }
        .badge-spicy { background: #fee2e2 !important; color: #991b1b !important; font-size: .65rem; font-weight: 700; }

        .price { color: #1a8a4a; font-weight: 700; }

        /* ── Status action buttons ── */
        .btn-action {
            border: none; border-radius: .625rem; font-weight: 600;
            font-size: .8rem; padding: .45rem .9rem;
            display: inline-flex; align-items: center; gap: .35rem;
            cursor: pointer; transition: filter .15s, transform .1s;
        }
        .btn-action:hover   { filter: brightness(.9); transform: translateY(-1px); }
        .btn-action:active  { transform: translateY(0); }

        /* Confirm  — green */
        .btn-confirm  { background: #16a34a; color: white; }
        /* Preparing — cyan */
        .btn-prepare  { background: #0891b2; color: white; }
        /* Ready     — amber */
        .btn-ready    { background: #d97706; color: white; }
        /* Collected — slate */
        .btn-collect  { background: #475569; color: white; }
        /* Reject    — red outline */
        .btn-reject   { background: transparent; border: 1.5px solid #ef4444; color: #ef4444; }
        .btn-reject:hover { background: #fee2e2; filter: none; }

        /* Status pill on card header */
        .status-pill {
            display: inline-flex; align-items: center; gap: .25rem;
            padding: .25rem .65rem; border-radius: 999px;
            font-size: .72rem; font-weight: 700; letter-spacing: .03em;
        }
        .pill-pending   { background: #fef3c7; color: #92400e; }
        .pill-confirmed { background: #dbeafe; color: #1e40af; }
        .pill-preparing { background: #cffafe; color: #0e7490; }
        .pill-ready     { background: #dcfce7; color: #166534; }
    </style>
</head>
<body>

<nav class="navbar navbar-ce navbar-dark">
    <a class="navbar-brand fw-bold d-flex align-items-center gap-2"
       href="${pageContext.request.contextPath}/operator/dashboard">
        <i class="bi bi-bag-heart-fill"></i> CampusEats
        <small class="fw-normal opacity-75 ms-1" style="font-size:.7rem;">Operator</small>
    </a>
    <div class="d-flex align-items-center gap-1">
        <span class="nav-link-ce current"><i class="bi bi-speedometer2 me-1"></i>Dashboard</span>
        <a href="${pageContext.request.contextPath}/operator/menu" class="nav-link-ce">Manage Menu</a>
        <a href="${pageContext.request.contextPath}/operator/report" class="nav-link-ce">Report</a>
        <span class="text-white-50 mx-1 small">|</span>
        <span class="text-white small" style="font-size:.825rem;">Hello, <strong>${sessionScope.userName}</strong></span>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm ms-1">
            <i class="bi bi-box-arrow-right me-1"></i>Logout
        </a>
    </div>
</nav>

<div class="container py-4">

    <c:if test="${not empty flashMsg}">
        <div class="alert alert-success alert-dismissible d-flex align-items-center gap-2">
            <i class="bi bi-check-circle-fill"></i>${flashMsg}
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
                <small class="text-muted">
                    <i class="bi bi-sort-down me-1"></i>Incoming orders — sorted by urgency
                </small>
            </div>
            <a href="${pageContext.request.contextPath}/operator/menu" class="btn btn-ce btn-sm">
                <i class="bi bi-menu-button-wide me-1"></i>Manage Menu
            </a>
        </div>

        <c:choose>
            <c:when test="${empty orders}">
                <div class="text-center py-5">
                    <i class="bi bi-inbox text-muted" style="font-size:3rem;"></i>
                    <p class="text-muted fs-5 mt-3">No orders yet.</p>
                </div>
            </c:when>
            <c:otherwise>
                <div class="d-flex flex-column gap-3" id="orderList">
                    <c:forEach var="order" items="${orders}">

                        <c:set var="cardClass" value="order-pending"/>
                        <c:if test="${order.status == 'CONFIRMED'}"><c:set var="cardClass" value="order-confirmed"/></c:if>
                        <c:if test="${order.status == 'PREPARING'}"><c:set var="cardClass" value="order-preparing"/></c:if>
                        <c:if test="${order.status == 'READY'}">    <c:set var="cardClass" value="order-ready"/></c:if>

                        <div class="order-card ${cardClass} p-3">

                            <!-- Header row -->
                            <div class="d-flex justify-content-between align-items-start flex-wrap gap-2 mb-2">
                                <div>
                                    <div class="fw-bold d-flex align-items-center gap-2">
                                        Order #${order.orderId}
                                        <span class="text-muted fw-normal" style="font-size:.875rem;">${order.userName}</span>
                                        <%-- Status pill --%>
                                        <c:choose>
                                            <c:when test="${order.status == 'PENDING'}">
                                                <span class="status-pill pill-pending"><i class="bi bi-hourglass-split"></i>Pending</span>
                                            </c:when>
                                            <c:when test="${order.status == 'CONFIRMED'}">
                                                <span class="status-pill pill-confirmed"><i class="bi bi-check-circle"></i>Confirmed</span>
                                            </c:when>
                                            <c:when test="${order.status == 'PREPARING'}">
                                                <span class="status-pill pill-preparing"><i class="bi bi-fire"></i>Preparing</span>
                                            </c:when>
                                            <c:when test="${order.status == 'READY'}">
                                                <span class="status-pill pill-ready"><i class="bi bi-bell-fill"></i>Ready</span>
                                            </c:when>
                                        </c:choose>
                                    </div>
                                    <div class="text-muted" style="font-size:.8rem;">
                                        <i class="bi bi-clock me-1"></i><fmt:formatDate value="${order.createdAt}" pattern="dd MMM yyyy, HH:mm"/>
                                    </div>
                                    <c:if test="${not empty order.pickupTime}">
                                        <div class="text-muted" style="font-size:.8rem;">
                                            <i class="bi bi-alarm me-1"></i>Pickup: <fmt:formatDate value="${order.pickupTime}" pattern="HH:mm"/>
                                        </div>
                                    </c:if>
                                    <div class="price mt-1">&#xa5;${order.totalPrice}</div>
                                </div>

                                <!-- Action buttons -->
                                <div class="d-flex flex-wrap gap-2 align-items-center">
                                    <c:choose>
                                        <c:when test="${order.status == 'PENDING'}">
                                            <form method="post" action="${pageContext.request.contextPath}/operator/order/status">
                                                <input type="hidden" name="orderId" value="${order.orderId}">
                                                <input type="hidden" name="status"  value="CONFIRMED">
                                                <button type="submit" class="btn-action btn-confirm">
                                                    <i class="bi bi-check-lg"></i>Confirm Order
                                                </button>
                                            </form>
                                            <form method="post" action="${pageContext.request.contextPath}/operator/order/status"
                                                  onsubmit="return confirm('Reject Order #${order.orderId}?')">
                                                <input type="hidden" name="orderId" value="${order.orderId}">
                                                <input type="hidden" name="status"  value="CANCELLED">
                                                <button type="submit" class="btn-action btn-reject">
                                                    <i class="bi bi-x-lg"></i>Reject
                                                </button>
                                            </form>
                                        </c:when>
                                        <c:when test="${order.status == 'CONFIRMED'}">
                                            <form method="post" action="${pageContext.request.contextPath}/operator/order/status">
                                                <input type="hidden" name="orderId" value="${order.orderId}">
                                                <input type="hidden" name="status"  value="PREPARING">
                                                <button type="submit" class="btn-action btn-prepare">
                                                    <i class="bi bi-fire"></i>Start Preparing
                                                </button>
                                            </form>
                                        </c:when>
                                        <c:when test="${order.status == 'PREPARING'}">
                                            <form method="post" action="${pageContext.request.contextPath}/operator/order/status">
                                                <input type="hidden" name="orderId" value="${order.orderId}">
                                                <input type="hidden" name="status"  value="READY">
                                                <button type="submit" class="btn-action btn-ready">
                                                    <i class="bi bi-bell-fill"></i>Mark Ready
                                                </button>
                                            </form>
                                        </c:when>
                                        <c:when test="${order.status == 'READY'}">
                                            <form method="post" action="${pageContext.request.contextPath}/operator/order/status">
                                                <input type="hidden" name="orderId" value="${order.orderId}">
                                                <input type="hidden" name="status"  value="COLLECTED">
                                                <button type="submit" class="btn-action btn-collect">
                                                    <i class="bi bi-check-all"></i>Mark Collected
                                                </button>
                                            </form>
                                        </c:when>
                                    </c:choose>
                                </div>
                            </div>

                            <!-- Items list -->
                            <c:if test="${not empty order.items}">
                                <div class="border-top pt-2 mt-1">
                                    <c:forEach var="oi" items="${order.items}">
                                        <div class="item-row d-flex align-items-center gap-2">
                                            <span class="text-muted">${oi.quantity}&times;</span>
                                            <span class="fw-semibold">${oi.itemName}</span>
                                            <c:if test="${oi.vegetarian}">
                                                <span class="badge badge-veg">Veg</span>
                                            </c:if>
                                            <c:if test="${oi.halal}">
                                                <span class="badge badge-halal">Halal</span>
                                            </c:if>
                                            <c:if test="${oi.spicy}">
                                                <span class="badge badge-spicy"><i class="bi bi-fire"></i></span>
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
