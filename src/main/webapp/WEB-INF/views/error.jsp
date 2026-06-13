<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Error - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', system-ui, sans-serif; background: #f8fafc; color: #1e293b; }
        .navbar-ce { background: #1a8a4a; box-shadow: 0 1px 3px rgba(0,0,0,.15); padding: .5rem 1.25rem; }
        .nav-link-ce { color: rgba(255,255,255,.85); text-decoration: none; font-size: .825rem; font-weight: 500; padding: .3rem .6rem; border-radius: .375rem; transition: background .15s; }
        .nav-link-ce:hover { color: white; background: rgba(255,255,255,.15); }
        .error-icon { font-size: 4rem; color: #ef4444; }
        .card-ce { border: none; border-radius: .875rem; background: white; box-shadow: 0 1px 3px rgba(0,0,0,.07); }
        .btn-ce { background: #1a8a4a; color: white; border: none; font-weight: 500; border-radius: .5rem; }
        .btn-ce:hover { background: #156b3a; color: white; }
    </style>
</head>
<body>

<nav class="navbar navbar-ce navbar-dark">
    <a class="navbar-brand fw-bold d-flex align-items-center gap-2"
       href="${pageContext.request.contextPath}/">
        <i class="bi bi-bag-heart-fill"></i> CampusEats
    </a>
</nav>

<div class="container py-5" style="max-width:520px;">
    <div class="card-ce p-5 text-center">
        <div class="error-icon mb-3">
            <i class="bi bi-exclamation-triangle-fill"></i>
        </div>
        <h4 class="fw-bold mb-2">Something went wrong</h4>
        <p class="text-muted mb-4" style="font-size:.9rem;">
            A database error occurred. Please try again in a moment.
            If the problem persists, contact the system administrator.
        </p>
        <c:if test="${not empty errorMsg}">
            <div class="alert alert-danger text-start" style="font-size:.85rem;">
                <i class="bi bi-info-circle me-1"></i>${errorMsg}
            </div>
        </c:if>
        <div class="d-flex gap-2 justify-content-center">
            <a href="javascript:history.back()" class="btn btn-outline-secondary">
                <i class="bi bi-arrow-left me-1"></i>Go Back
            </a>
            <a href="${pageContext.request.contextPath}/" class="btn btn-ce">
                <i class="bi bi-house me-1"></i>Home
            </a>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
