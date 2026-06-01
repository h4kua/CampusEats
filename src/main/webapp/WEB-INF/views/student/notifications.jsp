<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Notifications - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background:#f4f6f9; }
        .navbar-ce { background:#1a8a4a; }
        .card-main  { border:none; border-radius:.75rem; }
        .notif-unread { border-left:4px solid #1a8a4a; }
        .notif-read   { border-left:4px solid #dee2e6; opacity:.8; }
    </style>
</head>
<body>
<nav class="navbar navbar-ce navbar-dark px-3">
    <a class="navbar-brand fw-bold" href="${pageContext.request.contextPath}/student/menu">CampusEats</a>
    <div class="d-flex align-items-center gap-3">
        <a href="${pageContext.request.contextPath}/student/menu"
           class="text-white text-decoration-none small">Home</a>
        <a href="${pageContext.request.contextPath}/student/orders"
           class="text-white text-decoration-none small">My Orders</a>
        <a href="${pageContext.request.contextPath}/student/cart"
           class="text-white text-decoration-none small">Cart</a>
        <span class="text-white small">Hello, <strong>${sessionScope.userName}</strong></span>
        <span class="text-white text-decoration-none fw-semibold" title="Notifications">&#x1F514;</span>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm">Logout</a>
    </div>
</nav>

<div class="container py-4" style="max-width:660px;">

    <div class="d-flex justify-content-between align-items-center mb-4">
        <h5 class="fw-bold mb-0">&#x1F514; Notifications</h5>
        <c:if test="${not empty notifications}">
            <div class="d-flex gap-2">
                <form method="post" action="${pageContext.request.contextPath}/student/notifications">
                    <input type="hidden" name="action" value="readAll">
                    <button type="submit" class="btn btn-outline-secondary btn-sm">Mark all as read</button>
                </form>
                <form method="post" action="${pageContext.request.contextPath}/student/notifications"
                      onsubmit="return confirm('Delete all notifications?')">
                    <input type="hidden" name="action" value="deleteAll">
                    <button type="submit" class="btn btn-outline-danger btn-sm">&#x1F5D1; Delete all</button>
                </form>
            </div>
        </c:if>
    </div>

    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

    <c:choose>
        <c:when test="${empty notifications}">
            <div class="card card-main shadow-sm">
                <div class="card-body text-center py-5 text-muted">No notifications yet.</div>
            </div>
        </c:when>
        <c:otherwise>
            <div class="d-flex flex-column gap-2">
                <c:forEach var="n" items="${notifications}">
                    <div class="card card-main shadow-sm ${n.read ? 'notif-read' : 'notif-unread'}">
                        <div class="card-body py-2 px-3">
                            <div class="d-flex justify-content-between align-items-start gap-2">
                                <div>
                                    <span class="${n.read ? 'text-muted' : 'fw-semibold'}">${n.message}</span>
                                    <c:if test="${n.orderId > 0}">
                                        <br>
                                        <a href="${pageContext.request.contextPath}/student/orders?orderId=${n.orderId}"
                                           class="small" style="color:#1a8a4a;">View order</a>
                                    </c:if>
                                </div>
                                <div class="d-flex align-items-center gap-2 text-nowrap">
                                    <span class="text-muted small">${n.createdAt}</span>
                                    <c:if test="${!n.read}">
                                        <form method="post"
                                              action="${pageContext.request.contextPath}/student/notifications">
                                            <input type="hidden" name="action"  value="read">
                                            <input type="hidden" name="notifId" value="${n.notifId}">
                                            <button type="submit" class="btn btn-sm btn-outline-secondary"
                                                    title="Mark as read">&#x2714;</button>
                                        </form>
                                    </c:if>
                                    <form method="post"
                                          action="${pageContext.request.contextPath}/student/notifications">
                                        <input type="hidden" name="action"  value="delete">
                                        <input type="hidden" name="notifId" value="${n.notifId}">
                                        <button type="submit" class="btn btn-sm btn-outline-danger"
                                                title="Delete">&#x1F5D1;</button>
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
