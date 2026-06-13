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
        .price { color: #1a8a4a; font-weight: 700; }

        .kpi-icon-box {
            width: 52px; height: 52px; border-radius: .75rem;
            display: flex; align-items: center; justify-content: center; flex-shrink: 0;
        }
        .table th { font-size: .78rem; text-transform: uppercase; letter-spacing: .04em; color: #6b7280; }
        .form-control, .form-select { border-color: #e2e8f0; border-radius: .5rem; font-size: .9rem; }
        .form-control:focus, .form-select:focus { border-color: #1a8a4a; box-shadow: 0 0 0 3px rgba(26,138,74,.1); }
    </style>
</head>
<body>

<nav class="navbar navbar-ce navbar-dark">
    <a class="navbar-brand fw-bold d-flex align-items-center gap-2"
       href="${pageContext.request.contextPath}/admin/dashboard">
        <i class="bi bi-bag-heart-fill"></i> CampusEats
        <small class="fw-normal opacity-75 ms-1" style="font-size:.7rem;">Admin</small>
    </a>
    <div class="d-flex align-items-center gap-1">
        <span class="nav-link-ce current"><i class="bi bi-speedometer2 me-1"></i>Dashboard</span>
        <a href="${pageContext.request.contextPath}/admin/report" class="nav-link-ce">Sales Report</a>
        <span class="text-white-50 mx-1 small">|</span>
        <span class="text-white small" style="font-size:.825rem;">Hello, <strong>${sessionScope.userName}</strong></span>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm ms-1">
            <i class="bi bi-box-arrow-right me-1"></i>Logout
        </a>
    </div>
</nav>

<div class="container py-4">

    <c:if test="${not empty flashMsg}">
        <div class="alert alert-success alert-dismissible d-flex align-items-center gap-2">
            <i class="bi bi-check-circle-fill"></i>${flashMsg}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${not empty flashError}">
        <div class="alert alert-danger alert-dismissible d-flex align-items-center gap-2">
            <i class="bi bi-exclamation-circle-fill"></i>${flashError}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

    <h4 class="fw-bold mb-4">Admin Dashboard</h4>

    <!-- KPI Cards -->
    <div class="row g-3 mb-4">
        <div class="col-md-3">
            <div class="card-ce p-3 d-flex align-items-center gap-3">
                <div class="kpi-icon-box" style="background:#f0f9ff;">
                    <i class="bi bi-mortarboard-fill" style="font-size:1.35rem; color:#0284c7;"></i>
                </div>
                <div>
                    <div class="text-muted" style="font-size:.8rem;">Total Students</div>
                    <div class="fw-bold" style="font-size:1.6rem; line-height:1.1;">${totalStudents}</div>
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card-ce p-3 d-flex align-items-center gap-3">
                <div class="kpi-icon-box" style="background:#fdf4ff;">
                    <i class="bi bi-person-badge-fill" style="font-size:1.35rem; color:#7c3aed;"></i>
                </div>
                <div>
                    <div class="text-muted" style="font-size:.8rem;">Operators</div>
                    <div class="fw-bold" style="font-size:1.6rem; line-height:1.1;">${totalOperators}</div>
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card-ce p-3 d-flex align-items-center gap-3">
                <div class="kpi-icon-box" style="background:#f0fdf4;">
                    <i class="bi bi-shop-window" style="font-size:1.35rem; color:#1a8a4a;"></i>
                </div>
                <div>
                    <div class="text-muted" style="font-size:.8rem;">Active Stalls</div>
                    <div class="fw-bold" style="font-size:1.6rem; line-height:1.1;">${totalStalls}</div>
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card-ce p-3 d-flex align-items-center gap-3">
                <div class="kpi-icon-box" style="background:#fffbeb;">
                    <i class="bi bi-cash-coin" style="font-size:1.35rem; color:#d97706;"></i>
                </div>
                <div>
                    <div class="text-muted" style="font-size:.8rem;">Today's Revenue</div>
                    <div class="price" style="font-size:1.4rem; line-height:1.1;">
                        &#xa5;<fmt:formatNumber value="${todayRevenue}" pattern="#,##0.00"/>
                    </div>
                    <div class="text-muted" style="font-size:.78rem;">${todayOrders} orders</div>
                </div>
            </div>
        </div>
    </div>

    <div class="row g-4">

        <!-- Stall Management -->
        <div class="col-lg-6">
            <div class="card-ce">
                <div class="px-4 py-3 border-bottom fw-semibold d-flex justify-content-between align-items-center"
                     style="border-radius:.875rem .875rem 0 0; font-size:.9rem;">
                    <span><i class="bi bi-shop-window me-2 text-success"></i>Stall Management</span>
                    <button class="btn btn-ce btn-sm" data-bs-toggle="modal" data-bs-target="#createStallModal">
                        <i class="bi bi-plus-lg me-1"></i>New Stall
                    </button>
                </div>
                <div class="table-responsive">
                    <table class="table table-hover mb-0">
                        <thead class="table-light">
                            <tr><th class="ps-3">Stall</th><th>Operator</th><th>Status</th><th></th></tr>
                        </thead>
                        <tbody>
                            <c:forEach var="s" items="${allStalls}">
                                <tr>
                                    <td class="fw-semibold ps-3" style="font-size:.875rem;">${s.name}</td>
                                    <td class="text-muted" style="font-size:.825rem;">${s.operatorName}</td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${s.active}">
                                                <span class="badge bg-success" style="font-size:.72rem;">Active</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-secondary" style="font-size:.72rem;">Inactive</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <div class="d-flex gap-1 flex-wrap">
                                            <button class="btn btn-sm btn-outline-primary"
                                                    onclick="openEditStall(${s.stallId},'${s.name}','${s.description}',${s.operatorId})">
                                                <i class="bi bi-pencil"></i>
                                            </button>
                                            <form method="post" action="${pageContext.request.contextPath}/admin/stall">
                                                <input type="hidden" name="action"  value="toggle">
                                                <input type="hidden" name="stallId" value="${s.stallId}">
                                                <input type="hidden" name="active"  value="${!s.active}">
                                                <button type="submit"
                                                        class="btn btn-sm ${s.active ? 'btn-outline-warning' : 'btn-outline-success'}">
                                                    ${s.active ? 'Deactivate' : 'Activate'}
                                                </button>
                                            </form>
                                            <form method="post" action="${pageContext.request.contextPath}/admin/stall"
                                                  onsubmit="return confirm('Delete stall ${s.name}? This cannot be undone.')">
                                                <input type="hidden" name="action"  value="delete">
                                                <input type="hidden" name="stallId" value="${s.stallId}">
                                                <button type="submit" class="btn btn-sm btn-outline-danger">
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
        </div>

        <!-- User Management -->
        <div class="col-lg-6">
            <div class="card-ce">
                <div class="px-4 py-3 border-bottom fw-semibold d-flex justify-content-between align-items-center"
                     style="border-radius:.875rem .875rem 0 0; font-size:.9rem;">
                    <span><i class="bi bi-people-fill me-2 text-primary"></i>User Management</span>
                    <button class="btn btn-ce btn-sm" data-bs-toggle="modal" data-bs-target="#createUserModal">
                        <i class="bi bi-plus-lg me-1"></i>New Account
                    </button>
                </div>
                <div class="table-responsive" style="max-height:420px; overflow-y:auto;">
                    <table class="table table-hover mb-0">
                        <thead class="table-light">
                            <tr><th class="ps-3">Name</th><th>Role</th><th>Status</th><th></th></tr>
                        </thead>
                        <tbody>
                            <c:forEach var="u" items="${allUsers}">
                                <c:if test="${u.role != 'ADMIN'}">
                                <tr>
                                    <td class="ps-3">
                                        <div class="fw-semibold" style="font-size:.875rem;">${u.fullName}</div>
                                        <div class="text-muted" style="font-size:.78rem;">${u.email}</div>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${u.role == 'OPERATOR'}">
                                                <span class="badge bg-info text-dark" style="font-size:.72rem;">Operator</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-light text-dark border" style="font-size:.72rem;">Student</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${u.active}">
                                                <span class="badge bg-success" style="font-size:.72rem;">Active</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-danger" style="font-size:.72rem;">Suspended</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <div class="d-flex gap-1 flex-wrap">
                                            <button class="btn btn-sm btn-outline-primary"
                                                    onclick="openEditUser(${u.userId},'${u.fullName}','${u.email}','${u.role}')">
                                                <i class="bi bi-pencil"></i>
                                            </button>
                                            <form method="post" action="${pageContext.request.contextPath}/admin/user">
                                                <input type="hidden" name="action" value="toggle">
                                                <input type="hidden" name="userId" value="${u.userId}">
                                                <input type="hidden" name="active" value="${!u.active}">
                                                <button type="submit"
                                                        class="btn btn-sm ${u.active ? 'btn-outline-warning' : 'btn-outline-success'}">
                                                    ${u.active ? 'Suspend' : 'Restore'}
                                                </button>
                                            </form>
                                            <form method="post" action="${pageContext.request.contextPath}/admin/user"
                                                  onsubmit="return confirm('Delete user ${u.fullName}?')">
                                                <input type="hidden" name="action" value="delete">
                                                <input type="hidden" name="userId" value="${u.userId}">
                                                <button type="submit" class="btn btn-sm btn-outline-danger">
                                                    <i class="bi bi-trash3"></i>
                                                </button>
                                            </form>
                                        </div>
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
        <div class="modal-content" style="border-radius:.875rem; border:none;">
            <form method="post" action="${pageContext.request.contextPath}/admin/stall">
                <input type="hidden" name="action" value="create">
                <div class="modal-header border-0 pb-0">
                    <h5 class="modal-title fw-bold">Create New Stall</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label fw-semibold" style="font-size:.875rem;">Stall Name <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" name="name" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold" style="font-size:.875rem;">Description</label>
                        <textarea class="form-control" name="description" rows="2"></textarea>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold" style="font-size:.875rem;">Assign Operator <span class="text-danger">*</span></label>
                        <select class="form-select" name="operatorId" required>
                            <option value="">— Select operator —</option>
                            <c:forEach var="op" items="${operators}">
                                <option value="${op.userId}">${op.fullName} (${op.email})</option>
                            </c:forEach>
                        </select>
                    </div>
                </div>
                <div class="modal-footer border-0 pt-0">
                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-ce">Create Stall</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Create User Modal -->
<div class="modal fade" id="createUserModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content" style="border-radius:.875rem; border:none;">
            <form method="post" action="${pageContext.request.contextPath}/admin/user">
                <input type="hidden" name="action" value="create">
                <div class="modal-header border-0 pb-0">
                    <h5 class="modal-title fw-bold">Create New Account</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label fw-semibold" style="font-size:.875rem;">Full Name <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" name="fullName" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold" style="font-size:.875rem;">Email <span class="text-danger">*</span></label>
                        <input type="email" class="form-control" name="email" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold" style="font-size:.875rem;">Password <span class="text-danger">*</span></label>
                        <input type="password" class="form-control" name="password" required minlength="6">
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold" style="font-size:.875rem;">Role</label>
                        <select class="form-select" name="role">
                            <option value="OPERATOR">Stall Operator</option>
                            <option value="ADMIN">Administrator</option>
                        </select>
                    </div>
                </div>
                <div class="modal-footer border-0 pt-0">
                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-ce">Create Account</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Edit Stall Modal -->
<div class="modal fade" id="editStallModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content" style="border-radius:.875rem; border:none;">
            <form method="post" action="${pageContext.request.contextPath}/admin/stall">
                <input type="hidden" name="action"  value="update">
                <input type="hidden" name="stallId" id="editStallId">
                <div class="modal-header border-0 pb-0">
                    <h5 class="modal-title fw-bold">Edit Stall</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label fw-semibold" style="font-size:.875rem;">Stall Name <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" name="name" id="editStallName" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold" style="font-size:.875rem;">Description</label>
                        <textarea class="form-control" name="description" id="editStallDesc" rows="2"></textarea>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold" style="font-size:.875rem;">Assign Operator <span class="text-danger">*</span></label>
                        <select class="form-select" name="operatorId" id="editStallOp" required>
                            <c:forEach var="op" items="${operators}">
                                <option value="${op.userId}">${op.fullName} (${op.email})</option>
                            </c:forEach>
                        </select>
                    </div>
                </div>
                <div class="modal-footer border-0 pt-0">
                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-ce">Save Changes</button>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Edit User Modal -->
<div class="modal fade" id="editUserModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content" style="border-radius:.875rem; border:none;">
            <form method="post" action="${pageContext.request.contextPath}/admin/user">
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="userId" id="editUserId">
                <div class="modal-header border-0 pb-0">
                    <h5 class="modal-title fw-bold">Edit User</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label fw-semibold" style="font-size:.875rem;">Full Name <span class="text-danger">*</span></label>
                        <input type="text" class="form-control" name="fullName" id="editUserName" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold" style="font-size:.875rem;">Email <span class="text-danger">*</span></label>
                        <input type="email" class="form-control" name="email" id="editUserEmail" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold" style="font-size:.875rem;">Role</label>
                        <select class="form-select" name="role" id="editUserRole">
                            <option value="STUDENT">Student</option>
                            <option value="OPERATOR">Stall Operator</option>
                            <option value="ADMIN">Administrator</option>
                        </select>
                    </div>
                </div>
                <div class="modal-footer border-0 pt-0">
                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-ce">Save Changes</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
function openEditStall(id, name, desc, opId) {
    document.getElementById('editStallId').value   = id;
    document.getElementById('editStallName').value = name;
    document.getElementById('editStallDesc').value = desc;
    document.getElementById('editStallOp').value   = opId;
    new bootstrap.Modal(document.getElementById('editStallModal')).show();
}
function openEditUser(id, name, email, role) {
    document.getElementById('editUserId').value    = id;
    document.getElementById('editUserName').value  = name;
    document.getElementById('editUserEmail').value = email;
    document.getElementById('editUserRole').value  = role;
    new bootstrap.Modal(document.getElementById('editUserModal')).show();
}
</script>
</body>
</html>
