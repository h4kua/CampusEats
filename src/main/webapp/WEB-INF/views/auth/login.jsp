<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - CampusEats</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', system-ui, sans-serif; margin: 0; min-height: 100vh; }

        .auth-layout { display: flex; min-height: 100vh; }

        .auth-left {
            flex: 0 0 42%;
            background: linear-gradient(155deg, #1a8a4a 0%, #0d5c2e 100%);
            display: flex; flex-direction: column;
            align-items: center; justify-content: center;
            padding: 3rem 2.5rem; color: white; text-align: center;
        }
        .auth-left .brand-mark {
            width: 80px; height: 80px;
            background: rgba(255,255,255,.18);
            border-radius: 22px;
            display: flex; align-items: center; justify-content: center;
            font-size: 2.2rem; margin-bottom: 1.75rem;
        }
        .auth-left h1 { font-size: 2rem; font-weight: 700; margin-bottom: .5rem; }
        .auth-left p  { opacity: .75; max-width: 260px; line-height: 1.65; font-size: .92rem; }

        .auth-right {
            flex: 1; background: #f8fafc;
            display: flex; align-items: center; justify-content: center;
            padding: 2.5rem 2rem;
        }
        .auth-form { width: 100%; max-width: 400px; }

        .form-control {
            border-color: #e2e8f0; padding: .65rem 1rem; border-radius: .5rem;
            font-size: .92rem;
        }
        .form-control:focus {
            border-color: #1a8a4a;
            box-shadow: 0 0 0 3px rgba(26,138,74,.12);
        }
        .btn-signin {
            background: #1a8a4a; color: white; border: none;
            font-weight: 600; padding: .72rem 1.5rem; border-radius: .5rem;
            font-size: .95rem; transition: background .15s;
        }
        .btn-signin:hover { background: #156b3a; color: white; }
        a.link-brand { color: #1a8a4a; font-weight: 600; text-decoration: none; }
        a.link-brand:hover { color: #156b3a; text-decoration: underline; }

        @media (max-width: 768px) {
            .auth-layout { flex-direction: column; }
            .auth-left { flex: none; padding: 2.5rem 1.5rem; min-height: 220px; }
        }
    </style>
</head>
<body>
<div class="auth-layout">

    <div class="auth-left">
        <div class="brand-mark">
            <i class="bi bi-bag-heart-fill text-white"></i>
        </div>
        <h1>CampusEats</h1>
        <p>Order from your campus canteen — quick, easy, and cashless.</p>
    </div>

    <div class="auth-right">
        <div class="auth-form">
            <h2 class="fw-bold mb-1" style="font-size:1.65rem; color:#0f172a;">Welcome back</h2>
            <p class="text-muted mb-4" style="font-size:.9rem;">Sign in to your account to continue.</p>

            <% if ("true".equals(request.getParameter("registered"))) { %>
            <div class="alert alert-success py-2 d-flex align-items-center gap-2 mb-3">
                <i class="bi bi-check-circle-fill"></i>
                Registration successful! Please log in.
            </div>
            <% } %>
            <% if (request.getAttribute("error") != null) { %>
            <div class="alert alert-danger py-2 d-flex align-items-center gap-2 mb-3">
                <i class="bi bi-exclamation-circle-fill"></i>
                <%= request.getAttribute("error") %>
            </div>
            <% } %>

            <form method="post" action="${pageContext.request.contextPath}/login">
                <div class="mb-3">
                    <label for="email" class="form-label fw-semibold" style="font-size:.875rem;">Email address</label>
                    <input type="email" class="form-control" id="email" name="email"
                           placeholder="you@example.com" required autofocus>
                </div>
                <div class="mb-3">
                    <label for="password" class="form-label fw-semibold" style="font-size:.875rem;">Password</label>
                    <input type="password" class="form-control" id="password" name="password"
                           placeholder="••••••••" required>
                </div>
                <div class="form-check mb-4">
                    <input class="form-check-input" type="checkbox" name="remember" id="remember">
                    <label class="form-check-label text-muted" style="font-size:.85rem;" for="remember">
                        Remember me for 7 days
                    </label>
                </div>
                <div class="d-grid">
                    <button type="submit" class="btn btn-signin btn-lg">Sign In</button>
                </div>
            </form>

            <p class="text-center text-muted mt-4 mb-0" style="font-size:.875rem;">
                Don't have an account?
                <a href="${pageContext.request.contextPath}/register" class="link-brand ms-1">Register here</a>
            </p>
        </div>
    </div>

</div>
</body>
</html>
