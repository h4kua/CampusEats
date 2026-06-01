<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sales Report - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background: #f4f6f9; }
        .navbar-ce { background: #1a8a4a; }
        .btn-ce       { background: #1a8a4a; color:#fff; border:none; }
        .btn-ce:hover { background: #156b3a; color:#fff; }
        .card-main { border:none; border-radius:.75rem; }
        .kpi-card  { border:none; border-radius:.75rem; }
        .kpi-icon  { font-size:2rem; }
        .period-btn.active { background:#1a8a4a !important; color:#fff !important; border-color:#1a8a4a !important; }
    </style>
</head>
<body>

<nav class="navbar navbar-ce navbar-dark px-3">
    <a class="navbar-brand fw-bold"
       href="${pageContext.request.contextPath}/operator/dashboard">CampusEats — Operator</a>
    <div class="d-flex align-items-center gap-3">
        <a href="${pageContext.request.contextPath}/operator/dashboard"
           class="text-white text-decoration-none small">Dashboard</a>
        <a href="${pageContext.request.contextPath}/operator/menu"
           class="text-white text-decoration-none small">Manage Menu</a>
        <span class="text-white small fw-semibold">Report</span>
        <span class="text-white small">Hello, <strong>${sessionScope.userName}</strong></span>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm">Logout</a>
    </div>
</nav>

<div class="container py-4">

    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h4 class="fw-bold mb-0">&#x1F4CA; Sales Report</h4>
            <div class="text-muted small">${stall.name}</div>
        </div>

        <!-- Period filter -->
        <div class="btn-group" role="group">
            <a href="${pageContext.request.contextPath}/operator/report?period=today"
               class="btn btn-outline-secondary btn-sm period-btn ${period == 'today' ? 'active' : ''}">Today</a>
            <a href="${pageContext.request.contextPath}/operator/report?period=week"
               class="btn btn-outline-secondary btn-sm period-btn ${period == 'week' ? 'active' : ''}">7 Days</a>
            <a href="${pageContext.request.contextPath}/operator/report?period=month"
               class="btn btn-outline-secondary btn-sm period-btn ${period == 'month' ? 'active' : ''}">30 Days</a>
            <a href="${pageContext.request.contextPath}/operator/report?period=all"
               class="btn btn-outline-secondary btn-sm period-btn ${period == 'all' ? 'active' : ''}">All</a>
        </div>
    </div>

    <!-- KPI Cards -->
    <div class="row g-3 mb-4">
        <div class="col-md-4">
            <div class="card kpi-card shadow-sm h-100">
                <div class="card-body d-flex align-items-center gap-3">
                    <span class="kpi-icon">&#x1F6D2;</span>
                    <div>
                        <div class="text-muted small">Total Orders</div>
                        <div class="fs-4 fw-bold">${totalOrders}</div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-md-4">
            <div class="card kpi-card shadow-sm h-100">
                <div class="card-body d-flex align-items-center gap-3">
                    <span class="kpi-icon">&#x1F4B0;</span>
                    <div>
                        <div class="text-muted small">Total Revenue</div>
                        <div class="fs-4 fw-bold" style="color:#1a8a4a;">
                            &#xa5;<fmt:formatNumber value="${totalRev}" pattern="#,##0.00"/>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-md-4">
            <div class="card kpi-card shadow-sm h-100">
                <div class="card-body d-flex align-items-center gap-3">
                    <span class="kpi-icon">&#x1F4C8;</span>
                    <div>
                        <div class="text-muted small">Avg. Order Value</div>
                        <div class="fs-4 fw-bold">
                            &#xa5;<fmt:formatNumber value="${avgOrder}" pattern="#,##0.00"/>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="row g-4">

        <!-- Top Items -->
        <div class="col-lg-6">
            <div class="card card-main shadow-sm h-100">
                <div class="card-header bg-white fw-semibold"
                     style="border-radius:.75rem .75rem 0 0;">
                    &#x1F3C6; Top 5 Best-Selling Items
                </div>
                <div class="card-body p-0">
                    <c:choose>
                        <c:when test="${empty topItems}">
                            <div class="text-center py-4 text-muted">No data available.</div>
                        </c:when>
                        <c:otherwise>
                            <table class="table table-hover mb-0">
                                <thead class="table-light">
                                    <tr>
                                        <th>#</th>
                                        <th>Item</th>
                                        <th class="text-center">Qty Sold</th>
                                        <th class="text-end">Revenue</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="item" items="${topItems}" varStatus="st">
                                        <tr>
                                            <td class="text-muted">${st.index + 1}</td>
                                            <td class="fw-semibold">${item.itemName}</td>
                                            <td class="text-center">${item.totalQty}</td>
                                            <td class="text-end" style="color:#1a8a4a;">
                                                &#xa5;<fmt:formatNumber value="${item.totalRevenue}" pattern="#,##0.00"/>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>

        <!-- Daily Revenue -->
        <div class="col-lg-6">
            <div class="card card-main shadow-sm h-100">
                <div class="card-header bg-white fw-semibold"
                     style="border-radius:.75rem .75rem 0 0;">
                    &#x1F4C5; Revenue &ndash; Last 7 Days
                </div>
                <div class="card-body p-0">
                    <c:choose>
                        <c:when test="${empty dailyRev}">
                            <div class="text-center py-4 text-muted">No data available.</div>
                        </c:when>
                        <c:otherwise>
                            <table class="table table-hover mb-0">
                                <thead class="table-light">
                                    <tr>
                                        <th>Date</th>
                                        <th class="text-center">Orders</th>
                                        <th class="text-end">Revenue</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="d" items="${dailyRev}">
                                        <tr>
                                            <td>${d.saleDate}</td>
                                            <td class="text-center">${d.orderCount}</td>
                                            <td class="text-end" style="color:#1a8a4a;">
                                                &#xa5;<fmt:formatNumber value="${d.revenue}" pattern="#,##0.00"/>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>

    </div><!-- /row -->

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
