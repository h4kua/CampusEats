package com.campuseats.servlet.student;

import com.campuseats.service.CartService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/student/cart/remove")
public class CartRemoveServlet extends HttpServlet {

    private final CartService cartService = new CartService();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int userId = (int) req.getSession().getAttribute("userId");

        try {
            int cartItemId = Integer.parseInt(req.getParameter("cartItemId"));
            cartService.removeItem(cartItemId, userId);
        } catch (NumberFormatException | SQLException e) {
            req.getSession().setAttribute("flashError", "Failed to remove item.");
        }
        resp.sendRedirect(req.getContextPath() + "/student/cart");
    }
}
