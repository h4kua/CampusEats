package com.campuseats.servlet.operator;

import com.campuseats.model.Stall;
import com.campuseats.pattern.command.OrderCommand;
import com.campuseats.pattern.command.OrderCommandInvoker;
import com.campuseats.service.OperatorService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Optional;

/**
 * Handles order-status transition requests from the operator dashboard.
 *
 * <p>Uses the <b>COMMAND pattern (Pattern 7)</b>:
 * <ul>
 *   <li>This servlet is the <b>Invoker</b> — it knows WHEN to execute a command
 *       but not HOW to execute it.</li>
 *   <li>{@link OrderCommandInvoker#createCommand} is the factory that selects the
 *       correct concrete {@link OrderCommand} based on the requested status.</li>
 *   <li>{@link OperatorService} is the <b>Receiver</b> — it contains the actual
 *       business logic.</li>
 * </ul>
 * Adding a new status transition requires only a new Command class —
 * this servlet and the service remain untouched.
 * </p>
 */
@WebServlet("/operator/order/status")
public class OrderStatusServlet extends HttpServlet {

    private final OperatorService    operatorService = new OperatorService();
    private final OrderCommandInvoker invoker         = new OrderCommandInvoker();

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

            // PATTERN 7: COMMAND
            // 1. Create the appropriate Command object for this status transition
            OrderCommand command = OrderCommandInvoker.createCommand(
                    newStatus, operatorService, orderId, stallId);

            if (command == null) {
                req.getSession().setAttribute("flashMsg", "Invalid status.");
            } else {
                // 2. Invoker executes the command (decoupled from what it actually does)
                boolean ok = invoker.invoke(command);
                req.getSession().setAttribute("flashMsg",
                    ok ? "Order #" + orderId + " → " + newStatus
                       : "Failed to update status.");
            }

        } catch (NumberFormatException | SQLException e) {
            req.getSession().setAttribute("flashMsg", "An error occurred while updating the status.");
        }
        resp.sendRedirect(req.getContextPath() + "/operator/dashboard");
    }
}
