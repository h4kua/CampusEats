<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Payment - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', system-ui, sans-serif; background: #f0f4f8; color: #1e293b; min-height: 100vh; }

        /* ── Navbar ── */
        .navbar-ce { background: #1a8a4a; box-shadow: 0 1px 3px rgba(0,0,0,.15); padding: .5rem 1.25rem; }
        .nav-brand  { color: white; font-weight: 700; text-decoration: none; font-size: 1rem; }

        /* ── Payment Card ── */
        .pay-card {
            background: white;
            border-radius: 1.25rem;
            box-shadow: 0 4px 24px rgba(0,0,0,.08);
            overflow: hidden;
            max-width: 480px;
            margin: 0 auto;
        }
        .pay-header {
            background: linear-gradient(135deg, #1a8a4a 0%, #0e6035 100%);
            padding: 1.5rem 2rem;
            color: white;
        }
        .pay-body { padding: 1.75rem 2rem; }

        /* ── Order Summary ── */
        .summary-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: .45rem 0;
            border-bottom: 1px solid #f1f5f9;
            font-size: .875rem;
        }
        .summary-row:last-child { border-bottom: none; }
        .total-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: .75rem 0 0;
            font-weight: 700;
            font-size: 1.05rem;
            color: #1a8a4a;
            border-top: 2px solid #e2e8f0;
            margin-top: .5rem;
        }

        /* ── Payment Buttons ── */
        .btn-alipay {
            background: #1677FF;
            color: white;
            border: none;
            border-radius: .875rem;
            padding: .9rem 1.5rem;
            font-size: 1rem;
            font-weight: 600;
            width: 100%;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: .6rem;
            transition: background .15s, transform .1s, box-shadow .15s;
            box-shadow: 0 2px 8px rgba(22,119,255,.25);
        }
        .btn-alipay:hover   { background: #0e5fd6; box-shadow: 0 4px 16px rgba(22,119,255,.35); transform: translateY(-1px); }
        .btn-alipay:active  { transform: translateY(0); }

        .btn-wechat {
            background: #07C160;
            color: white;
            border: none;
            border-radius: .875rem;
            padding: .9rem 1.5rem;
            font-size: 1rem;
            font-weight: 600;
            width: 100%;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: .6rem;
            transition: background .15s, transform .1s, box-shadow .15s;
            box-shadow: 0 2px 8px rgba(7,193,96,.25);
        }
        .btn-wechat:hover   { background: #06a050; box-shadow: 0 4px 16px rgba(7,193,96,.35); transform: translateY(-1px); }
        .btn-wechat:active  { transform: translateY(0); }

        /* Alipay logo-style text */
        .alipay-logo  { font-size: 1.1rem; font-weight: 900; letter-spacing: -.5px; }
        .wechat-logo  { font-size: 1.1rem; }

        .divider-or {
            display: flex;
            align-items: center;
            gap: .75rem;
            color: #94a3b8;
            font-size: .8rem;
            margin: .75rem 0;
        }
        .divider-or::before, .divider-or::after {
            content: "";
            flex: 1;
            height: 1px;
            background: #e2e8f0;
        }

        /* Security badge */
        .secure-note {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: .35rem;
            font-size: .78rem;
            color: #94a3b8;
            margin-top: 1.25rem;
        }
        .secure-note i { color: #22c55e; }

        /* Cancel link */
        .cancel-link {
            color: #ef4444;
            font-size: .82rem;
            text-decoration: none;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: .25rem;
            margin-top: .75rem;
        }
        .cancel-link:hover { color: #b91c1c; text-decoration: underline; }

        /* Processing overlay */
        #processingOverlay {
            display: none;
            position: fixed; inset: 0;
            background: rgba(0,0,0,.45);
            z-index: 9999;
            align-items: center;
            justify-content: center;
            flex-direction: column;
            gap: 1rem;
        }
        #processingOverlay.show { display: flex; }
        .spin-ring {
            width: 56px; height: 56px;
            border: 5px solid rgba(255,255,255,.2);
            border-top-color: white;
            border-radius: 50%;
            animation: spin .75s linear infinite;
        }
        @keyframes spin { to { transform: rotate(360deg); } }
    </style>
</head>
<body>

<%-- Processing overlay shown while form submits --%>
<div id="processingOverlay">
    <div class="spin-ring"></div>
    <p class="text-white fw-semibold mb-0" id="processingText">Processing payment…</p>
</div>

<nav class="navbar navbar-ce d-flex justify-content-between">
    <a class="nav-brand d-flex align-items-center gap-2"
       href="${pageContext.request.contextPath}/student/menu">
        <i class="bi bi-bag-heart-fill"></i> CampusEats
    </a>
    <a href="${pageContext.request.contextPath}/student/orders"
       class="text-white-50 text-decoration-none" style="font-size:.85rem;">
        <i class="bi bi-arrow-left me-1"></i>Back to Orders
    </a>
</nav>

<div class="container py-5">

    <c:if test="${not empty error}">
        <div class="alert alert-danger text-center" style="max-width:480px;margin:0 auto 1rem;">
            <i class="bi bi-exclamation-circle me-2"></i>${error}
        </div>
    </c:if>

    <c:choose>
        <c:when test="${not empty order}">
            <div class="pay-card">

                <%-- Header --%>
                <div class="pay-header">
                    <div class="d-flex align-items-center gap-2 mb-1">
                        <i class="bi bi-shield-lock-fill" style="font-size:1.1rem;"></i>
                        <span style="font-size:.8rem;opacity:.85;">Secure Sandbox Payment</span>
                    </div>
                    <div class="fw-bold" style="font-size:1.2rem;">
                        Order #${order.orderId} — ${order.stallName}
                    </div>
                    <div style="font-size:.85rem;opacity:.8;margin-top:.25rem;">
                        <fmt:formatDate value="${order.createdAt}" pattern="dd MMM yyyy, HH:mm"/>
                    </div>
                </div>

                <%-- Order Summary --%>
                <div class="pay-body">
                    <p class="text-muted fw-semibold mb-2" style="font-size:.8rem;letter-spacing:.05em;text-transform:uppercase;">
                        Order Summary
                    </p>

                    <c:forEach var="item" items="${order.items}">
                        <div class="summary-row">
                            <span>${item.itemName} &times; ${item.quantity}</span>
                            <span class="fw-semibold">
                                &#xa5;<fmt:formatNumber value="${item.price * item.quantity}" pattern="#,##0.00"/>
                            </span>
                        </div>
                    </c:forEach>

                    <div class="total-row">
                        <span>Total</span>
                        <span>&#xa5;${order.totalPrice}</span>
                    </div>

                    <%-- Alipay Button --%>
                    <div class="mt-4">
                        <form method="post" action="${pageContext.request.contextPath}/student/payment"
                              onsubmit="showProcessing('Connecting to Alipay…')">
                            <input type="hidden" name="orderId" value="${order.orderId}">
                            <input type="hidden" name="method"  value="ALIPAY">
                            <button type="submit" class="btn-alipay">
                                <span class="alipay-logo">支付宝</span>
                                <span>Pay with Alipay</span>
                            </button>
                        </form>

                        <div class="divider-or">or</div>

                        <%-- WeChat Pay Button --%>
                        <form method="post" action="${pageContext.request.contextPath}/student/payment"
                              onsubmit="showProcessing('Connecting to WeChat Pay…')">
                            <input type="hidden" name="orderId" value="${order.orderId}">
                            <input type="hidden" name="method"  value="WECHAT">
                            <button type="submit" class="btn-wechat">
                                <i class="bi bi-wechat wechat-logo"></i>
                                <span>Pay with WeChat Pay</span>
                            </button>
                        </form>
                    </div>

                    <%-- Security note --%>
                    <div class="secure-note">
                        <i class="bi bi-lock-fill"></i>
                        Sandbox mode — no real transaction is processed
                    </div>

                    <%-- Cancel order --%>
                    <form method="post"
                          action="${pageContext.request.contextPath}/student/order/cancel"
                          onsubmit="return confirm('Cancel Order #${order.orderId}? This cannot be undone.')">
                        <input type="hidden" name="orderId" value="${order.orderId}">
                        <button type="submit" class="cancel-link" style="background:none;border:none;cursor:pointer;width:100%;">
                            <i class="bi bi-x-circle"></i> Cancel this order
                        </button>
                    </form>
                </div><%-- /pay-body --%>
            </div><%-- /pay-card --%>
        </c:when>
        <c:otherwise>
            <div class="text-center py-5">
                <i class="bi bi-exclamation-circle text-muted" style="font-size:3rem;"></i>
                <p class="text-muted mt-3">Order not found or already paid.</p>
                <a href="${pageContext.request.contextPath}/student/orders" class="btn btn-success">
                    View My Orders
                </a>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<script>
    function showProcessing(msg) {
        document.getElementById('processingText').textContent = msg;
        document.getElementById('processingOverlay').classList.add('show');
    }
</script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
