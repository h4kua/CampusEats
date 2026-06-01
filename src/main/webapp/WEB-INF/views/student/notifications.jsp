<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Notifikasi - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background: #f4f6f9; }
        .navbar-ce { background: #1a8a4a; }
        .card-main  { border: none; border-radius: .75rem; }
        .notif-unread { border-left: 4px solid #1a8a4a; }
        .notif-read   { border-left: 4px solid #dee2e6; opacity: .8; }
    </style>
</head>
<body>

<nav class="navbar navbar-ce navbar-dark px-3">
    <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/student/menu">CampusEats</a>
    <div class="d-flex align-items-center gap-3">
        <a href="${pageContext.request.contextPath}/student/orders"
           class="text-white text-decoration-none small">Pesanan Saya</a>
        <a href="${pageContext.request.contextPath}/student/notifications"
           class="position-relative text-white text-decoration-none" title="Notifikasi">
            &#x1F514;
        </a>
        <span class="text-white small">Halo, <strong>${sessionScope.userName}</strong></span>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm">Keluar</a>
    </div>
</nav>

<div class="container py-4" style="max-width:660px;">

    <h5 class="fw-bold mb-4">&#x1F514; Notifikasi</h5>

    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

    <c:choose>
        <c:when test="${empty notifications}">
            <div class="card card-main shadow-sm">
                <div class="card-body text-center py-5 text-muted">
                    Belum ada notifikasi.
                </div>
            </div>
        </c:when>
        <c:otherwise>
            <div class="d-flex flex-column gap-2">
                <c:forEach var="n" items="${notifications}">
                    <div class="card card-main shadow-sm ${n.read ? 'notif-read' : 'notif-unread'}">
                        <div class="card-body py-2 px-3">
                            <div class="d-flex justify-content-between align-items-start gap-2">
                                <span class="${n.read ? 'text-muted' : 'fw-semibold'}">${n.message}</span>
                                <span class="text-muted small text-nowrap">${n.createdAt}</span>
                            </div>
                            <c:if test="${n.orderId > 0}">
                                <a href="${pageContext.request.contextPath}/student/orders/detail?orderId=${n.orderId}"
                                   class="small" style="color:#1a8a4a;">Lihat pesanan</a>
                            </c:if>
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
