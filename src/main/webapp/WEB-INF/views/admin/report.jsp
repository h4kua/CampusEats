<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sales Report - Admin - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', system-ui, sans-serif; background: #f8fafc; color: #1e293b; }

        .navbar-ce { background: #1a8a4a; box-shadow: 0 1px 3px rgba(0,0,0,.15); padding: .5rem 1.25rem; }
        .nav-link-ce { color: rgba(255,255,255,.85); text-decoration: none; font-size: .825rem; font-weight: 500; padding: .3rem .6rem; border-radius: .375rem; transition: background .15s; }
        .nav-link-ce:hover { color: white; background: rgba(255,255,255,.15); }
        .nav-link-ce.current { color: white; font-weight: 600; background: rgba(255,255,255,.12); }

        .card-ce { border: none; border-radius: .875rem; background: white; box-shadow: 0 1px 3px rgba(0,0,0,.07); }
        .price { color: #1a8a4a; font-weight: 700; }
        .kpi-icon-box {
            width: 52px; height: 52px; border-radius: .75rem;
            display: flex; align-items: center; justify-content: center; flex-shrink: 0;
        }
        .period-btn.active {
            background: #1a8a4a !important; color: white !important; border-color: #1a8a4a !important;
        }
        .table th { font-size: .78rem; text-transform: uppercase; letter-spacing: .04em; color: #6b7280; }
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
        <a href="${pageContext.request.contextPath}/admin/dashboard" class="nav-link-ce">Dashboard</a>
        <span class="nav-link-ce current"><i class="bi bi-bar-chart-line me-1"></i>Sales Report</span>
        <span class="text-white-50 mx-1 small">|</span>
        <span class="text-white small" style="font-size:.825rem;">Hello, <strong>${sessionScope.userName}</strong></span>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm ms-1">
            <i class="bi bi-box-arrow-right me-1"></i>Logout
        </a>
    </div>
</nav>

<div class="container py-4">

    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

    <div class="d-flex justify-content-between align-items-center mb-4">
        <div>
            <h4 class="fw-bold mb-0">Sales Report</h4>
            <div class="text-muted small"><i class="bi bi-buildings me-1"></i>All Stalls Combined</div>
        </div>
        <div class="btn-group" role="group">
            <a href="${pageContext.request.contextPath}/admin/report?period=today"
               class="btn btn-outline-secondary btn-sm period-btn ${period == 'today' ? 'active' : ''}">Today</a>
            <a href="${pageContext.request.contextPath}/admin/report?period=week"
               class="btn btn-outline-secondary btn-sm period-btn ${period == 'week' ? 'active' : ''}">7 Days</a>
            <a href="${pageContext.request.contextPath}/admin/report?period=month"
               class="btn btn-outline-secondary btn-sm period-btn ${period == 'month' ? 'active' : ''}">30 Days</a>
            <a href="${pageContext.request.contextPath}/admin/report?period=all"
               class="btn btn-outline-secondary btn-sm period-btn ${period == 'all' ? 'active' : ''}">All</a>
        </div>
    </div>

    <!-- KPI Cards -->
    <div class="row g-3 mb-4">
        <div class="col-md-4">
            <div class="card-ce p-3 d-flex align-items-center gap-3">
                <div class="kpi-icon-box" style="background:#f0fdf4;">
                    <i class="bi bi-bag-check-fill text-success" style="font-size:1.4rem;"></i>
                </div>
                <div>
                    <div class="text-muted" style="font-size:.8rem;">Total Orders</div>
                    <div class="fw-bold" style="font-size:1.7rem; line-height:1.1;">${totalOrders}</div>
                </div>
            </div>
        </div>
        <div class="col-md-4">
            <div class="card-ce p-3 d-flex align-items-center gap-3">
                <div class="kpi-icon-box" style="background:#ecfdf5;">
                    <i class="bi bi-cash-coin" style="font-size:1.4rem; color:#1a8a4a;"></i>
                </div>
                <div>
                    <div class="text-muted" style="font-size:.8rem;">Total Revenue</div>
                    <div class="price" style="font-size:1.7rem; line-height:1.1;">
                        &#xa5;<fmt:formatNumber value="${totalRev}" pattern="#,##0.00"/>
                    </div>
                </div>
            </div>
        </div>
        <div class="col-md-4">
            <div class="card-ce p-3 d-flex align-items-center gap-3">
                <div class="kpi-icon-box" style="background:#f0f9ff;">
                    <i class="bi bi-graph-up-arrow" style="font-size:1.4rem; color:#0284c7;"></i>
                </div>
                <div>
                    <div class="text-muted" style="font-size:.8rem;">Avg. Order Value</div>
                    <div class="fw-bold" style="font-size:1.7rem; line-height:1.1; color:#0284c7;">
                        &#xa5;<fmt:formatNumber value="${avgOrder}" pattern="#,##0.00"/>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Top Items + Daily Revenue -->
    <div class="row g-4 mb-4">

        <div class="col-lg-6">
            <div class="card-ce h-100">
                <div class="px-4 py-2 border-bottom fw-semibold d-flex align-items-center gap-2"
                     style="font-size:.875rem; border-radius:.875rem .875rem 0 0;">
                    <i class="bi bi-trophy-fill text-warning"></i> Top 5 Best-Selling Items
                </div>
                <c:choose>
                    <c:when test="${empty topItems}">
                        <div class="text-center py-4 text-muted" style="font-size:.875rem;">No data available.</div>
                    </c:when>
                    <c:otherwise>
                        <div class="table-responsive">
                            <table class="table table-hover mb-0">
                                <thead class="table-light">
                                    <tr>
                                        <th class="ps-3">#</th>
                                        <th>Item</th>
                                        <th class="text-center">Qty</th>
                                        <th class="text-end pe-3">Revenue</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="item" items="${topItems}" varStatus="st">
                                        <tr>
                                            <td class="text-muted ps-3">${st.index + 1}</td>
                                            <td class="fw-semibold" style="font-size:.875rem;">${item.itemName}</td>
                                            <td class="text-center">${item.totalQty}</td>
                                            <td class="text-end price pe-3">
                                                &#xa5;<fmt:formatNumber value="${item.totalRevenue}" pattern="#,##0.00"/>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <div class="col-lg-6">
            <div class="card-ce h-100">
                <div class="px-4 py-2 border-bottom fw-semibold d-flex align-items-center gap-2"
                     style="font-size:.875rem; border-radius:.875rem .875rem 0 0;">
                    <i class="bi bi-calendar-week text-primary"></i> Revenue &ndash; Last 7 Days
                </div>
                <c:choose>
                    <c:when test="${empty dailyRev}">
                        <div class="text-center py-4 text-muted" style="font-size:.875rem;">No data available.</div>
                    </c:when>
                    <c:otherwise>
                        <div class="table-responsive">
                            <table class="table table-hover mb-0">
                                <thead class="table-light">
                                    <tr>
                                        <th class="ps-3">Date</th>
                                        <th class="text-center">Orders</th>
                                        <th class="text-end pe-3">Revenue</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="d" items="${dailyRev}">
                                        <tr>
                                            <td class="ps-3" style="font-size:.875rem;">${d.saleDate}</td>
                                            <td class="text-center">${d.orderCount}</td>
                                            <td class="text-end price pe-3">
                                                &#xa5;<fmt:formatNumber value="${d.revenue}" pattern="#,##0.00"/>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

    </div>

    <!-- Per-Stall Breakdown -->
    <div class="card-ce">
        <div class="px-4 py-2 border-bottom fw-semibold d-flex align-items-center gap-2"
             style="font-size:.875rem; border-radius:.875rem .875rem 0 0;">
            <i class="bi bi-buildings text-success"></i> Revenue by Stall
        </div>
        <c:choose>
            <c:when test="${empty stallReports}">
                <div class="text-center py-4 text-muted" style="font-size:.875rem;">No data available.</div>
            </c:when>
            <c:otherwise>
                <div class="table-responsive">
                    <table class="table table-hover mb-0 align-middle">
                        <thead class="table-light">
                            <tr>
                                <th class="ps-3">#</th>
                                <th>Stall</th>
                                <th class="text-center">Orders</th>
                                <th class="text-end pe-3">Revenue</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:set var="grandOrders"  value="0"/>
                            <c:set var="grandRevenue" value="0"/>
                            <c:forEach var="r" items="${stallReports}" varStatus="st">
                                <tr>
                                    <td class="text-muted ps-3">${st.index + 1}</td>
                                    <td class="fw-semibold" style="font-size:.875rem;">${r.stallName}</td>
                                    <td class="text-center">${r.orderCount}</td>
                                    <td class="text-end price pe-3">
                                        &#xa5;<fmt:formatNumber value="${r.revenue}" pattern="#,##0.00"/>
                                    </td>
                                </tr>
                                <c:set var="grandOrders"  value="${grandOrders  + r.orderCount}"/>
                                <c:set var="grandRevenue" value="${grandRevenue + r.revenue}"/>
                            </c:forEach>
                        </tbody>
                        <tfoot class="table-light fw-bold">
                            <tr>
                                <td colspan="2" class="text-end ps-3">Total</td>
                                <td class="text-center">${grandOrders}</td>
                                <td class="text-end price pe-3">
                                    &#xa5;<fmt:formatNumber value="${grandRevenue}" pattern="#,##0.00"/>
                                </td>
                            </tr>
                        </tfoot>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </div>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
