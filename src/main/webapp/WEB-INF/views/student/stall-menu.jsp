<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${stall.name} - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background: #f4f6f9; }
        .navbar-ce { background: #1a8a4a; }
        .menu-card { border: none; border-radius: .75rem; transition: transform .15s, box-shadow .15s; }
        .menu-card:hover { transform: translateY(-3px); box-shadow: 0 .5rem 1rem rgba(0,0,0,.12) !important; }
        .btn-ce       { background: #1a8a4a; color: #fff; border: none; }
        .btn-ce:hover { background: #156b3a; color: #fff; }
        .price-tag    { color: #1a8a4a; font-weight: 700; font-size: 1.05rem; }
        .star         { color: #ffc107; }
        .badge-veg    { background-color: #28a745 !important; }
        .badge-halal  { background-color: #17a2b8 !important; }
        .badge-spicy  { background-color: #dc3545 !important; }
        .filter-card  { border-radius: .75rem; border: none; }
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

<div class="container py-4">

    <!-- Breadcrumb -->
    <nav aria-label="breadcrumb" class="mb-3">
        <ol class="breadcrumb">
            <li class="breadcrumb-item">
                <a href="${pageContext.request.contextPath}/student/menu"
                   class="text-decoration-none" style="color:#1a8a4a;">All Stalls</a>
            </li>
            <li class="breadcrumb-item active fw-semibold">${stall.name}</li>
        </ol>
    </nav>

    <!-- Stall Header -->
    <div class="card shadow-sm mb-4" style="border-radius:.75rem;border:none;">
        <div class="card-body">
            <h4 class="fw-bold mb-1">&#x1F37D;&#xFE0F; ${stall.name}</h4>
            <p class="text-muted mb-0">
                <c:choose>
                    <c:when test="${not empty stall.description}">${stall.description}</c:when>
                    <c:otherwise>No description available.</c:otherwise>
                </c:choose>
            </p>
        </div>
    </div>

    <!-- Filter & Search -->
    <form method="get" action="${pageContext.request.contextPath}/student/menu"
          class="card shadow-sm filter-card mb-4">
        <input type="hidden" name="stallId" value="${stall.stallId}">
        <div class="card-body">
            <div class="row g-2 align-items-center">
                <div class="col-md-4">
                    <input type="text" class="form-control" name="q" value="${q}"
                           placeholder="Search menu&hellip;">
                </div>
                <div class="col-auto d-flex gap-3">
                    <div class="form-check mb-0">
                        <input class="form-check-input" type="checkbox" name="veg" value="1"
                               id="vegCheck" <c:if test="${vegOnly}">checked</c:if>>
                        <label class="form-check-label" for="vegCheck">Vegetarian</label>
                    </div>
                    <div class="form-check mb-0">
                        <input class="form-check-input" type="checkbox" name="halal" value="1"
                               id="halalCheck" <c:if test="${halalOnly}">checked</c:if>>
                        <label class="form-check-label" for="halalCheck">Halal</label>
                    </div>
                </div>
                <div class="col-auto ms-auto d-flex gap-2">
                    <button type="submit" class="btn btn-ce">Search</button>
                    <a href="${pageContext.request.contextPath}/student/menu?stallId=${stall.stallId}"
                       class="btn btn-outline-secondary">Reset</a>
                </div>
            </div>
        </div>
    </form>

    <!-- Menu Items -->
    <c:choose>
        <c:when test="${empty items}">
            <div class="text-center py-5">
                <p class="text-muted fs-5">No items match your search.</p>
                <a href="${pageContext.request.contextPath}/student/menu?stallId=${stall.stallId}"
                   class="btn btn-outline-success btn-sm mt-2">Show All</a>
            </div>
        </c:when>
        <c:otherwise>
            <p class="text-muted small mb-3">${items.size()} items found</p>
            <div class="row row-cols-1 row-cols-md-2 row-cols-lg-3 g-3">
                <c:forEach var="item" items="${items}">
                    <div class="col">
                        <div class="card h-100 menu-card shadow-sm">
                            <div class="card-body d-flex flex-column">

                                <!-- Name + Price -->
                                <div class="d-flex justify-content-between align-items-start mb-2">
                                    <h6 class="fw-bold mb-0 me-2">${item.name}</h6>
                                    <span class="price-tag text-nowrap">&#xa5;${item.price}</span>
                                </div>

                                <!-- Description -->
                                <p class="text-muted small flex-grow-1 mb-2">
                                    <c:choose>
                                        <c:when test="${not empty item.description}">${item.description}</c:when>
                                        <c:otherwise>-</c:otherwise>
                                    </c:choose>
                                </p>

                                <!-- Dietary Badges -->
                                <div class="mb-2">
                                    <c:if test="${not empty item.category}">
                                        <span class="badge text-bg-secondary">${item.category}</span>
                                    </c:if>
                                    <c:if test="${item.vegetarian}">
                                        <span class="badge badge-veg ms-1">Vegetarian</span>
                                    </c:if>
                                    <c:if test="${item.halal}">
                                        <span class="badge badge-halal ms-1">Halal</span>
                                    </c:if>
                                    <c:if test="${item.spicy}">
                                        <span class="badge badge-spicy ms-1">Spicy</span>
                                    </c:if>
                                </div>

                                <!-- Rating -->
                                <div class="mb-3">
                                    <c:choose>
                                        <c:when test="${item.avgRating > 0}">
                                            <span class="star">&#9733;</span>
                                            <small class="text-muted">${item.avgRating}</small>
                                        </c:when>
                                        <c:otherwise>
                                            <small class="text-muted">No rating yet</small>
                                        </c:otherwise>
                                    </c:choose>
                                </div>

                                <!-- Add to Cart + Review link -->
                                <div class="d-flex gap-2">
                                    <form method="post" class="flex-grow-1"
                                          action="${pageContext.request.contextPath}/student/cart/add">
                                        <input type="hidden" name="itemId"  value="${item.itemId}">
                                        <input type="hidden" name="stallId" value="${stall.stallId}">
                                        <button type="submit" class="btn btn-ce btn-sm w-100">
                                            + Add to Cart
                                        </button>
                                    </form>
                                    <a href="${pageContext.request.contextPath}/student/review?itemId=${item.itemId}"
                                       class="btn btn-outline-warning btn-sm" title="View Reviews">
                                        &#9733;
                                    </a>
                                </div>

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
