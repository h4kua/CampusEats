<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Select a Stall - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background: #f4f6f9; }
        .navbar-ce { background: #1a8a4a; }
        .stall-card {
            transition: transform .15s, box-shadow .15s;
            border: none;
            border-radius: .75rem;
        }
        .stall-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 .75rem 1.5rem rgba(0,0,0,.12) !important;
        }
        .btn-ce { background: #1a8a4a; color: #fff; border: none; border-radius: .5rem; }
        .btn-ce:hover { background: #156b3a; color: #fff; }
    </style>
</head>
<body>

<nav class="navbar navbar-ce navbar-dark px-3">
    <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/student/menu">CampusEats</a>
    <div class="d-flex align-items-center gap-3">
        <span class="text-white small fw-semibold">Home</span>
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

<div class="container py-4">

    <%-- Active orders banner --%>
    <c:if test="${not empty activeOrders}">
        <div class="mb-4">
            <div class="d-flex justify-content-between align-items-center mb-2">
                <h6 class="fw-bold mb-0">&#x23F3; Active Orders</h6>
                <a href="${pageContext.request.contextPath}/student/orders"
                   class="btn btn-outline-success btn-sm">View All Orders &rarr;</a>
            </div>
            <div class="d-flex flex-column gap-2">
                <c:forEach var="ao" items="${activeOrders}">
                    <div class="card shadow-sm active-order-card"
                         style="border-left:4px solid #1a8a4a;border-radius:.65rem;">
                        <div class="card-body py-2 px-3 d-flex justify-content-between align-items-center flex-wrap gap-2">
                            <div>
                                <span class="fw-bold">Order #${ao.orderId}</span>
                                <span class="text-muted ms-2 small">${ao.stallName}</span>
                                <span class="text-muted ms-2 small">${ao.createdAt}</span>
                            </div>
                            <div class="d-flex align-items-center gap-2">
                                <c:choose>
                                    <c:when test="${ao.status == 'PENDING'}">
                                        <span class="badge bg-warning text-dark">Pending</span>
                                    </c:when>
                                    <c:when test="${ao.status == 'CONFIRMED'}">
                                        <span class="badge bg-primary">Confirmed</span>
                                    </c:when>
                                    <c:when test="${ao.status == 'PREPARING'}">
                                        <span class="badge bg-info text-dark">Preparing</span>
                                    </c:when>
                                    <c:when test="${ao.status == 'READY'}">
                                        <span class="badge bg-success">Ready &#x2714;</span>
                                    </c:when>
                                </c:choose>
                                <a href="${pageContext.request.contextPath}/student/orders?orderId=${ao.orderId}"
                                   class="btn btn-outline-secondary btn-sm">Detail</a>
                                <button type="button" class="btn-close btn-close-sm"
                                        onclick="this.closest('.active-order-card').remove()"
                                        title="Dismiss"></button>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </div>
    </c:if>

    <div class="mb-4">
        <h4 class="fw-bold mb-1">Canteen Stalls</h4>
        <p class="text-muted mb-0">Select a stall to view its available menu.</p>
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
                <p class="text-muted fs-5">No stalls available at the moment.</p>
                <p class="text-muted small">Please contact admin for more information.</p>
            </div>
        </c:when>
        <c:otherwise>
            <div class="row row-cols-1 row-cols-md-2 row-cols-lg-3 g-4">
                <c:forEach var="stall" items="${stalls}">
                    <div class="col">
                        <div class="card h-100 stall-card shadow-sm">
                            <div class="card-body d-flex flex-column">
                                <div class="mb-2" style="font-size:2rem;">&#x1F37D;&#xFE0F;</div>
                                <h5 class="card-title fw-bold mb-1">${stall.name}</h5>
                                <p class="card-text text-muted small flex-grow-1">
                                    <c:choose>
                                        <c:when test="${not empty stall.description}">${stall.description}</c:when>
                                        <c:otherwise>No description available.</c:otherwise>
                                    </c:choose>
                                </p>
                                <p class="card-text mb-3">
                                    <small class="text-muted fst-italic">Operator: ${stall.operatorName}</small>
                                </p>
                                <a href="${pageContext.request.contextPath}/student/menu?stallId=${stall.stallId}"
                                   class="btn btn-ce w-100">View Menu &#x2192;</a>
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
