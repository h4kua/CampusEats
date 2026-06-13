package com.campuseats.servlet.auth;

import com.campuseats.model.User;
import com.campuseats.service.AuthService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("userId") != null) {
            redirectByRole((String) session.getAttribute("userRole"), req, resp);
            return;
        }
        req.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String email = req.getParameter("email");
        String password = req.getParameter("password");

        if (email == null || email.isBlank() || password == null || password.isBlank()) {
            req.setAttribute("error", "Email and password are required.");
            req.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(req, resp);
            return;
        }

        try {
            User user = authService.login(email.trim(), password);
            if (user == null) {
                req.setAttribute("error", "Incorrect email or password.");
                req.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(req, resp);
                return;
            }
            HttpSession session = req.getSession(true);
            session.setAttribute("userId",   user.getUserId());
            session.setAttribute("userRole", user.getRole());
            session.setAttribute("userName", user.getFullName());

            // Remember Me — 7-day persistent cookie
            if ("on".equals(req.getParameter("remember"))) {
                Cookie cookie = new Cookie("rememberMeId", String.valueOf(user.getUserId()));
                cookie.setMaxAge(7 * 24 * 60 * 60);
                cookie.setPath(req.getContextPath().isEmpty() ? "/" : req.getContextPath());
                resp.addCookie(cookie);
            }
            redirectByRole(user.getRole(), req, resp);
        } catch (SQLException e) {
            req.setAttribute("error", "A system error occurred. Please try again.");
            req.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(req, resp);
        }
    }

    private void redirectByRole(String role, HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        String target = switch (role) {
            case "ADMIN" -> "/admin/dashboard";
            case "OPERATOR" -> "/operator/dashboard";
            default -> "/student/menu";
        };
        resp.sendRedirect(req.getContextPath() + target);
    }
}
