package com.campuseats.servlet.student;

import com.campuseats.model.Notification;
import com.campuseats.service.NotificationService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/student/notifications")
public class NotificationServlet extends HttpServlet {

    private final NotificationService notifSvc = new NotificationService();

    /** Display all notifications without auto-clearing read state. */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int userId = (int) req.getSession().getAttribute("userId");
        try {
            req.setAttribute("notifications", notifSvc.getAll(userId));
        } catch (SQLException e) {
            req.setAttribute("error", "Failed to load notifications. Please try again.");
        }
        req.getRequestDispatcher("/WEB-INF/views/student/notifications.jsp")
           .forward(req, resp);
    }

    /** POST: action=readAll or action=read&notifId=X */
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int userId = (int) req.getSession().getAttribute("userId");
        String action = req.getParameter("action");
        try {
            switch (action == null ? "" : action) {
                case "readAll"   -> notifSvc.markAllRead(userId);
                case "deleteAll" -> notifSvc.deleteAll(userId);
                case "read"   -> {
                    int id = Integer.parseInt(req.getParameter("notifId"));
                    notifSvc.markRead(id, userId);
                }
                case "delete" -> {
                    int id = Integer.parseInt(req.getParameter("notifId"));
                    notifSvc.delete(id, userId);
                }
            }
        } catch (Exception ignored) {}
        resp.sendRedirect(req.getContextPath() + "/student/notifications");
    }
}
