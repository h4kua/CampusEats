<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Menu Management - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background: #f4f6f9; }
        .navbar-ce { background: #1a8a4a; }
        .btn-ce       { background: #1a8a4a; color:#fff; border:none; }
        .btn-ce:hover { background: #156b3a; color:#fff; }
        .card-main { border:none; border-radius:.75rem; }
        .row-unavail td { opacity:.5; }
    </style>
</head>
<body>

<nav class="navbar navbar-ce navbar-dark px-3">
    <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/operator/dashboard">CampusEats — Operator</a>
    <div class="d-flex align-items-center gap-3">
        <a href="${pageContext.request.contextPath}/operator/dashboard"
           class="text-white text-decoration-none small">Dashboard</a>
        <span class="text-white small fw-semibold">Manage Menu</span>
        <a href="${pageContext.request.contextPath}/operator/report"
           class="text-white text-decoration-none small">Report</a>
        <span class="text-white small">Hello, <strong>${sessionScope.userName}</strong></span>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm">Logout</a>
    </div>
</nav>

<div class="container py-4">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h4 class="fw-bold mb-0">Menu Management</h4>
            <c:if test="${not empty stall}">
                <small class="text-muted">${stall.name}</small>
            </c:if>
        </div>
        <a href="${pageContext.request.contextPath}/operator/menu/item" class="btn btn-ce">
            + Add New Item
        </a>
    </div>

    <c:if test="${not empty flashMsg}">
        <div class="alert alert-success alert-dismissible">
            ${flashMsg}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

    <c:choose>
        <c:when test="${empty items}">
            <div class="text-center py-5 text-muted">
                <p>No menu items yet.</p>
                <a href="${pageContext.request.contextPath}/operator/menu/item"
                   class="btn btn-ce btn-sm">Add First Item</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="card card-main shadow-sm">
                <div class="card-body p-0">
                    <table class="table table-hover mb-0 align-middle">
                        <thead class="table-light">
                            <tr>
                                <th>Name</th>
                                <th>Category</th>
                                <th>Price</th>
                                <th>Tags</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="item" items="${items}">
                                <tr class="${!item.available ? 'row-unavail' : ''}">
                                    <td class="fw-semibold">${item.name}</td>
                                    <td>
                                        <c:if test="${not empty item.category}">
                                            <span class="badge text-bg-secondary">${item.category}</span>
                                        </c:if>
                                    </td>
                                    <td style="color:#1a8a4a;font-weight:700;">&#xa5;${item.price}</td>
                                    <td>
                                        <c:if test="${item.vegetarian}"><span class="badge" style="background:#28a745;" title="Vegetarian">V</span> </c:if>
                                        <c:if test="${item.halal}"><span class="badge" style="background:#17a2b8;" title="Halal">H</span> </c:if>
                                        <c:if test="${item.spicy}"><span class="badge" style="background:#dc3545;" title="Spicy">S</span></c:if>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${item.available}">
                                                <span class="badge bg-success">Available</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-secondary">Unavailable</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <div class="d-flex gap-1">
                                            <a href="${pageContext.request.contextPath}/operator/menu/item?itemId=${item.itemId}"
                                               class="btn btn-outline-primary btn-sm">Edit</a>
                                            <form method="post"
                                                  action="${pageContext.request.contextPath}/operator/menu">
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
                                                <button type="submit" class="btn btn-sm btn-outline-danger"
                                                        title="Delete">&#x1F5D1;</button>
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
