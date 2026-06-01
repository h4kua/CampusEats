<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background: #f4f6f9; }
        .navbar-ce { background: #1a8a4a; }
        .btn-ce       { background: #1a8a4a; color:#fff; border:none; }
        .btn-ce:hover { background: #156b3a; color:#fff; }
        .card-main { border:none; border-radius:.75rem; }
        .kpi-icon  { font-size:2rem; }
    </style>
</head>
<body>

<nav class="navbar navbar-ce navbar-dark px-3">
    <span class="navbar-brand fw-bold">CampusEats — Admin</span>
    <div class="d-flex align-items-center gap-3">
        <a href="http://localhost:8081/report" target="_blank"
           class="text-white text-decoration-none small">&#x1F4CA; Sales Report</a>
        <span class="text-white small">Hello, <strong>${sessionScope.userName}</strong></span>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm">Logout</a>
    </div>
</nav>

<div class="container py-4">

    <c:if test="${not empty flashMsg}">
        <div class="alert alert-success alert-dismissible">
            ${flashMsg}<button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${not empty flashError}">
        <div class="alert alert-danger alert-dismissible">
            ${flashError}<button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

    <h4 class="fw-bold mb-4">&#x1F6E1;&#xFE0F; Admin Dashboard</h4>

    <!-- KPI Cards -->
    <div class="row g-3 mb-4">
        <div class="col-md-3">
            <div class="card card-main shadow-sm h-100">
                <div class="card-body d-flex align-items-center gap-3">
                    <span class="kpi-icon">&#x1F393;</span>
                    <div>
                        <div class="text-muted small">Total Students</div>
                        <div class="fs-4 fw-bold">${totalStudents}</div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card card-main shadow-sm h-100">
                <div class="card-body d-flex align-items-center gap-3">
                    <span class="kpi-icon">&#x1F373;</span>
                    <div>
                        <div class="text-muted small">Operators</div>
                        <div class="fs-4 fw-bold">${totalOperators}</div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card card-main shadow-sm h-100">
                <div class="card-body d-flex align-items-center gap-3">
                    <span class="kpi-icon">&#x1F37D;&#xFE0F;</span>
                    <div>
                        <div class="text-muted small">Active Stalls</div>
                        <div class="fs-4 fw-bold">${totalStalls}</div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card card-main shadow-sm h-100">
                <div class="card-body d-flex align-items-center gap-3">
                    <span class="kpi-icon">&#x1F4B0;</span>
                    <div>
                        <div class="text-muted small">Today's Revenue</div>
                        <div class="fs-4 fw-bold" style="color:#1a8a4a;">
                            &#xa5;<fmt:formatNumber value="${todayRevenue}" pattern="#,##0.00"/>
                        </div>
                        <div class="text-muted small">${todayOrders} orders</div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="row g-4">

        <!-- Stall Management -->
        <div class="col-lg-6">
            <div class="card card-main shadow-sm">
                <div class="card-header bg-white fw-semibold d-flex justify-content-between align-items-center"
                     style="border-radius:.75rem .75rem 0 0;">
                    &#x1F37D;&#xFE0F; Stall Management
                    <button class="btn btn-ce btn-sm" data-bs-toggle="modal" data-bs-target="#createStallModal">
                        + New Stall
                    </button>
                </div>
                <div class="card-body p-0">
                    <table class="table table-hover mb-0">
                        <thead class="table-light">
                            <tr><th>Stall</th><th>Operator</th><th>Status</th><th></th></tr>
                        </thead>
                        <tbody>
                            <c:forEach var="s" items="${allStalls}">
                                <tr>
                                    <td class="fw-semibold">${s.name}</td>
                                    <td class="text-muted small">${s.operatorName}</td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${s.active}">
                                                <span class="badge bg-success">Active</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-secondary">Inactive</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <form method="post"
                                              action="${pageContext.request.contextPath}/admin/stall">
                                            <input type="hidden" name="action"  value="toggle">
                                            <input type="hidden" name="stallId" value="${s.stallId}">
                                            <input type="hidden" name="active"  value="${!s.active}">
                                            <button type="submit"
                                                    class="btn btn-sm ${s.active ? 'btn-outline-danger' : 'btn-outline-success'}">
                                                ${s.active ? 'Deactivate' : 'Activate'}
                                            </button>
                                        </form>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- User Management -->
        <div class="col-lg-6">
            <div class="card card-main shadow-sm">
                <div class="card-header bg-white fw-semibold d-flex justify-content-between align-items-center"
                     style="border-radius:.75rem .75rem 0 0;">
                    &#x1F465; User Management
                    <button class="btn btn-ce btn-sm" data-bs-toggle="modal" data-bs-target="#createUserModal">
                        + New Account
                    </button>
                </div>
                <div class="card-body p-0" style="max-height:420px;overflow-y:auto;">
                    <table class="table table-hover mb-0">
                        <thead class="table-light">
                            <tr><th>Name</th><th>Role</th><th>Status</th><th></th></tr>
                        </thead>
                        <tbody>
                            <c:forEach var="u" items="${allUsers}">
                                <c:if test="${u.role != 'ADMIN'}">
                                <tr>
                                    <td>
                                        <div class="fw-semibold">${u.fullName}</div>
                                        <div class="text-muted small">${u.email}</div>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${u.role == 'OPERATOR'}">
                                                <span class="badge bg-info text-dark">OPERATOR</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-light text-dark border">STUDENT</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${u.active}">
                                                <span class="badge bg-success">Active</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-danger">Suspended</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <form method="post"
                                              action="${pageContext.request.contextPath}/admin/user">
                                            <input type="hidden" name="action" value="toggle">
                                            <input type="hidden" name="userId" value="${u.userId}">
                                            <input type="hidden" name="active" value="${!u.active}">
                                            <button type="submit"
                                                    class="btn btn-sm ${u.active ? 'btn-outline-danger' : 'btn-outline-success'}">
                                                ${u.active ? 'Suspend' : 'Restore'}
                                            </button>
                                        </form>
                                    </td>
                                </tr>
                                </c:if>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

    </div>
</div>

<!-- Create Stall Modal -->
<div class="modal fade" id="createStallModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <form method="post" action="${pageContext.request.contextPath}/admin/stall">
                <input type="hidden" name="action" value="create">
                <div class="modal-header">
                    <h5 class="modal-title">Create New Stall</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Stall Name <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" name="name" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Description</label>
                        <textarea class="form-control" name="description" rows="2"></textarea>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Assign Operator <span class="text-danger">*</span></label>
                        <select class="form-select" name="operatorId" required>
                            <option value="">— Select operator —</option>
                            <c:forEach var="op" items="${operators}">
                                <option value="${op.userId}">${op.fullName} (${op.email})</option>
                            </c:forEach>
                        </select>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-ce">Create Stall</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Create User / Operator Modal -->
<div class="modal fade" id="createUserModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <form method="post" action="${pageContext.request.contextPath}/admin/user">
                <input type="hidden" name="action" value="create">
                <div class="modal-header">
                    <h5 class="modal-title">Create New Account</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Full Name <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" name="fullName" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Email <span class="text-danger">*</span></label>
                        <input type="email" class="form-control" name="email" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Password <span class="text-danger">*</span></label>
                        <input type="password" class="form-control" name="password" required minlength="6">
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Role</label>
                        <select class="form-select" name="role">
                            <option value="OPERATOR">Stall Operator</option>
                            <option value="ADMIN">Administrator</option>
                        </select>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-ce">Create Account</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
