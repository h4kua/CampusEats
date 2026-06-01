package com.campuseats.servlet.operator;

import com.campuseats.model.Stall;
import com.campuseats.service.OperatorService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Optional;

@WebServlet("/operator/order/status")
public class OrderStatusServlet extends HttpServlet {

    private final OperatorService operatorService = new OperatorService();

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
            int    stallId   = stallOpt.get().getStallId();
            int    orderId   = Integer.parseInt(req.getParameter("orderId"));
            String newStatus = req.getParameter("status");

            boolean updated = operatorService.updateOrderStatus(orderId, stallId, newStatus);
            req.getSession().setAttribute("flashMsg",
                updated ? "Pesanan #" + orderId + " → " + newStatus
                        : "Gagal memperbarui status.");
        } catch (NumberFormatException | SQLException e) {
            req.getSession().setAttribute("flashMsg", "Terjadi kesalahan saat memperbarui status.");
        }
        resp.sendRedirect(req.getContextPath() + "/operator/dashboard");
    }
}
