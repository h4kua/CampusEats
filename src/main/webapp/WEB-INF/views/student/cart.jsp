<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Keranjang - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background: #f4f6f9; }
        .navbar-ce { background: #1a8a4a; }
        .btn-ce       { background: #1a8a4a; color: #fff; border: none; }
        .btn-ce:hover { background: #156b3a; color: #fff; }
        .price-tag { color: #1a8a4a; font-weight: 700; }
        .card-main { border: none; border-radius: .75rem; }
        .qty-btn { width: 32px; height: 32px; padding: 0; line-height: 1; }
    </style>
</head>
<body>

<nav class="navbar navbar-ce navbar-dark px-3">
    <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/student/menu">CampusEats</a>
    <div class="d-flex align-items-center gap-3">
        <a href="${pageContext.request.contextPath}/student/orders"
           class="text-white text-decoration-none small">Pesanan Saya</a>
        <span class="text-white small">Halo, <strong>${sessionScope.userName}</strong></span>
        <a href="${pageContext.request.contextPath}/student/notifications"
           class="position-relative text-white text-decoration-none" title="Notifikasi">
            &#x1F514;<c:if test="${notifCount > 0}"><sup class="badge bg-danger rounded-pill" style="font-size:.6rem;">${notifCount}</sup></c:if>
        </a>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm">Keluar</a>
    </div>
</nav>

<div class="container py-4" style="max-width:760px;">
    <h4 class="fw-bold mb-4">Keranjang Belanja</h4>

    <c:if test="${not empty success}">
        <div class="alert alert-success alert-dismissible">
            ${success}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="alert alert-danger alert-dismissible">
            ${error}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <c:choose>
        <c:when test="${empty cartItems}">
            <div class="text-center py-5">
                <p class="text-muted fs-5">Keranjang Anda kosong.</p>
                <a href="${pageContext.request.contextPath}/student/menu"
                   class="btn btn-ce mt-2">Mulai Pesan</a>
            </div>
        </c:when>
        <c:otherwise>

            <!-- Stall label -->
            <div class="card card-main shadow-sm mb-3">
                <div class="card-body py-2">
                    <small class="text-muted">Stall:</small>
                    <strong class="ms-1">${cartItems[0].stallName}</strong>
                </div>
            </div>

            <!-- Cart rows -->
            <div class="card card-main shadow-sm mb-3">
                <div class="card-body p-0">
                    <c:forEach var="ci" items="${cartItems}" varStatus="st">
                        <div class="d-flex align-items-center px-3 py-2
                                    ${!st.last ? 'border-bottom' : ''}">
                            <div class="flex-grow-1">
                                <div class="fw-semibold">${ci.itemName}</div>
                                <div class="text-muted small">
                                    &#xa5;${ci.itemPrice} &times; ${ci.quantity}
                                    = <span class="price-tag">&#xa5;${ci.subtotal}</span>
                                </div>
                            </div>
                            <!-- Decrease -->
                            <div class="d-flex align-items-center gap-1 me-3">
                                <form method="post"
                                      action="${pageContext.request.contextPath}/student/cart/update">
                                    <input type="hidden" name="cartItemId" value="${ci.cartItemId}">
                                    <input type="hidden" name="quantity"   value="${ci.quantity - 1}">
                                    <button type="submit" class="btn btn-outline-secondary qty-btn">&#8722;</button>
                                </form>
                                <span class="px-2 fw-semibold">${ci.quantity}</span>
                                <!-- Increase -->
                                <form method="post"
                                      action="${pageContext.request.contextPath}/student/cart/update">
                                    <input type="hidden" name="cartItemId" value="${ci.cartItemId}">
                                    <input type="hidden" name="quantity"   value="${ci.quantity + 1}">
                                    <button type="submit" class="btn btn-outline-secondary qty-btn">+</button>
                                </form>
                            </div>
                            <!-- Remove -->
                            <form method="post"
                                  action="${pageContext.request.contextPath}/student/cart/remove">
                                <input type="hidden" name="cartItemId" value="${ci.cartItemId}">
                                <button type="submit" class="btn btn-outline-danger btn-sm"
                                        title="Hapus">&#x2715;</button>
                            </form>
                        </div>
                    </c:forEach>
                </div>
            </div>

            <!-- Checkout -->
            <div class="card card-main shadow-sm">
                <div class="card-body">
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <span class="fs-5 fw-bold">Total</span>
                        <span class="fs-5 price-tag">&#xa5;${cartTotal}</span>
                    </div>
                    <form method="post"
                          action="${pageContext.request.contextPath}/student/order/place">
                        <div class="mb-3">
                            <label class="form-label fw-semibold">
                                Waktu Pengambilan
                                <span class="text-muted small fw-normal">(opsional)</span>
                            </label>
                            <input type="datetime-local" class="form-control" name="pickupTime">
                        </div>
                        <div class="d-grid">
                            <button type="submit" class="btn btn-ce btn-lg">Pesan Sekarang</button>
                        </div>
                    </form>
                </div>
            </div>

        </c:otherwise>
    </c:choose>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
