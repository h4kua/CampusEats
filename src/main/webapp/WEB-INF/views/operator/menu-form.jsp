<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${not empty editItem ? 'Edit' : 'Add'} Menu Item - CampusEats</title>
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

        .form-control, .form-select {
            border-color: #e2e8f0; border-radius: .5rem; font-size: .9rem;
        }
        .form-control:focus, .form-select:focus {
            border-color: #1a8a4a;
            box-shadow: 0 0 0 3px rgba(26,138,74,.1);
        }
        .form-check-input:checked {
            background-color: #1a8a4a;
            border-color: #1a8a4a;
        }
        .form-label { font-size: .875rem; }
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
        <a href="${pageContext.request.contextPath}/operator/menu" class="nav-link-ce current">Manage Menu</a>
        <a href="${pageContext.request.contextPath}/operator/report" class="nav-link-ce">Report</a>
        <span class="text-white-50 mx-1 small">|</span>
        <span class="text-white small" style="font-size:.825rem;">Hello, <strong>${sessionScope.userName}</strong></span>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm ms-1">
            <i class="bi bi-box-arrow-right me-1"></i>Logout
        </a>
    </div>
</nav>

<div class="container py-4" style="max-width:580px;">

    <nav aria-label="breadcrumb" class="mb-3">
        <ol class="breadcrumb" style="font-size:.875rem;">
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

    <div class="card-ce">
        <div class="px-4 py-3 border-bottom fw-semibold" style="font-size:.9rem; color:#374151;">
            <i class="bi bi-${not empty editItem ? 'pencil' : 'plus-circle'} me-2 text-success"></i>
            ${not empty editItem ? 'Edit Menu Item' : 'Add New Menu Item'}
        </div>
        <div class="p-4">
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
                            Price (&#xa5;) <span class="text-danger">*</span>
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
                            <label class="form-check-label small" for="veg">Vegetarian</label>
                        </div>
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox"
                                   name="halal" id="halal"
                                   ${(not empty editItem && editItem.halal) ? 'checked' : ''}>
                            <label class="form-check-label small" for="halal">Halal</label>
                        </div>
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox"
                                   name="spicy" id="spicy"
                                   ${(not empty editItem && editItem.spicy) ? 'checked' : ''}>
                            <label class="form-check-label small" for="spicy">Spicy</label>
                        </div>
                    </div>
                </div>

                <c:if test="${not empty editItem}">
                    <div class="mb-3">
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox"
                                   name="available" id="avail"
                                   ${editItem.available ? 'checked' : ''}>
                            <label class="form-check-label small" for="avail">
                                Available (visible to students)
                            </label>
                        </div>
                    </div>
                </c:if>

                <div class="d-flex gap-2 mt-4 pt-2 border-top">
                    <button type="submit" class="btn btn-ce">
                        <i class="bi bi-${not empty editItem ? 'check-lg' : 'plus-lg'} me-1"></i>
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
