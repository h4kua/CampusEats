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

    /** Display all notifications and mark them all as read. */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int userId = (int) req.getSession().getAttribute("userId");
        try {
            List<Notification> notifications = notifSvc.getAll(userId);
            req.setAttribute("notifications", notifications);
            notifSvc.markAllRead(userId);
            req.setAttribute("notifCount", 0);  // page just cleared them
        } catch (SQLException e) {
            req.setAttribute("error", "Gagal memuat notifikasi. Coba lagi nanti.");
        }
        req.getRequestDispatcher("/WEB-INF/views/student/notifications.jsp")
           .forward(req, resp);
    }
}
