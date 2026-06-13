package com.campuseats.servlet.student;

import com.campuseats.pattern.template.BaseServlet;
import com.campuseats.service.NotificationService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;

/**
 * Manages a student's in-app notifications.
 *
 * <p>Extends {@link BaseServlet} — <b>TEMPLATE METHOD pattern (Pattern 6)</b>:
 * {@code BaseServlet.doGet()} and {@code BaseServlet.doPost()} define the
 * invariant skeleton (session check, {@link SQLException} handling, error
 * forwarding). This class only supplies the variant steps by overriding
 * {@link #processGet} and {@link #processPost}.</p>
 */
@WebServlet("/student/notifications")
public class NotificationServlet extends BaseServlet {

    private final NotificationService notifSvc = new NotificationService();

    /**
     * TEMPLATE METHOD hook — variant step for GET.
     * Loads all notifications for the current user.
     * SQLException is caught by the template in BaseServlet.doGet().
     */
    @Override
    protected void processGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException, SQLException {
        int userId = getSessionUserId(req);
        req.setAttribute("notifications", notifSvc.getAll(userId));
        req.getRequestDispatcher("/WEB-INF/views/student/notifications.jsp")
           .forward(req, resp);
    }

    /**
     * TEMPLATE METHOD hook — variant step for POST.
     * Handles readAll / deleteAll / read / delete actions.
     * SQLException is caught by the template in BaseServlet.doPost().
     */
    @Override
    protected void processPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException, SQLException {
        int userId = getSessionUserId(req);
        String action = req.getParameter("action");

        switch (action == null ? "" : action) {
            case "readAll"   -> notifSvc.markAllRead(userId);
            case "deleteAll" -> notifSvc.deleteAll(userId);
            case "read"      -> {
                int id = Integer.parseInt(req.getParameter("notifId"));
                notifSvc.markRead(id, userId);
            }
            case "delete"    -> {
                int id = Integer.parseInt(req.getParameter("notifId"));
                notifSvc.delete(id, userId);
            }
            default -> { /* unknown action — no-op */ }
        }
        resp.sendRedirect(req.getContextPath() + "/student/notifications");
    }
}
