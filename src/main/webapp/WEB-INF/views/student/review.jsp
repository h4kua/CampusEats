<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Ulasan: ${item.name} - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background: #f4f6f9; }
        .navbar-ce { background: #1a8a4a; }
        .btn-ce       { background: #1a8a4a; color:#fff; border:none; }
        .btn-ce:hover { background: #156b3a; color:#fff; }
        .card-main { border:none; border-radius:.75rem; }
        .star-filled { color:#ffc107; }
        .star-empty  { color:#dee2e6; }

        /* Clickable star-rating input — rendered right-to-left so CSS sibling trick works */
        .star-rating { display:flex; flex-direction:row-reverse; gap:.3rem; width:fit-content; }
        .star-rating input  { display:none; }
        .star-rating label  { font-size:2rem; cursor:pointer; color:#dee2e6; transition:color .1s; }
        .star-rating input:checked ~ label,
        .star-rating label:hover,
        .star-rating label:hover ~ label { color:#ffc107; }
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

<div class="container py-4" style="max-width:680px;">

    <nav aria-label="breadcrumb" class="mb-3">
        <ol class="breadcrumb">
            <li class="breadcrumb-item">
                <a href="${pageContext.request.contextPath}/student/menu"
                   style="color:#1a8a4a;" class="text-decoration-none">Menu</a>
            </li>
            <li class="breadcrumb-item active">Ulasan: ${item.name}</li>
        </ol>
    </nav>

    <!-- Item summary card -->
    <div class="card card-main shadow-sm mb-4">
        <div class="card-body">
            <div class="d-flex justify-content-between align-items-start">
                <div>
                    <h5 class="fw-bold mb-1">${item.name}</h5>
                    <div class="text-muted small">${item.stallName}</div>
                </div>
                <div class="text-end">
                    <div class="fw-bold" style="color:#1a8a4a;">&#xa5;${item.price}</div>
                    <div class="small text-muted">
                        <c:choose>
                            <c:when test="${item.avgRating > 0}">
                                <span class="star-filled">&#9733;</span>
                                ${item.avgRating} (${reviews.size()} ulasan)
                            </c:when>
                            <c:otherwise>Belum ada ulasan</c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Alerts -->
    <c:if test="${not empty success}">
        <div class="alert alert-success alert-dismissible">
            &#x2705; ${success}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="alert alert-danger alert-dismissible">
            ${error}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <!-- Review form card -->
    <div class="card card-main shadow-sm mb-4">
        <div class="card-header bg-white fw-semibold" style="border-radius:.75rem .75rem 0 0;">
            Berikan Ulasan Anda
        </div>
        <div class="card-body">
            <c:choose>
                <c:when test="${hasReviewed}">
                    <p class="text-muted mb-0">&#x2714; Anda sudah memberikan ulasan untuk menu ini.</p>
                </c:when>
                <c:when test="${canReview}">
                    <form method="post" action="${pageContext.request.contextPath}/student/review">
                        <input type="hidden" name="itemId" value="${item.itemId}">

                        <div class="mb-3">
                            <label class="form-label fw-semibold">
                                Rating <span class="text-danger">*</span>
                            </label>
                            <%-- Stars rendered right-to-left; CSS :checked ~ label fills left side --%>
                            <div class="star-rating">
                                <input type="radio" name="rating" id="s5" value="5"><label for="s5" title="5 bintang">&#9733;</label>
                                <input type="radio" name="rating" id="s4" value="4"><label for="s4" title="4 bintang">&#9733;</label>
                                <input type="radio" name="rating" id="s3" value="3" checked><label for="s3" title="3 bintang">&#9733;</label>
                                <input type="radio" name="rating" id="s2" value="2"><label for="s2" title="2 bintang">&#9733;</label>
                                <input type="radio" name="rating" id="s1" value="1"><label for="s1" title="1 bintang">&#9733;</label>
                            </div>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold">
                                Komentar <span class="text-muted fw-normal">(opsional)</span>
                            </label>
                            <textarea class="form-control" name="comment" rows="3"
                                      placeholder="Bagikan pengalaman Anda..."></textarea>
                        </div>

                        <button type="submit" class="btn btn-ce">Kirim Ulasan</button>
                    </form>
                </c:when>
                <c:otherwise>
                    <p class="text-muted mb-0">
                        &#x26A0;&#xFE0F; Ulasan hanya bisa diberikan setelah pesanan berstatus
                        <strong>COLLECTED</strong>.
                        <a href="${pageContext.request.contextPath}/student/orders"
                           style="color:#1a8a4a;">Lihat pesanan saya</a>
                    </p>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <!-- Existing reviews list -->
    <h6 class="fw-bold mb-3">${reviews.size()} Ulasan</h6>

    <c:choose>
        <c:when test="${empty reviews}">
            <div class="text-center py-4 text-muted">
                Belum ada ulasan untuk menu ini. Jadilah yang pertama!
            </div>
        </c:when>
        <c:otherwise>
            <div class="d-flex flex-column gap-3">
                <c:forEach var="rev" items="${reviews}">
                    <div class="card card-main shadow-sm">
                        <div class="card-body">
                            <div class="d-flex justify-content-between align-items-start mb-1">
                                <span class="fw-semibold">${rev.userName}</span>
                                <span class="text-muted small">${rev.createdAt}</span>
                            </div>
                            <div class="mb-2">
                                <c:forEach begin="1" end="5" var="i">
                                    <c:choose>
                                        <c:when test="${i <= rev.rating}">
                                            <span class="star-filled">&#9733;</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="star-empty">&#9733;</span>
                                        </c:otherwise>
                                    </c:choose>
                                </c:forEach>
                            </div>
                            <c:if test="${not empty rev.comment}">
                                <p class="mb-0 text-muted">${rev.comment}</p>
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
