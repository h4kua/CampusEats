<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Orders - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', system-ui, sans-serif; background: #f8fafc; color: #1e293b; }

        .navbar-ce { background: #1a8a4a; box-shadow: 0 1px 3px rgba(0,0,0,.15); padding: .5rem 1.25rem; }
        .nav-link-ce { color: rgba(255,255,255,.85); text-decoration: none; font-size: .825rem; font-weight: 500; padding: .3rem .6rem; border-radius: .375rem; transition: background .15s; }
        .nav-link-ce:hover { color: white; background: rgba(255,255,255,.15); }
        .nav-link-ce.current { color: white; font-weight: 600; }
        .nav-notif-btn { color: rgba(255,255,255,.85); font-size: 1rem; padding: .35rem .45rem; border-radius: .375rem; text-decoration: none; transition: background .15s; position: relative; }
        .nav-notif-btn:hover { color: white; background: rgba(255,255,255,.15); }
        .notif-badge { position: absolute; top: 0; right: 0; transform: translate(35%,-30%); background: #ef4444; color: white; font-size: .6rem; font-weight: 700; min-width: 16px; height: 16px; border-radius: 8px; display: flex; align-items: center; justify-content: center; padding: 0 3px; }

        .order-card { border: none; border-radius: .875rem; background: white; box-shadow: 0 1px 3px rgba(0,0,0,.07); }
        .btn-ce { background: #1a8a4a; color: white; border: none; font-weight: 500; border-radius: .5rem; }
        .btn-ce:hover { background: #156b3a; color: white; }
        .price { color: #1a8a4a; font-weight: 700; }

        .sp { display: inline-flex; align-items: center; gap: .3rem; padding: .28rem .7rem; border-radius: 999px; font-size: .75rem; font-weight: 600; }
        .sp-awaiting  { background: #fff7ed; color: #9a3412; }
        .sp-pending   { background: #fef3c7; color: #92400e; }
        .sp-confirmed { background: #dbeafe; color: #1e40af; }
        .sp-preparing { background: #e0f2fe; color: #075985; }
        .sp-ready     { background: #dcfce7; color: #166534; }
        .sp-collected { background: #f1f5f9; color: #475569; }
        .sp-cancelled { background: #fee2e2; color: #991b1b; }

        .btn-delete-hist {
            background: transparent;
            border: 1px solid #fca5a5;
            color: #ef4444;
            border-radius: .5rem;
            line-height: 1;
            padding: .3rem .5rem;
            transition: background .15s, color .15s;
        }
        .btn-delete-hist:hover {
            background: #fee2e2;
            color: #b91c1c;
            border-color: #ef4444;
        }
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
        <span class="nav-link-ce current"><i class="bi bi-receipt me-1"></i>My Orders</span>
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

<div class="container py-4" style="max-width:740px;">
    <h4 class="fw-bold mb-4 d-flex align-items-center gap-2">
        <i class="bi bi-receipt text-success"></i> My Orders
    </h4>

    <c:if test="${not empty paidOrderId}">
        <div class="alert alert-success alert-dismissible d-flex align-items-center gap-2">
            <i class="bi bi-check-circle-fill"></i>
            Payment confirmed for Order <strong>#${paidOrderId}</strong>.
            The operator will start preparing your food shortly.
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${not empty flashMsg}">
        <div class="alert alert-info alert-dismissible d-flex align-items-center gap-2">
            <i class="bi bi-info-circle-fill"></i>
            ${flashMsg}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

    <c:choose>
        <c:when test="${empty orders}">
            <div class="text-center py-5">
                <i class="bi bi-bag-x text-muted" style="font-size:3.5rem;"></i>
                <p class="text-muted fs-5 mt-3">No orders yet.</p>
                <a href="${pageContext.request.contextPath}/student/menu" class="btn btn-ce mt-2">Browse Menu</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="d-flex flex-column gap-3">
                <c:forEach var="order" items="${orders}">
                    <div class="order-card p-3">
                        <div class="d-flex justify-content-between align-items-start mb-3">
                            <div>
                                <div class="fw-bold" style="font-size:.95rem;">Order #${order.orderId}</div>
                                <div class="text-muted" style="font-size:.82rem;">
                                    <i class="bi bi-shop-window me-1"></i>${order.stallName}
                                </div>
                                <div class="text-muted" style="font-size:.8rem;">
                                    <i class="bi bi-clock me-1"></i><fmt:formatDate value="${order.createdAt}" pattern="dd MMM yyyy, HH:mm"/>
                                </div>
                            </div>
                            <div class="text-end">
                                <c:choose>
                                    <c:when test="${order.status == 'AWAITING_PAYMENT'}">
                                        <span class="sp sp-awaiting"><i class="bi bi-credit-card me-1"></i>Awaiting Payment</span>
                                    </c:when>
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
                                    <c:when test="${order.status == 'CANCELLED'}">
                                        <span class="sp sp-cancelled">Cancelled</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="sp" style="background:#f1f5f9;color:#475569;">${order.status}</span>
                                    </c:otherwise>
                                </c:choose>
                                <div class="price mt-1">&#xa5;${order.totalPrice}</div>
                            </div>
                        </div>
                        <div class="d-flex gap-2 flex-wrap">
                            <%-- Pay Now: only for unpaid orders --%>
                            <c:if test="${order.status == 'AWAITING_PAYMENT'}">
                                <a href="${pageContext.request.contextPath}/student/payment?orderId=${order.orderId}"
                                   class="btn btn-sm"
                                   style="background:#1677FF;color:white;font-weight:600;">
                                    <i class="bi bi-credit-card me-1"></i>Pay Now
                                </a>
                            </c:if>
                            <a href="${pageContext.request.contextPath}/student/orders?orderId=${order.orderId}"
                               class="btn btn-outline-secondary btn-sm">
                                <i class="bi bi-eye me-1"></i>View Detail
                            </a>
                            <%-- Cancel button: for AWAITING_PAYMENT and PENDING orders --%>
                            <c:if test="${order.status == 'AWAITING_PAYMENT' or order.status == 'PENDING'}">
                                <form method="post"
                                      action="${pageContext.request.contextPath}/student/order/cancel"
                                      onsubmit="return confirm('Cancel order #${order.orderId}?')">
                                    <input type="hidden" name="orderId" value="${order.orderId}">
                                    <button type="submit" class="btn btn-outline-danger btn-sm">
                                        <i class="bi bi-x-circle me-1"></i>Cancel Order
                                    </button>
                                </form>
                            </c:if>
                            <%-- Delete from history: only for terminal states --%>
                            <c:if test="${order.status == 'COLLECTED' or order.status == 'CANCELLED'}">
                                <form method="post"
                                      action="${pageContext.request.contextPath}/student/order/delete"
                                      onsubmit="return confirm('Remove Order #${order.orderId} from history? This cannot be undone.')">
                                    <input type="hidden" name="orderId" value="${order.orderId}">
                                    <button type="submit" class="btn btn-sm btn-delete-hist" title="Remove from history">
                                        <i class="bi bi-trash3"></i>
                                    </button>
                                </form>
                            </c:if>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
