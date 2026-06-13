<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Canteen Stalls - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', system-ui, sans-serif; background: #f8fafc; color: #1e293b; }

        /* Navbar */
        .navbar-ce {
            background: #1a8a4a;
            box-shadow: 0 1px 3px rgba(0,0,0,.15);
            padding: .5rem 1.25rem;
        }
        .nav-link-ce {
            color: rgba(255,255,255,.85); text-decoration: none;
            font-size: .825rem; font-weight: 500;
            padding: .3rem .6rem; border-radius: .375rem;
            transition: background .15s;
        }
        .nav-link-ce:hover { color: white; background: rgba(255,255,255,.15); }
        .nav-link-ce.current { color: white; font-weight: 600; background: rgba(255,255,255,.12); }
        .nav-notif-btn {
            color: rgba(255,255,255,.85); font-size: 1rem;
            padding: .35rem .45rem; border-radius: .375rem;
            text-decoration: none; transition: background .15s; position: relative;
        }
        .nav-notif-btn:hover { color: white; background: rgba(255,255,255,.15); }
        .notif-badge {
            position: absolute; top: 0; right: 0;
            transform: translate(35%, -30%);
            background: #ef4444; color: white; font-size: .6rem; font-weight: 700;
            min-width: 16px; height: 16px; border-radius: 8px;
            display: flex; align-items: center; justify-content: center;
            padding: 0 3px; line-height: 1;
        }

        /* Stall card */
        .stall-card {
            border: none; border-radius: .875rem; background: white;
            box-shadow: 0 1px 3px rgba(0,0,0,.07), 0 1px 2px rgba(0,0,0,.05);
            transition: transform .18s ease, box-shadow .18s ease;
            overflow: hidden;
        }
        .stall-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 10px 25px rgba(0,0,0,.1);
        }
        .stall-header {
            height: 90px; background: linear-gradient(135deg, #d1fae5, #a7f3d0);
            display: flex; align-items: center; justify-content: center;
        }
        .stall-header .stall-icon {
            width: 52px; height: 52px; background: white; border-radius: .875rem;
            display: flex; align-items: center; justify-content: center;
            box-shadow: 0 2px 8px rgba(0,0,0,.1);
        }
        .btn-ce { background: #1a8a4a; color: white; border: none; font-weight: 500; border-radius: .5rem; }
        .btn-ce:hover { background: #156b3a; color: white; }

        /* Active order banner */
        .active-order-card {
            border: none; border-radius: .75rem; background: white;
            border-left: 4px solid #1a8a4a;
            box-shadow: 0 1px 3px rgba(0,0,0,.07);
        }
        .status-pill {
            display: inline-flex; align-items: center; gap: .3rem;
            padding: .25rem .65rem; border-radius: 999px;
            font-size: .75rem; font-weight: 600;
        }
        .sp-pending   { background: #fef3c7; color: #92400e; }
        .sp-confirmed { background: #dbeafe; color: #1e40af; }
        .sp-preparing { background: #e0f2fe; color: #075985; }
        .sp-ready     { background: #dcfce7; color: #166534; }
    </style>
</head>
<body>

<nav class="navbar navbar-ce navbar-dark">
    <a class="navbar-brand fw-bold d-flex align-items-center gap-2"
       href="${pageContext.request.contextPath}/student/menu">
        <i class="bi bi-bag-heart-fill"></i> CampusEats
    </a>
    <div class="d-flex align-items-center gap-1">
        <span class="nav-link-ce current">Home</span>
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

<div class="container py-4">

    <%-- Active orders banner --%>
    <c:if test="${not empty activeOrders}">
        <div class="mb-4">
            <div class="d-flex justify-content-between align-items-center mb-2">
                <h6 class="fw-semibold mb-0 d-flex align-items-center gap-2">
                    <i class="bi bi-clock-history text-success"></i>
                    Active Orders
                </h6>
                <a href="${pageContext.request.contextPath}/student/orders"
                   class="btn btn-outline-success btn-sm">View All &rarr;</a>
            </div>
            <div class="d-flex flex-column gap-2">
                <c:forEach var="ao" items="${activeOrders}">
                    <div class="active-order-card active-order-card-el">
                        <div class="card-body py-2 px-3 d-flex justify-content-between align-items-center flex-wrap gap-2">
                            <div>
                                <span class="fw-semibold" style="font-size:.9rem;">Order #${ao.orderId}</span>
                                <span class="text-muted ms-2" style="font-size:.825rem;">${ao.stallName}</span>
                                <span class="text-muted ms-2" style="font-size:.8rem;"><fmt:formatDate value="${ao.createdAt}" pattern="dd MMM yyyy, HH:mm"/></span>
                            </div>
                            <div class="d-flex align-items-center gap-2">
                                <c:choose>
                                    <c:when test="${ao.status == 'PENDING'}">
                                        <span class="status-pill sp-pending">Pending</span>
                                    </c:when>
                                    <c:when test="${ao.status == 'CONFIRMED'}">
                                        <span class="status-pill sp-confirmed">Confirmed</span>
                                    </c:when>
                                    <c:when test="${ao.status == 'PREPARING'}">
                                        <span class="status-pill sp-preparing">Preparing</span>
                                    </c:when>
                                    <c:when test="${ao.status == 'READY'}">
                                        <span class="status-pill sp-ready"><i class="bi bi-check-circle-fill"></i> Ready</span>
                                    </c:when>
                                </c:choose>
                                <a href="${pageContext.request.contextPath}/student/orders?orderId=${ao.orderId}"
                                   class="btn btn-outline-secondary btn-sm" style="font-size:.78rem;">Detail</a>
                                <button type="button" class="btn-close"
                                        onclick="this.closest('.active-order-card-el').remove()"
                                        title="Dismiss" style="font-size:.7rem;"></button>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </div>
    </c:if>

    <div class="mb-4">
        <h4 class="fw-bold mb-1">Canteen Stalls</h4>
        <p class="text-muted mb-0" style="font-size:.9rem;">Select a stall to browse its menu.</p>
    </div>

    <c:if test="${not empty error}">
        <div class="alert alert-danger alert-dismissible">
            ${error}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <c:choose>
        <c:when test="${empty stalls}">
            <div class="text-center py-5">
                <i class="bi bi-shop text-muted" style="font-size:3rem;"></i>
                <p class="text-muted fs-5 mt-3">No stalls available at the moment.</p>
                <p class="text-muted small">Please contact admin for more information.</p>
            </div>
        </c:when>
        <c:otherwise>
            <div class="row row-cols-1 row-cols-md-2 row-cols-lg-3 g-4">
                <c:forEach var="stall" items="${stalls}">
                    <div class="col">
                        <div class="stall-card h-100 d-flex flex-column">
                            <div class="stall-header">
                                <div class="stall-icon">
                                    <i class="bi bi-shop-window text-success" style="font-size:1.5rem;"></i>
                                </div>
                            </div>
                            <div class="card-body d-flex flex-column p-3">
                                <h5 class="fw-bold mb-1" style="font-size:1rem;">${stall.name}</h5>
                                <p class="text-muted flex-grow-1 mb-2" style="font-size:.85rem; line-height:1.55;">
                                    <c:choose>
                                        <c:when test="${not empty stall.description}">${stall.description}</c:when>
                                        <c:otherwise>No description available.</c:otherwise>
                                    </c:choose>
                                </p>
                                <p class="mb-3">
                                    <small class="text-muted">
                                        <i class="bi bi-person me-1"></i>${stall.operatorName}
                                    </small>
                                </p>
                                <a href="${pageContext.request.contextPath}/student/menu?stallId=${stall.stallId}"
                                   class="btn btn-ce w-100">
                                    View Menu <i class="bi bi-arrow-right ms-1"></i>
                                </a>
                            </div>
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
