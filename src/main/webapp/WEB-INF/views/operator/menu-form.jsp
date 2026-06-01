<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${not empty editItem ? 'Edit' : 'Add'} Menu Item - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background: #f4f6f9; }
        .navbar-ce { background: #1a8a4a; }
        .btn-ce       { background: #1a8a4a; color:#fff; border:none; }
        .btn-ce:hover { background: #156b3a; color:#fff; }
        .card-main { border:none; border-radius:.75rem; }
    </style>
</head>
<body>

<nav class="navbar navbar-ce navbar-dark px-3">
    <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/operator/dashboard">CampusEats — Operator</a>
    <div class="d-flex align-items-center gap-3">
        <a href="${pageContext.request.contextPath}/operator/dashboard"
           class="text-white text-decoration-none small">Dashboard</a>
        <a href="${pageContext.request.contextPath}/operator/menu"
           class="text-white text-decoration-none small fw-semibold">Manage Menu</a>
        <a href="${pageContext.request.contextPath}/operator/report"
           class="text-white text-decoration-none small">Report</a>
        <span class="text-white small">Hello, <strong>${sessionScope.userName}</strong></span>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm">Logout</a>
    </div>
</nav>

<div class="container py-4" style="max-width:600px;">

    <nav aria-label="breadcrumb" class="mb-3">
        <ol class="breadcrumb">
            <li class="breadcrumb-item">
                <a href="${pageContext.request.contextPath}/operator/menu"
                   class="text-decoration-none" style="color:#1a8a4a;">Menu Management</a>
            </li>
            <li class="breadcrumb-item active">
                ${not empty editItem ? 'Edit Item' : 'Add New Item'}
            </li>
        </ol>
    </nav>

    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

    <div class="card card-main shadow-sm">
        <div class="card-header bg-white fw-semibold"
             style="border-radius:.75rem .75rem 0 0;">
            ${not empty editItem ? 'Edit Menu Item' : 'Add New Menu Item'}
        </div>
        <div class="card-body">
            <form method="post" action="${pageContext.request.contextPath}/operator/menu/item">
                <c:if test="${not empty editItem}">
                    <input type="hidden" name="itemId" value="${editItem.itemId}">
                </c:if>

                <div class="mb-3">
                    <label class="form-label fw-semibold">
                        Item Name <span class="text-danger">*</span>
                    </label>
                    <input type="text" class="form-control" name="name" required
                           value="${not empty editItem ? editItem.name : ''}">
                </div>

                <div class="mb-3">
                    <label class="form-label fw-semibold">Description</label>
                    <textarea class="form-control" name="description"
                              rows="2">${not empty editItem ? editItem.description : ''}</textarea>
                </div>

                <div class="row g-3 mb-3">
                    <div class="col-6">
                        <label class="form-label fw-semibold">
                            Price (¥) <span class="text-danger">*</span>
                        </label>
                        <input type="number" class="form-control" name="price"
                               step="0.01" min="0" required
                               value="${not empty editItem ? editItem.price : ''}">
                    </div>
                    <div class="col-6">
                        <label class="form-label fw-semibold">Category</label>
                        <input type="text" class="form-control" name="category"
                               placeholder="e.g. Food, Drinks"
                               value="${not empty editItem ? editItem.category : ''}">
                    </div>
                </div>

                <div class="mb-3">
                    <label class="form-label fw-semibold">Dietary Labels</label>
                    <div class="d-flex gap-4 flex-wrap">
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox"
                                   name="vegetarian" id="veg"
                                   ${(not empty editItem && editItem.vegetarian) ? 'checked' : ''}>
                            <label class="form-check-label" for="veg">Vegetarian</label>
                        </div>
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox"
                                   name="halal" id="halal"
                                   ${(not empty editItem && editItem.halal) ? 'checked' : ''}>
                            <label class="form-check-label" for="halal">Halal</label>
                        </div>
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox"
                                   name="spicy" id="spicy"
                                   ${(not empty editItem && editItem.spicy) ? 'checked' : ''}>
                            <label class="form-check-label" for="spicy">Spicy</label>
                        </div>
                    </div>
                </div>

                <c:if test="${not empty editItem}">
                    <div class="mb-3">
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox"
                                   name="available" id="avail"
                                   ${editItem.available ? 'checked' : ''}>
                            <label class="form-check-label" for="avail">
                                Available (visible to students)
                            </label>
                        </div>
                    </div>
                </c:if>

                <div class="d-flex gap-2 mt-4">
                    <button type="submit" class="btn btn-ce">
                        ${not empty editItem ? 'Save Changes' : 'Add Item'}
                    </button>
                    <a href="${pageContext.request.contextPath}/operator/menu"
                       class="btn btn-outline-secondary">Cancel</a>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
