<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c"   uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reviews: ${item.name} - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', system-ui, sans-serif; background: #f8fafc; color: #1e293b; }

        .navbar-ce { background: #1a8a4a; box-shadow: 0 1px 3px rgba(0,0,0,.15); padding: .5rem 1.25rem; }
        .nav-link-ce { color: rgba(255,255,255,.85); text-decoration: none; font-size: .825rem; font-weight: 500; padding: .3rem .6rem; border-radius: .375rem; transition: background .15s; }
        .nav-link-ce:hover { color: white; background: rgba(255,255,255,.15); }
        .nav-notif-btn { color: rgba(255,255,255,.85); font-size: 1rem; padding: .35rem .45rem; border-radius: .375rem; text-decoration: none; transition: background .15s; position: relative; }
        .nav-notif-btn:hover { color: white; background: rgba(255,255,255,.15); }
        .notif-badge { position: absolute; top: 0; right: 0; transform: translate(35%,-30%); background: #ef4444; color: white; font-size: .6rem; font-weight: 700; min-width: 16px; height: 16px; border-radius: 8px; display: flex; align-items: center; justify-content: center; padding: 0 3px; }

        .card-ce { border: none; border-radius: .875rem; background: white; box-shadow: 0 1px 3px rgba(0,0,0,.07); }
        .price { color: #1a8a4a; font-weight: 700; }
        .star-filled { color: #f59e0b; }
        .star-empty  { color: #d1d5db; }

        /* Star rating input — right-to-left so CSS sibling trick works */
        .star-rating { display: flex; flex-direction: row-reverse; gap: .25rem; width: fit-content; }
        .star-rating input { display: none; }
        .star-rating label { font-size: 2rem; cursor: pointer; color: #d1d5db; transition: color .1s; line-height: 1; }
        .star-rating input:checked ~ label,
        .star-rating label:hover,
        .star-rating label:hover ~ label { color: #f59e0b; }

        .btn-ce { background: #1a8a4a; color: white; border: none; font-weight: 500; border-radius: .5rem; }
        .btn-ce:hover { background: #156b3a; color: white; }
        .form-control:focus { border-color: #1a8a4a; box-shadow: 0 0 0 3px rgba(26,138,74,.1); }
        .review-card { border: none; border-radius: .75rem; background: white; box-shadow: 0 1px 3px rgba(0,0,0,.06); }
    </style>
</head>
<body>

<nav class="navbar navbar-ce navbar-dark">
    <a class="navbar-brand fw-bold d-flex align-items-center gap-2"
       href="${pageContext.request.contextPath}/student/menu">
        <i class="bi bi-bag-heart-fill"></i> CampusEats
    </a>
    <div class="d-flex align-items-center gap-1">
        <a href="${pageContext.request.contextPath}/student/orders" class="nav-link-ce">My Orders</a>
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

<div class="container py-4" style="max-width:660px;">

    <nav aria-label="breadcrumb" class="mb-3">
        <ol class="breadcrumb" style="font-size:.875rem;">
            <li class="breadcrumb-item">
                <a href="${pageContext.request.contextPath}/student/menu"
                   style="color:#1a8a4a;" class="text-decoration-none">Menu</a>
            </li>
            <li class="breadcrumb-item active">Reviews: ${item.name}</li>
        </ol>
    </nav>

    <!-- Item summary -->
    <div class="card-ce p-3 mb-4 d-flex justify-content-between align-items-start">
        <div>
            <h5 class="fw-bold mb-1">${item.name}</h5>
            <div class="text-muted" style="font-size:.85rem;">
                <i class="bi bi-shop-window me-1"></i>${item.stallName}
            </div>
        </div>
        <div class="text-end">
            <div class="price">&#xa5;${item.price}</div>
            <div class="small text-muted">
                <c:choose>
                    <c:when test="${item.avgRating > 0}">
                        <span class="star-filled"><i class="bi bi-star-fill"></i></span>
                        ${item.avgRating} (${reviews.size()} reviews)
                    </c:when>
                    <c:otherwise>No reviews yet</c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>

    <!-- Alerts -->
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

    <!-- Review form -->
    <div class="card-ce mb-4">
        <div class="px-4 py-2 border-bottom fw-semibold" style="font-size:.875rem; color:#475569;">Leave a Review</div>
        <div class="p-4">
            <c:choose>
                <c:when test="${hasReviewed}">
                    <p class="text-muted mb-0 d-flex align-items-center gap-2">
                        <i class="bi bi-check-circle-fill text-success"></i>
                        You have already reviewed this item.
                    </p>
                </c:when>
                <c:when test="${canReview}">
                    <form method="post" action="${pageContext.request.contextPath}/student/review">
                        <input type="hidden" name="itemId" value="${item.itemId}">
                        <div class="mb-3">
                            <label class="form-label fw-semibold" style="font-size:.875rem;">
                                Rating <span class="text-danger">*</span>
                            </label>
                            <%-- Stars rendered right-to-left; CSS :checked ~ label fills left side --%>
                            <div class="star-rating">
                                <input type="radio" name="rating" id="s5" value="5"><label for="s5" title="5 stars"><i class="bi bi-star-fill"></i></label>
                                <input type="radio" name="rating" id="s4" value="4"><label for="s4" title="4 stars"><i class="bi bi-star-fill"></i></label>
                                <input type="radio" name="rating" id="s3" value="3" checked><label for="s3" title="3 stars"><i class="bi bi-star-fill"></i></label>
                                <input type="radio" name="rating" id="s2" value="2"><label for="s2" title="2 stars"><i class="bi bi-star-fill"></i></label>
                                <input type="radio" name="rating" id="s1" value="1"><label for="s1" title="1 star"><i class="bi bi-star-fill"></i></label>
                            </div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-semibold" style="font-size:.875rem;">
                                Comment <span class="text-muted fw-normal">(optional)</span>
                            </label>
                            <textarea class="form-control" name="comment" rows="3"
                                      placeholder="Share your experience..."></textarea>
                        </div>
                        <button type="submit" class="btn btn-ce">Submit Review</button>
                    </form>
                </c:when>
                <c:otherwise>
                    <div class="d-flex align-items-start gap-2 text-muted" style="font-size:.875rem;">
                        <i class="bi bi-exclamation-triangle-fill text-warning mt-1"></i>
                        <span>Reviews can only be submitted after your order status is
                        <strong>COLLECTED</strong>.
                        <a href="${pageContext.request.contextPath}/student/orders"
                           style="color:#1a8a4a; text-decoration:none;">View my orders</a>
                        </span>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <!-- Existing reviews -->
    <h6 class="fw-bold mb-3">${reviews.size()} Reviews</h6>

    <c:choose>
        <c:when test="${empty reviews}">
            <div class="text-center py-4 text-muted" style="font-size:.9rem;">
                No reviews yet. Be the first!
            </div>
        </c:when>
        <c:otherwise>
            <div class="d-flex flex-column gap-3">
                <c:forEach var="rev" items="${reviews}">
                    <div class="review-card p-3">
                        <div class="d-flex justify-content-between align-items-start mb-2">
                            <span class="fw-semibold" style="font-size:.9rem;">${rev.userName}</span>
                            <span class="text-muted" style="font-size:.78rem;"><fmt:formatDate value="${rev.createdAt}" pattern="dd MMM yyyy"/></span>
                        </div>
                        <div class="mb-2">
                            <c:forEach begin="1" end="5" var="i">
                                <c:choose>
                                    <c:when test="${i <= rev.rating}">
                                        <i class="bi bi-star-fill star-filled" style="font-size:.9rem;"></i>
                                    </c:when>
                                    <c:otherwise>
                                        <i class="bi bi-star star-empty" style="font-size:.9rem;"></i>
                                    </c:otherwise>
                                </c:choose>
                            </c:forEach>
                        </div>
                        <c:if test="${not empty rev.comment}">
                            <p class="mb-0 text-muted" style="font-size:.875rem;">${rev.comment}</p>
                        </c:if>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
