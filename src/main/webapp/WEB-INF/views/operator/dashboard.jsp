<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard Operator - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
<nav class="navbar navbar-dark px-3" style="background:#1a8a4a;">
    <span class="navbar-brand fw-bold">CampusEats — Operator</span>
    <div class="d-flex align-items-center gap-3">
        <span class="text-white small">Halo, <strong>${sessionScope.userName}</strong></span>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm">Keluar</a>
    </div>
</nav>
<div class="container mt-5 text-center">
    <div class="p-5 bg-light rounded-3">
        <h3 class="text-success">Module 4: Operator Dashboard</h3>
        <p class="text-muted">Halaman ini akan menampilkan manajemen pesanan dan menu stall Anda.<br>
            Akan diimplementasikan di sesi berikutnya.</p>
    </div>
</div>
</body>
</html>
