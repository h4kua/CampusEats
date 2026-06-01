package com.campuseats.servlet.student;

import com.campuseats.model.MenuItem;
import com.campuseats.model.Stall;
import com.campuseats.service.MenuService;
import com.campuseats.service.OrderService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Optional;

@WebServlet("/student/menu")
public class StudentMenuServlet extends HttpServlet {

    private final MenuService  menuService  = new MenuService();
    private final OrderService orderService = new OrderService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String stallIdParam = req.getParameter("stallId");

        try {
            if (stallIdParam == null || stallIdParam.isBlank()) {
                showStallList(req, resp);
            } else {
                showStallMenu(req, resp, stallIdParam);
            }
        } catch (SQLException e) {
            req.setAttribute("error", "Terjadi kesalahan sistem. Coba lagi nanti.");
            req.getRequestDispatcher("/WEB-INF/views/student/stalls.jsp").forward(req, resp);
        }
    }

    private void showStallList(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, ServletException, IOException {
        List<Stall> stalls = menuService.getAllStalls();
        req.setAttribute("stalls", stalls);

        int userId = (int) req.getSession().getAttribute("userId");
        try {
            req.setAttribute("activeOrders", orderService.getActiveOrders(userId));
        } catch (SQLException ignored) {
            // non-critical — stall list still renders without active orders
        }

        req.getRequestDispatcher("/WEB-INF/views/student/stalls.jsp").forward(req, resp);
    }

    private void showStallMenu(HttpServletRequest req, HttpServletResponse resp,
                                String stallIdParam)
            throws SQLException, ServletException, IOException {
        int stallId;
        try {
            stallId = Integer.parseInt(stallIdParam);
        } catch (NumberFormatException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "ID stall tidak valid.");
            return;
        }

        Optional<Stall> stallOpt = menuService.getStallById(stallId);
        if (stallOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Stall tidak ditemukan.");
            return;
        }

        boolean vegOnly   = "1".equals(req.getParameter("veg"));
        boolean halalOnly = "1".equals(req.getParameter("halal"));
        String  q         = req.getParameter("q");

        List<MenuItem> items = menuService.getMenuByStall(stallId, vegOnly, halalOnly, q);

        req.setAttribute("stall",     stallOpt.get());
        req.setAttribute("items",     items);
        req.setAttribute("vegOnly",   vegOnly);
        req.setAttribute("halalOnly", halalOnly);
        req.setAttribute("q",         q != null ? q : "");
        req.getRequestDispatcher("/WEB-INF/views/student/stall-menu.jsp").forward(req, resp);
    }
}
