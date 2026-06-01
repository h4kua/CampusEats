<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Riwayat Pesanan - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background: #f4f6f9; }
        .navbar-ce { background: #1a8a4a; }
        .btn-ce       { background: #1a8a4a; color: #fff; border: none; }
        .btn-ce:hover { background: #156b3a; color: #fff; }
        .card-main { border: none; border-radius: .75rem; }
        .price-tag { color: #1a8a4a; font-weight: 700; }
    </style>
</head>
<body>

<nav class="navbar navbar-ce navbar-dark px-3">
    <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/student/menu">CampusEats</a>
    <div class="d-flex align-items-center gap-3">
        <a href="${pageContext.request.contextPath}/student/cart"
           class="text-white text-decoration-none small">Keranjang</a>
        <span class="text-white small">Halo, <strong>${sessionScope.userName}</strong></span>
        <a href="${pageContext.request.contextPath}/student/notifications"
           class="position-relative text-white text-decoration-none" title="Notifikasi">
            &#x1F514;<c:if test="${notifCount > 0}"><sup class="badge bg-danger rounded-pill" style="font-size:.6rem;">${notifCount}</sup></c:if>
        </a>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm">Keluar</a>
    </div>
</nav>

<div class="container py-4" style="max-width:760px;">
    <h4 class="fw-bold mb-4">Riwayat Pesanan</h4>

    <c:if test="${not empty successOrderId}">
        <div class="alert alert-success alert-dismissible">
            &#x2705; Pesanan <strong>#${successOrderId}</strong> berhasil dibuat!
            Operator akan segera mengkonfirmasi pesanan Anda.
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

    <c:choose>
        <c:when test="${empty orders}">
            <div class="text-center py-5">
                <p class="text-muted fs-5">Belum ada pesanan.</p>
                <a href="${pageContext.request.contextPath}/student/menu"
                   class="btn btn-ce mt-2">Mulai Pesan</a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="d-flex flex-column gap-3">
                <c:forEach var="order" items="${orders}">
                    <div class="card card-main shadow-sm">
                        <div class="card-body">
                            <div class="d-flex justify-content-between align-items-start mb-2">
                                <div>
                                    <div class="fw-bold">Pesanan #${order.orderId}</div>
                                    <div class="text-muted small">${order.stallName}</div>
                                    <div class="text-muted small">${order.createdAt}</div>
                                </div>
                                <div class="text-end">
                                    <c:choose>
                                        <c:when test="${order.status == 'PENDING'}">
                                            <span class="badge bg-warning text-dark">PENDING</span>
                                        </c:when>
                                        <c:when test="${order.status == 'CONFIRMED'}">
                                            <span class="badge bg-primary">CONFIRMED</span>
                                        </c:when>
                                        <c:when test="${order.status == 'PREPARING'}">
                                            <span class="badge bg-info text-dark">PREPARING</span>
                                        </c:when>
                                        <c:when test="${order.status == 'READY'}">
                                            <span class="badge bg-success">READY &#x2714;</span>
                                        </c:when>
                                        <c:when test="${order.status == 'COLLECTED'}">
                                            <span class="badge bg-secondary">COLLECTED</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-danger">${order.status}</span>
                                        </c:otherwise>
                                    </c:choose>
                                    <div class="price-tag mt-1">&#xa5;${order.totalPrice}</div>
                                </div>
                            </div>
                            <a href="${pageContext.request.contextPath}/student/orders?orderId=${order.orderId}"
                               class="btn btn-outline-secondary btn-sm">Lihat Detail</a>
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
