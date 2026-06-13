<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Notifications - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', system-ui, sans-serif; background: #f8fafc; color: #1e293b; }

        .navbar-ce { background: #1a8a4a; box-shadow: 0 1px 3px rgba(0,0,0,.15); padding: .5rem 1.25rem; }
        .nav-link-ce { color: rgba(255,255,255,.85); text-decoration: none; font-size: .825rem; font-weight: 500; padding: .3rem .6rem; border-radius: .375rem; transition: background .15s; }
        .nav-link-ce:hover { color: white; background: rgba(255,255,255,.15); }

        .notif-card {
            border: none; border-radius: .75rem; background: white;
            box-shadow: 0 1px 3px rgba(0,0,0,.06);
            transition: box-shadow .15s;
        }
        .notif-card:hover { box-shadow: 0 3px 10px rgba(0,0,0,.09); }
        .notif-unread { border-left: 3px solid #1a8a4a; }
        .notif-read   { border-left: 3px solid #e2e8f0; opacity: .85; }

        a.link-brand { color: #1a8a4a; font-size: .8rem; text-decoration: none; font-weight: 500; }
        a.link-brand:hover { text-decoration: underline; }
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
        <a href="${pageContext.request.contextPath}/student/cart" class="nav-link-ce">Cart</a>
        <span class="text-white-50 mx-1 small">|</span>
        <span class="text-white small" style="font-size:.825rem;">Hello, <strong>${sessionScope.userName}</strong></span>
        <span class="nav-link-ce ms-1" style="color:white; font-weight:600;">
            <i class="bi bi-bell-fill"></i>
        </span>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm ms-1">
            <i class="bi bi-box-arrow-right me-1"></i>Logout
        </a>
    </div>
</nav>

<div class="container py-4" style="max-width:640px;">

    <div class="d-flex justify-content-between align-items-center mb-4">
        <h4 class="fw-bold mb-0 d-flex align-items-center gap-2">
            <i class="bi bi-bell-fill text-success"></i> Notifications
        </h4>
        <c:if test="${not empty notifications}">
            <div class="d-flex gap-2">
                <form method="post" action="${pageContext.request.contextPath}/student/notifications">
                    <input type="hidden" name="action" value="readAll">
                    <button type="submit" class="btn btn-outline-secondary btn-sm">
                        <i class="bi bi-check2-all me-1"></i>Mark all read
                    </button>
                </form>
                <form method="post" action="${pageContext.request.contextPath}/student/notifications"
                      onsubmit="return confirm('Delete all notifications?')">
                    <input type="hidden" name="action" value="deleteAll">
                    <button type="submit" class="btn btn-outline-danger btn-sm">
                        <i class="bi bi-trash3 me-1"></i>Delete all
                    </button>
                </form>
            </div>
        </c:if>
    </div>

    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

    <c:choose>
        <c:when test="${empty notifications}">
            <div class="text-center py-5">
                <i class="bi bi-bell-slash text-muted" style="font-size:3rem;"></i>
                <p class="text-muted mt-3">No notifications yet.</p>
            </div>
        </c:when>
        <c:otherwise>
            <div class="d-flex flex-column gap-2">
                <c:forEach var="n" items="${notifications}">
                    <div class="notif-card ${n.read ? 'notif-read' : 'notif-unread'}">
                        <div class="px-3 py-3">
                            <div class="d-flex justify-content-between align-items-start gap-2">
                                <div class="flex-grow-1">
                                    <span class="${n.read ? 'text-muted' : 'fw-semibold'}"
                                          style="font-size:.875rem;">${n.message}</span>
                                    <c:if test="${n.orderId > 0}">
                                        <br>
                                        <a href="${pageContext.request.contextPath}/student/orders?orderId=${n.orderId}"
                                           class="link-brand mt-1">
                                            <i class="bi bi-receipt me-1"></i>View order
                                        </a>
                                    </c:if>
                                </div>
                                <div class="d-flex align-items-center gap-1 text-nowrap">
                                    <span class="text-muted" style="font-size:.78rem;"><fmt:formatDate value="${n.createdAt}" pattern="dd MMM, HH:mm"/></span>
                                    <c:if test="${!n.read}">
                                        <form method="post"
                                              action="${pageContext.request.contextPath}/student/notifications">
                                            <input type="hidden" name="action"  value="read">
                                            <input type="hidden" name="notifId" value="${n.notifId}">
                                            <button type="submit" class="btn btn-sm btn-outline-secondary"
                                                    title="Mark as read" style="padding:.25rem .45rem;">
                                                <i class="bi bi-check2"></i>
                                            </button>
                                        </form>
                                    </c:if>
                                    <form method="post"
                                          action="${pageContext.request.contextPath}/student/notifications">
                                        <input type="hidden" name="action"  value="delete">
                                        <input type="hidden" name="notifId" value="${n.notifId}">
                                        <button type="submit" class="btn btn-sm btn-outline-danger"
                                                title="Delete" style="padding:.25rem .45rem;">
                                            <i class="bi bi-trash3"></i>
                                        </button>
                                    </form>
                                </div>
                            </div>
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
