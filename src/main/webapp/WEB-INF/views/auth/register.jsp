<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Registrasi - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background: #f0f9f4; min-height: 100vh; display: flex; align-items: center; }
        .register-card { max-width: 480px; width: 100%; margin: 0 auto; }
        .brand-header { background: #1a8a4a; color: white; border-radius: 0.375rem 0.375rem 0 0; }
        .btn-brand { background: #1a8a4a; border-color: #1a8a4a; color: white; }
        .btn-brand:hover { background: #156b3a; border-color: #156b3a; color: white; }
        a.text-brand { color: #1a8a4a; font-weight: 600; text-decoration: none; }
        a.text-brand:hover { color: #156b3a; }
    </style>
</head>
<body>
<div class="container py-4">
    <div class="register-card card shadow-sm">
        <div class="brand-header card-header text-center py-4">
            <h2 class="mb-1 fw-bold">CampusEats</h2>
            <p class="mb-0 opacity-75 small">Buat Akun Baru</p>
        </div>
        <div class="card-body p-4">
            <% if (request.getAttribute("error") != null) { %>
            <div class="alert alert-danger py-2"><%= request.getAttribute("error") %></div>
            <% } %>

            <form method="post" action="${pageContext.request.contextPath}/register">
                <div class="mb-3">
                    <label for="fullName" class="form-label fw-semibold">Nama Lengkap</label>
                    <input type="text" class="form-control" id="fullName" name="fullName"
                           placeholder="Masukkan nama lengkap Anda" required>
                </div>
                <div class="mb-3">
                    <label for="email" class="form-label fw-semibold">Email</label>
                    <input type="email" class="form-control" id="email" name="email"
                           placeholder="Masukkan email Anda" required>
                </div>
                <div class="mb-3">
                    <label for="password" class="form-label fw-semibold">Password</label>
                    <input type="password" class="form-control" id="password" name="password"
                           placeholder="Minimal 6 karakter" required minlength="6">
                </div>
                <div class="mb-3">
                    <label for="confirmPassword" class="form-label fw-semibold">Konfirmasi Password</label>
                    <input type="password" class="form-control" id="confirmPassword" name="confirmPassword"
                           placeholder="Ulangi password Anda" required>
                </div>
                <div class="alert alert-info py-2 small mb-3">
                    Akun yang dibuat di sini memiliki peran <strong>Mahasiswa (Student)</strong>.
                    Akun Operator dibuat oleh Admin.
                </div>
                <div class="d-grid">
                    <button type="submit" class="btn btn-brand btn-lg">Daftar Sekarang</button>
                </div>
            </form>
        </div>
        <div class="card-footer text-center py-3 bg-white">
            <span class="text-muted">Sudah punya akun? </span>
            <a href="${pageContext.request.contextPath}/login" class="text-brand">Login di sini</a>
        </div>
    </div>
</div>
</body>
</html>
