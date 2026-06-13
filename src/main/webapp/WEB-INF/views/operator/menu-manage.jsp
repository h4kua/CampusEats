<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Menu Management - CampusEats</title>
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
        .card-ce { border: none; border-radius: .875rem; background: white; box-shadow: 0 1px 3px rgba(0,0,0,.07); }
        .row-unavail td { opacity: .5; }
        .price { color: #1a8a4a; font-weight: 700; }
        .badge-veg   { background: #dcfce7; color: #166534; }
        .badge-halal { background: #e0f2fe; color: #075985; }
        .badge-spicy { background: #fee2e2; color: #991b1b; }
        .table th { font-size: .8rem; text-transform: uppercase; letter-spacing: .04em; color: #6b7280; }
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
        <a href="${pageContext.request.contextPath}/operator/dashboard" class="nav-link-ce">Dashboard</a>
        <span class="nav-link-ce current"><i class="bi bi-menu-button-wide me-1"></i>Manage Menu</span>
        <a href="${pageContext.request.contextPath}/operator/report" class="nav-link-ce">Report</a>
        <span class="text-white-50 mx-1 small">|</span>
        <span class="text-white small" style="font-size:.825rem;">Hello, <strong>${sessionScope.userName}</strong></span>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm ms-1">
            <i class="bi bi-box-arrow-right me-1"></i>Logout
        </a>
    </div>
</nav>

<div class="container py-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h4 class="fw-bold mb-0">Menu Management</h4>
            <c:if test="${not empty stall}">
                <small class="text-muted"><i class="bi bi-shop-window me-1"></i>${stall.name}</small>
            </c:if>
        </div>
        <a href="${pageContext.request.contextPath}/operator/menu/item" class="btn btn-ce">
            <i class="bi bi-plus-lg me-1"></i>Add New Item
        </a>
    </div>

    <c:if test="${not empty flashMsg}">
        <div class="alert alert-success alert-dismissible d-flex align-items-center gap-2">
            <i class="bi bi-check-circle-fill"></i>${flashMsg}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

    <c:choose>
        <c:when test="${empty items}">
            <div class="text-center py-5">
                <i class="bi bi-menu-button-wide text-muted" style="font-size:3rem;"></i>
                <p class="text-muted mt-3">No menu items yet.</p>
                <a href="${pageContext.request.contextPath}/operator/menu/item"
                   class="btn btn-ce btn-sm mt-1">Add First Item</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="card-ce">
                <div class="table-responsive">
                    <table class="table table-hover mb-0 align-middle">
                        <thead class="table-light">
                            <tr>
                                <th class="ps-3">Name</th>
                                <th>Category</th>
                                <th>Price</th>
                                <th>Labels</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="item" items="${items}">
                                <tr class="${!item.available ? 'row-unavail' : ''}">
                                    <td class="fw-semibold ps-3" style="font-size:.9rem;">${item.name}</td>
                                    <td>
                                        <c:if test="${not empty item.category}">
                                            <span class="badge text-bg-secondary" style="font-size:.72rem;">${item.category}</span>
                                        </c:if>
                                    </td>
                                    <td class="price">&#xa5;${item.price}</td>
                                    <td>
                                        <div class="d-flex gap-1">
                                            <c:if test="${item.vegetarian}"><span class="badge badge-veg" style="font-size:.68rem;">Veg</span></c:if>
                                            <c:if test="${item.halal}"><span class="badge badge-halal" style="font-size:.68rem;">Halal</span></c:if>
                                            <c:if test="${item.spicy}"><span class="badge badge-spicy" style="font-size:.68rem;"><i class="bi bi-fire"></i></span></c:if>
                                        </div>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${item.available}">
                                                <span class="badge bg-success" style="font-size:.72rem;">Available</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-secondary" style="font-size:.72rem;">Unavailable</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <div class="d-flex gap-1 flex-wrap">
                                            <a href="${pageContext.request.contextPath}/operator/menu/item?itemId=${item.itemId}"
                                               class="btn btn-outline-primary btn-sm">
                                                <i class="bi bi-pencil"></i>
                                            </a>
                                            <form method="post" action="${pageContext.request.contextPath}/operator/menu">
                                                <input type="hidden" name="itemId"    value="${item.itemId}">
                                                <input type="hidden" name="available" value="${item.available ? '0' : '1'}">
                                                <button type="submit"
                                                        class="btn btn-sm ${item.available ? 'btn-outline-warning' : 'btn-outline-success'}">
                                                    ${item.available ? 'Disable' : 'Enable'}
                                                </button>
                                            </form>
                                            <form method="post"
                                                  action="${pageContext.request.contextPath}/operator/menu"
                                                  onsubmit="return confirm('Delete ${item.name}?')">
                                                <input type="hidden" name="itemId" value="${item.itemId}">
                                                <input type="hidden" name="action" value="delete">
                                                <button type="submit" class="btn btn-sm btn-outline-danger" title="Delete">
                                                    <i class="bi bi-trash3"></i>
                                                </button>
                                            </form>
                                        </div>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
