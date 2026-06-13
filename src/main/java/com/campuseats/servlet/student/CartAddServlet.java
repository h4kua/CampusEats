package com.campuseats.servlet.student;

import com.campuseats.service.CartService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/student/cart/add")
public class CartAddServlet extends HttpServlet {

    private final CartService cartService = new CartService();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int userId = (int) req.getSession().getAttribute("userId");

        String itemIdParam  = req.getParameter("itemId");
        String stallIdParam = req.getParameter("stallId");

        if (itemIdParam == null || stallIdParam == null) {
            resp.sendRedirect(req.getContextPath() + "/student/cart");
            return;
        }

        try {
            int itemId  = Integer.parseInt(itemIdParam);
            int stallId = Integer.parseInt(stallIdParam);
            cartService.addToCart(userId, itemId, stallId);
            resp.sendRedirect(req.getContextPath() + "/student/cart?added=1");

        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/student/cart");

        } catch (IllegalArgumentException e) {
            req.getSession().setAttribute("flashError", e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/student/menu?stallId=" + stallIdParam);

        } catch (IllegalStateException e) {
            req.getSession().setAttribute("flashError", e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/student/cart");

        } catch (SQLException e) {
            req.getSession().setAttribute("flashError", "Failed to add item. Please try again.");
            resp.sendRedirect(req.getContextPath() + "/student/cart");
        }
    }
}
