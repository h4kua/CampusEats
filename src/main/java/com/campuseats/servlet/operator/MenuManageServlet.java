package com.campuseats.servlet.operator;

import com.campuseats.model.MenuItem;
import com.campuseats.model.Stall;
import com.campuseats.service.OperatorService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Optional;

@WebServlet("/operator/menu")
public class MenuManageServlet extends HttpServlet {

    private final OperatorService operatorService = new OperatorService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int operatorId = (int) req.getSession().getAttribute("userId");

        String flashMsg = (String) req.getSession().getAttribute("flashMsg");
        if (flashMsg != null) {
            req.setAttribute("flashMsg", flashMsg);
            req.getSession().removeAttribute("flashMsg");
        }

        try {
            Optional<Stall> stallOpt = operatorService.getStallByOperator(operatorId);
            if (stallOpt.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/operator/dashboard");
                return;
            }
            Stall stall = stallOpt.get();
            List<MenuItem> items = operatorService.getMenuItems(stall.getStallId());
            req.setAttribute("stall", stall);
            req.setAttribute("items", items);
        } catch (SQLException e) {
            req.setAttribute("error", "Failed to load menu.");
        }
        req.getRequestDispatcher("/WEB-INF/views/operator/menu-manage.jsp").forward(req, resp);
    }

    /** Toggle availability or delete from menu-manage.jsp. */
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int operatorId = (int) req.getSession().getAttribute("userId");
        try {
            Optional<Stall> stallOpt = operatorService.getStallByOperator(operatorId);
            if (stallOpt.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/operator/dashboard");
                return;
            }
            int stallId = stallOpt.get().getStallId();
            int itemId  = Integer.parseInt(req.getParameter("itemId"));
            String action = req.getParameter("action");

            if ("delete".equals(action)) {
                operatorService.deleteMenuItem(itemId, stallId);
                req.getSession().setAttribute("flashMsg", "Menu item deleted successfully.");
            } else {
                boolean avail = "1".equals(req.getParameter("available"));
                operatorService.toggleAvailability(itemId, stallId, avail);
                req.getSession().setAttribute("flashMsg", "Menu item status updated successfully.");
            }
        } catch (NumberFormatException | SQLException e) {
            req.getSession().setAttribute("flashMsg", "Operation failed. Please try again.");
        }
        resp.sendRedirect(req.getContextPath() + "/operator/menu");
    }
}
