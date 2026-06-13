package com.campuseats.servlet.operator;

import com.campuseats.model.MenuItem;
import com.campuseats.model.Stall;
import com.campuseats.service.OperatorService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.Optional;

/** GET ?itemId=X → edit form  |  GET (no itemId) → add form  |  POST → save */
@WebServlet("/operator/menu/item")
public class MenuItemServlet extends HttpServlet {

    private final OperatorService operatorService = new OperatorService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int operatorId = (int) req.getSession().getAttribute("userId");
        try {
            Optional<Stall> stallOpt = operatorService.getStallByOperator(operatorId);
            if (stallOpt.isEmpty()) {
                resp.sendRedirect(req.getContextPath() + "/operator/dashboard");
                return;
            }
            req.setAttribute("stall", stallOpt.get());

            String itemIdParam = req.getParameter("itemId");
            if (itemIdParam != null && !itemIdParam.isBlank()) {
                int stallId = stallOpt.get().getStallId();
                operatorService.getMenuItem(Integer.parseInt(itemIdParam), stallId)
                               .ifPresent(item -> req.setAttribute("editItem", item));
            }
        } catch (NumberFormatException | SQLException e) {
            req.setAttribute("error", "Failed to load data.");
        }
        req.getRequestDispatcher("/WEB-INF/views/operator/menu-form.jsp").forward(req, resp);
    }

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

            String name        = req.getParameter("name");
            String description = req.getParameter("description");
            String priceStr    = req.getParameter("price");
            String category    = req.getParameter("category");
            boolean veg        = "on".equals(req.getParameter("vegetarian"));
            boolean halal      = "on".equals(req.getParameter("halal"));
            boolean spicy      = "on".equals(req.getParameter("spicy"));

            if (name == null || name.isBlank() || priceStr == null || priceStr.isBlank()) {
                req.getSession().setAttribute("flashMsg", "Name and price are required.");
                resp.sendRedirect(req.getContextPath() + "/operator/menu");
                return;
            }
            BigDecimal price = new BigDecimal(priceStr);

            String itemIdParam = req.getParameter("itemId");
            if (itemIdParam != null && !itemIdParam.isBlank()) {
                boolean available = "on".equals(req.getParameter("available"));
                operatorService.updateMenuItem(
                        Integer.parseInt(itemIdParam), stallId,
                        name, description, price, category,
                        veg, halal, spicy, available);
                req.getSession().setAttribute("flashMsg", "Menu item updated successfully.");
            } else {
                operatorService.addMenuItem(stallId, name, description, price, category,
                        veg, halal, spicy);
                req.getSession().setAttribute("flashMsg", "New menu item added successfully.");
            }
        } catch (NumberFormatException | SQLException e) {
            req.getSession().setAttribute("flashMsg", "Failed to save menu item. Please try again.");
        }
        resp.sendRedirect(req.getContextPath() + "/operator/menu");
    }
}
