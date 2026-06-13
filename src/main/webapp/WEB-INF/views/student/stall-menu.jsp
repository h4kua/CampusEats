<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${stall.name} - CampusEats</title>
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

        .menu-card { border: none; border-radius: .875rem; background: white; box-shadow: 0 1px 3px rgba(0,0,0,.07); transition: transform .18s, box-shadow .18s; }
        .menu-card:hover { transform: translateY(-3px); box-shadow: 0 8px 20px rgba(0,0,0,.09); }
        .btn-ce { background: #1a8a4a; color: white; border: none; font-weight: 500; border-radius: .5rem; }
        .btn-ce:hover { background: #156b3a; color: white; }
        .price { color: #1a8a4a; font-weight: 700; font-size: 1.05rem; }
        .star-val { color: #f59e0b; }

        .badge-veg   { background: #dcfce7 !important; color: #166534 !important; font-weight: 600; }
        .badge-halal { background: #e0f2fe !important; color: #075985 !important; font-weight: 600; }
        .badge-spicy { background: #fee2e2 !important; color: #991b1b !important; font-weight: 600; }

        .filter-card { border: 1px solid #e2e8f0; border-radius: .75rem; background: white; }
        .form-control:focus, .form-check-input:focus { border-color: #1a8a4a; box-shadow: 0 0 0 3px rgba(26,138,74,.1); }
        .form-check-input:checked { background-color: #1a8a4a; border-color: #1a8a4a; }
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

<div class="container py-4">

    <nav aria-label="breadcrumb" class="mb-3">
        <ol class="breadcrumb" style="font-size:.875rem;">
            <li class="breadcrumb-item">
                <a href="${pageContext.request.contextPath}/student/menu"
                   class="text-decoration-none" style="color:#1a8a4a;">All Stalls</a>
            </li>
            <li class="breadcrumb-item active fw-semibold">${stall.name}</li>
        </ol>
    </nav>

    <!-- Stall Header -->
    <div class="d-flex align-items-center gap-3 mb-4 p-3 bg-white rounded-3 shadow-sm">
        <div style="width:48px;height:48px;background:#dcfce7;border-radius:.75rem;display:flex;align-items:center;justify-content:center;flex-shrink:0;">
            <i class="bi bi-shop-window text-success" style="font-size:1.4rem;"></i>
        </div>
        <div>
            <h4 class="fw-bold mb-0">${stall.name}</h4>
            <p class="text-muted mb-0" style="font-size:.875rem;">
                <c:choose>
                    <c:when test="${not empty stall.description}">${stall.description}</c:when>
                    <c:otherwise>No description available.</c:otherwise>
                </c:choose>
            </p>
        </div>
    </div>

    <!-- Filter & Search -->
    <form method="get" action="${pageContext.request.contextPath}/student/menu"
          class="filter-card mb-4 p-3">
        <input type="hidden" name="stallId" value="${stall.stallId}">
        <div class="row g-2 align-items-center">
            <div class="col-md-4">
                <input type="text" class="form-control form-control-sm" name="q" value="${q}"
                       placeholder="Search items...">
            </div>
            <div class="col-auto d-flex gap-3">
                <div class="form-check mb-0">
                    <input class="form-check-input" type="checkbox" name="veg" value="1"
                           id="vegCheck" <c:if test="${vegOnly}">checked</c:if>>
                    <label class="form-check-label small" for="vegCheck">Vegetarian</label>
                </div>
                <div class="form-check mb-0">
                    <input class="form-check-input" type="checkbox" name="halal" value="1"
                           id="halalCheck" <c:if test="${halalOnly}">checked</c:if>>
                    <label class="form-check-label small" for="halalCheck">Halal</label>
                </div>
            </div>
            <div class="col-auto ms-auto d-flex gap-2">
                <button type="submit" class="btn btn-ce btn-sm">Search</button>
                <a href="${pageContext.request.contextPath}/student/menu?stallId=${stall.stallId}"
                   class="btn btn-outline-secondary btn-sm">Reset</a>
            </div>
        </div>
    </form>

    <!-- Menu Items -->
    <c:choose>
        <c:when test="${empty items}">
            <div class="text-center py-5">
                <i class="bi bi-search text-muted" style="font-size:2.5rem;"></i>
                <p class="text-muted fs-5 mt-3">No items match your search.</p>
                <a href="${pageContext.request.contextPath}/student/menu?stallId=${stall.stallId}"
                   class="btn btn-outline-success btn-sm mt-1">Show All</a>
            </div>
        </c:when>
        <c:otherwise>
            <p class="text-muted mb-3" style="font-size:.85rem;">${items.size()} items found</p>
            <div class="row row-cols-1 row-cols-md-2 row-cols-lg-3 g-3">
                <c:forEach var="item" items="${items}">
                    <div class="col">
                        <div class="menu-card h-100 d-flex flex-column p-3">

                            <!-- Name + Price -->
                            <div class="d-flex justify-content-between align-items-start mb-2">
                                <h6 class="fw-bold mb-0 me-2" style="font-size:.95rem;">${item.name}</h6>
                                <span class="price text-nowrap">&#xa5;${item.price}</span>
                            </div>

                            <!-- Description -->
                            <p class="text-muted flex-grow-1 mb-2" style="font-size:.83rem; line-height:1.55;">
                                <c:choose>
                                    <c:when test="${not empty item.description}">${item.description}</c:when>
                                    <c:otherwise>&mdash;</c:otherwise>
                                </c:choose>
                            </p>

                            <!-- Dietary Badges -->
                            <div class="mb-2 d-flex flex-wrap gap-1">
                                <c:if test="${not empty item.category}">
                                    <span class="badge text-bg-secondary" style="font-size:.72rem;">${item.category}</span>
                                </c:if>
                                <c:if test="${item.vegetarian}">
                                    <span class="badge badge-veg" style="font-size:.72rem;">Veg</span>
                                </c:if>
                                <c:if test="${item.halal}">
                                    <span class="badge badge-halal" style="font-size:.72rem;">Halal</span>
                                </c:if>
                                <c:if test="${item.spicy}">
                                    <span class="badge badge-spicy" style="font-size:.72rem;"><i class="bi bi-fire"></i> Spicy</span>
                                </c:if>
                            </div>

                            <!-- Rating -->
                            <div class="mb-3">
                                <c:choose>
                                    <c:when test="${item.avgRating > 0}">
                                        <span class="star-val"><i class="bi bi-star-fill"></i></span>
                                        <small class="text-muted ms-1">${item.avgRating}</small>
                                    </c:when>
                                    <c:otherwise>
                                        <small class="text-muted">No rating yet</small>
                                    </c:otherwise>
                                </c:choose>
                            </div>

                            <!-- Actions -->
                            <div class="d-flex gap-2">
                                <form method="post" class="flex-grow-1"
                                      action="${pageContext.request.contextPath}/student/cart/add">
                                    <input type="hidden" name="itemId"  value="${item.itemId}">
                                    <input type="hidden" name="stallId" value="${stall.stallId}">
                                    <button type="submit" class="btn btn-ce btn-sm w-100">
                                        <i class="bi bi-cart-plus me-1"></i>Add to Cart
                                    </button>
                                </form>
                                <a href="${pageContext.request.contextPath}/student/review?itemId=${item.itemId}"
                                   class="btn btn-outline-warning btn-sm" title="Reviews">
                                    <i class="bi bi-star-half"></i>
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
