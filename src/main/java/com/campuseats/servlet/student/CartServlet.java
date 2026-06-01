package com.campuseats.servlet.student;

import com.campuseats.model.CartItem;
import com.campuseats.service.CartService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/student/cart")
public class CartServlet extends HttpServlet {

    private final CartService cartService = new CartService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int userId = (int) req.getSession().getAttribute("userId");

        // Flash messages from session (set by redirect servlets)
        String flashError = (String) req.getSession().getAttribute("flashError");
        if (flashError != null) {
            req.setAttribute("error", flashError);
            req.getSession().removeAttribute("flashError");
        }
        if ("1".equals(req.getParameter("added"))) {
            req.setAttribute("success", "Item berhasil ditambahkan ke keranjang.");
        }

        try {
            List<CartItem> items = cartService.getCart(userId);
            BigDecimal total = items.stream()
                    .map(CartItem::getSubtotal)
                    .reduce(BigDecimal.ZERO, BigDecimal::add);
            req.setAttribute("cartItems", items);
            req.setAttribute("cartTotal", total);
        } catch (SQLException e) {
            req.setAttribute("error", "Gagal memuat keranjang. Coba lagi nanti.");
        }
        req.getRequestDispatcher("/WEB-INF/views/student/cart.jsp").forward(req, resp);
    }
}
