<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${not empty editItem ? 'Edit' : 'Tambah'} Menu - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background: #f4f6f9; }
        .navbar-ce { background: #1a8a4a; }
        .btn-ce       { background: #1a8a4a; color:#fff; border:none; }
        .btn-ce:hover { background: #156b3a; color:#fff; }
        .card-main { border:none; border-radius:.75rem; }
    </style>
</head>
<body>

<nav class="navbar navbar-ce navbar-dark px-3">
    <a class="navbar-brand fw-bold"
       href="${pageContext.request.contextPath}/operator/menu">CampusEats — Operator</a>
    <div class="d-flex align-items-center gap-3">
        <a href="${pageContext.request.contextPath}/operator/report"
           class="text-white text-decoration-none small">Laporan</a>
        <span class="text-white small">Halo, <strong>${sessionScope.userName}</strong></span>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-light btn-sm">Keluar</a>
    </div>
</nav>

<div class="container py-4" style="max-width:600px;">

    <nav aria-label="breadcrumb" class="mb-3">
        <ol class="breadcrumb">
            <li class="breadcrumb-item">
                <a href="${pageContext.request.contextPath}/operator/menu"
                   class="text-decoration-none" style="color:#1a8a4a;">Kelola Menu</a>
            </li>
            <li class="breadcrumb-item active">
                ${not empty editItem ? 'Edit Item' : 'Tambah Item Baru'}
            </li>
        </ol>
    </nav>

    <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
    </c:if>

    <div class="card card-main shadow-sm">
        <div class="card-header bg-white fw-semibold"
             style="border-radius:.75rem .75rem 0 0;">
            ${not empty editItem ? 'Edit Menu Item' : 'Tambah Menu Item Baru'}
        </div>
        <div class="card-body">
            <form method="post" action="${pageContext.request.contextPath}/operator/menu/item">
                <c:if test="${not empty editItem}">
                    <input type="hidden" name="itemId" value="${editItem.itemId}">
                </c:if>

                <div class="mb-3">
                    <label class="form-label fw-semibold">
                        Nama Menu <span class="text-danger">*</span>
                    </label>
                    <input type="text" class="form-control" name="name" required
                           value="${not empty editItem ? editItem.name : ''}">
                </div>

                <div class="mb-3">
                    <label class="form-label fw-semibold">Deskripsi</label>
                    <textarea class="form-control" name="description"
                              rows="2">${not empty editItem ? editItem.description : ''}</textarea>
                </div>

                <div class="row g-3 mb-3">
                    <div class="col-6">
                        <label class="form-label fw-semibold">
                            Harga (¥) <span class="text-danger">*</span>
                        </label>
                        <input type="number" class="form-control" name="price"
                               step="0.01" min="0" required
                               value="${not empty editItem ? editItem.price : ''}">
                    </div>
                    <div class="col-6">
                        <label class="form-label fw-semibold">Kategori</label>
                        <input type="text" class="form-control" name="category"
                               placeholder="mis. Makanan, Minuman"
                               value="${not empty editItem ? editItem.category : ''}">
                    </div>
                </div>

                <div class="mb-3">
                    <label class="form-label fw-semibold">Label Dietary</label>
                    <div class="d-flex gap-4 flex-wrap">
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox"
                                   name="vegetarian" id="veg"
                                   ${(not empty editItem && editItem.vegetarian) ? 'checked' : ''}>
                            <label class="form-check-label" for="veg">Vegetarian</label>
                        </div>
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox"
                                   name="halal" id="halal"
                                   ${(not empty editItem && editItem.halal) ? 'checked' : ''}>
                            <label class="form-check-label" for="halal">Halal</label>
                        </div>
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox"
                                   name="spicy" id="spicy"
                                   ${(not empty editItem && editItem.spicy) ? 'checked' : ''}>
                            <label class="form-check-label" for="spicy">Pedas</label>
                        </div>
                    </div>
                </div>

                <c:if test="${not empty editItem}">
                    <div class="mb-3">
                        <div class="form-check">
                            <input class="form-check-input" type="checkbox"
                                   name="available" id="avail"
                                   ${editItem.available ? 'checked' : ''}>
                            <label class="form-check-label" for="avail">
                                Tersedia (tampil di menu mahasiswa)
                            </label>
                        </div>
                    </div>
                </c:if>

                <div class="d-flex gap-2 mt-4">
                    <button type="submit" class="btn btn-ce">
                        ${not empty editItem ? 'Simpan Perubahan' : 'Tambah Menu'}
                    </button>
                    <a href="${pageContext.request.contextPath}/operator/menu"
                       class="btn btn-outline-secondary">Batal</a>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
