package com.campuseats.servlet.admin;

import com.campuseats.dao.UserDAO;
import com.campuseats.model.User;
import com.campuseats.service.AuthService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/admin/user")
public class AdminUserServlet extends HttpServlet {

    private final UserDAO     userDAO     = new UserDAO();
    private final AuthService authService = new AuthService();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = req.getParameter("action");
        try {
            switch (action == null ? "" : action) {
                case "toggle" -> {
                    int     userId = Integer.parseInt(req.getParameter("userId"));
                    boolean active = "true".equals(req.getParameter("active"));
                    userDAO.setActive(userId, active);
                    req.getSession().setAttribute("flashMsg",
                        "User #" + userId + " is now " + (active ? "active" : "suspended") + ".");
                }
                case "create" -> {
                    String name     = req.getParameter("fullName");
                    String email    = req.getParameter("email");
                    String password = req.getParameter("password");
                    String role     = req.getParameter("role");

                    if (name == null || name.isBlank() || email == null || email.isBlank()
                            || password == null || password.isBlank()) {
                        req.getSession().setAttribute("flashError", "All fields are required.");
                        break;
                    }
                    if (!java.util.Set.of("OPERATOR", "ADMIN", "STUDENT").contains(role))
                        role = "OPERATOR";

                    if (userDAO.emailExists(email)) {
                        req.getSession().setAttribute("flashError", "Email already registered.");
                        break;
                    }
                    boolean created = authService.registerWithRole(name.trim(), email.trim(), password, role);
                    req.getSession().setAttribute("flashMsg",
                        created ? role + " account created for " + email + "."
                                : "Failed to create account.");
                }
                case "update" -> {
                    int    userId   = Integer.parseInt(req.getParameter("userId"));
                    String name     = req.getParameter("fullName");
                    String email    = req.getParameter("email");
                    String role     = req.getParameter("role");
                    if (name == null || name.isBlank() || email == null || email.isBlank()) {
                        req.getSession().setAttribute("flashError", "Name and email are required.");
                        break;
                    }
                    if (!java.util.Set.of("OPERATOR", "ADMIN", "STUDENT").contains(role))
                        role = "STUDENT";
                    userDAO.update(userId, name.trim(), email.trim(), role);
                    req.getSession().setAttribute("flashMsg", "User #" + userId + " updated.");
                }
                case "delete" -> {
                    int userId = Integer.parseInt(req.getParameter("userId"));
                    userDAO.delete(userId);
                    req.getSession().setAttribute("flashMsg", "User #" + userId + " deleted.");
                }
            }
        } catch (SQLException | NumberFormatException e) {
            req.getSession().setAttribute("flashError", "Operation failed: " + e.getMessage());
        }
        resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
    }
}
