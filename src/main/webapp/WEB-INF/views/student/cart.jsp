<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Shopping Cart - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', system-ui, sans-serif; background: #f8fafc; color: #1e293b; }

        .navbar-ce { background: #1a8a4a; box-shadow: 0 1px 3px rgba(0,0,0,.15); padding: .5rem 1.25rem; }
        .nav-link-ce { color: rgba(255,255,255,.85); text-decoration: none; font-size: .825rem; font-weight: 500; padding: .3rem .6rem; border-radius: .375rem; transition: background .15s; }
        .nav-link-ce:hover { color: white; background: rgba(255,255,255,.15); }
        .nav-link-ce.current { color: white; font-weight: 600; }
        .nav-notif-btn { color: rgba(255,255,255,.85); font-size: 1rem; padding: .35rem .45rem; border-radius: .375rem; text-decoration: none; transition: background .15s; position: relative; }
        .nav-notif-btn:hover { color: white; background: rgba(255,255,255,.15); }
        .notif-badge { position: absolute; top: 0; right: 0; transform: translate(35%,-30%); background: #ef4444; color: white; font-size: .6rem; font-weight: 700; min-width: 16px; height: 16px; border-radius: 8px; display: flex; align-items: center; justify-content: center; padding: 0 3px; }

        .card-ce { border: none; border-radius: .875rem; background: white; box-shadow: 0 1px 3px rgba(0,0,0,.07); }
        .btn-ce { background: #1a8a4a; color: white; border: none; font-weight: 500; border-radius: .5rem; }
        .btn-ce:hover { background: #156b3a; color: white; }
        .price { color: #1a8a4a; font-weight: 700; }

        .qty-btn {
            width: 30px; height: 30px; padding: 0; border-radius: .375rem;
            display: flex; align-items: center; justify-content: center;
        }
        .cart-row { border-bottom: 1px solid #f1f5f9; }
        .cart-row:last-child { border-bottom: none; }

        .form-control:focus { border-color: #1a8a4a; box-shadow: 0 0 0 3px rgba(26,138,74,.1); }
    </style>
</head>
<body>

<nav class="navbar navbar-ce navbar-dark">
    <a class="navbar-brand fw-bold d-flex align-items-center gap-2"
       href="${pageContext.request.contextPath}/student/menu">
        <i class="bi bi-bag-heart-fill"></i> CampusEats
    </a>
    <div class="d-flex align-items-center gap-1">
        <a href="${pageContext.request.contextPath}/student/menu" class="nav-link-ce">Home</a>
        <a href="${pageContext.request.contextPath}/student/orders" class="nav-link-ce">My Orders</a>
        <span class="nav-link-ce current"><i class="bi bi-cart3 me-1"></i>Cart</span>
        <span class="text-white-50 mx-1 small">|</span>
        <span class="text-white small" style="font-size:.825rem;">Hello, <strong>${sessionScope.userName}</strong></span>
        <a href="${pageContext.request.contextPath}/student/notifications"
           class="nav-notif-btn ms-1" title="Notifications">
            <i class="bi bi-bell-fill"></i>
            <c:if test="${notifCount > 0}">
                <span class="notif-badge">${notifCount}</span>
            </c:if>
        </a>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm ms-1">
            <i class="bi bi-box-arrow-right me-1"></i>Logout
        </a>
    </div>
</nav>

<div class="container py-4" style="max-width:740px;">
    <h4 class="fw-bold mb-4 d-flex align-items-center gap-2">
        <i class="bi bi-cart3 text-success"></i> Shopping Cart
    </h4>

    <c:if test="${not empty success}">
        <div class="alert alert-success alert-dismissible d-flex align-items-center gap-2">
            <i class="bi bi-check-circle-fill"></i>${success}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="alert alert-danger alert-dismissible d-flex align-items-center gap-2">
            <i class="bi bi-exclamation-circle-fill"></i>${error}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <c:choose>
        <c:when test="${empty cartItems}">
            <div class="text-center py-5">
                <i class="bi bi-cart-x text-muted" style="font-size:3.5rem;"></i>
                <p class="text-muted fs-5 mt-3">Your cart is empty.</p>
                <a href="${pageContext.request.contextPath}/student/menu"
                   class="btn btn-ce mt-2">Browse Menu</a>
            </div>
        </c:when>
        <c:otherwise>

            <!-- Stall label -->
            <div class="card-ce mb-3 px-3 py-2 d-flex align-items-center gap-2">
                <i class="bi bi-shop-window text-success"></i>
                <small class="text-muted">Ordering from:</small>
                <strong class="ms-1">${cartItems[0].stallName}</strong>
            </div>

            <!-- Cart rows -->
            <div class="card-ce mb-3">
                <c:forEach var="ci" items="${cartItems}">
                    <div class="cart-row px-3 py-3 d-flex align-items-center gap-3">
                        <div class="flex-grow-1">
                            <div class="fw-semibold" style="font-size:.95rem;">${ci.itemName}</div>
                            <div class="text-muted" style="font-size:.82rem;">
                                &#xa5;${ci.itemPrice} &times; ${ci.quantity}
                                = <span class="price">&#xa5;${ci.subtotal}</span>
                            </div>
                        </div>
                        <!-- Qty controls -->
                        <div class="d-flex align-items-center gap-1">
                            <form method="post" action="${pageContext.request.contextPath}/student/cart/update">
                                <input type="hidden" name="cartItemId" value="${ci.cartItemId}">
                                <input type="hidden" name="quantity" value="${ci.quantity - 1}">
                                <button type="submit" class="btn btn-outline-secondary qty-btn">
                                    <i class="bi bi-dash"></i>
                                </button>
                            </form>
                            <span class="px-2 fw-semibold" style="min-width:24px;text-align:center;">${ci.quantity}</span>
                            <form method="post" action="${pageContext.request.contextPath}/student/cart/update">
                                <input type="hidden" name="cartItemId" value="${ci.cartItemId}">
                                <input type="hidden" name="quantity" value="${ci.quantity + 1}">
                                <button type="submit" class="btn btn-outline-secondary qty-btn">
                                    <i class="bi bi-plus"></i>
                                </button>
                            </form>
                        </div>
                        <!-- Remove -->
                        <form method="post" action="${pageContext.request.contextPath}/student/cart/remove">
                            <input type="hidden" name="cartItemId" value="${ci.cartItemId}">
                            <button type="submit" class="btn btn-outline-danger btn-sm qty-btn" title="Remove">
                                <i class="bi bi-trash3"></i>
                            </button>
                        </form>
                    </div>
                </c:forEach>
            </div>

            <!-- Checkout -->
            <div class="card-ce p-4">
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <span class="fw-semibold" style="font-size:1.05rem;">Order Total</span>
                    <span class="price" style="font-size:1.3rem;">&#xa5;${cartTotal}</span>
                </div>
                <form method="post" action="${pageContext.request.contextPath}/student/order/place">
                    <div class="mb-4">
                        <label class="form-label fw-semibold" style="font-size:.875rem;">
                            <i class="bi bi-clock me-1 text-muted"></i>
                            Pickup Time
                            <span class="text-muted fw-normal">(optional — today's date will be used)</span>
                        </label>
                        <input type="time" class="form-control" name="pickupTime" style="max-width:180px;">
                    </div>
                    <div class="d-grid">
                        <button type="submit" class="btn btn-ce btn-lg">
                            <i class="bi bi-bag-check me-2"></i>Place Order
                        </button>
                    </div>
                </form>
            </div>

        </c:otherwise>
    </c:choose>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
