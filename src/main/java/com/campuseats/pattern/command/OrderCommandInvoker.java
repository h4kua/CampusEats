package com.campuseats.pattern.command;

import com.campuseats.service.OperatorService;

import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * DESIGN PATTERN 7 — COMMAND  (Invoker)
 *
 * <p>The Invoker holds a queue of {@link OrderCommand}s and executes them.
 * It knows nothing about what each command does internally — it simply calls
 * {@link OrderCommand#execute()} and records the history for auditing.</p>
 *
 * <p>Usage in {@code OrderStatusServlet}:</p>
 * <pre>
 *   OrderCommand cmd = OrderCommandFactory.create(status, operatorService, orderId, stallId);
 *   boolean ok = new OrderCommandInvoker().invoke(cmd);
 * </pre>
 */
public class OrderCommandInvoker {

    /** Audit log — keeps descriptions of all executed commands this session. */
    private final List<String> commandHistory = new ArrayList<>();

    /**
     * Executes the given command and appends its description to the history.
     *
     * @param command the command to execute
     * @return {@code true} if the command succeeded; relies on
     *         {@link AbstractOrderStatusCommand#wasSuccessful()} when applicable
     * @throws SQLException if the underlying DB call fails
     */
    public boolean invoke(OrderCommand command) throws SQLException {
        command.execute();
        commandHistory.add(command.getDescription());

        if (command instanceof AbstractOrderStatusCommand asc) {
            return asc.wasSuccessful();
        }
        return true;
    }

    /** Returns an unmodifiable view of all commands executed through this invoker. */
    public List<String> getHistory() {
        return List.copyOf(commandHistory);
    }

    // ── Factory method (static helper for servlet use) ────────────────────────

    /**
     * Creates the concrete {@link OrderCommand} matching {@code status}.
     *
     * @param status          the desired new status string
     * @param operatorService the Receiver
     * @param orderId         target order
     * @param stallId         owning stall (for ownership enforcement)
     * @return appropriate concrete command, or {@code null} for an unknown status
     */
    public static OrderCommand createCommand(String status,
                                             OperatorService operatorService,
                                             int orderId, int stallId) {
        return switch (status) {
            case "CONFIRMED"  -> new ConfirmOrderCommand(operatorService, orderId, stallId);
            case "PREPARING"  -> new PrepareOrderCommand(operatorService, orderId, stallId);
            case "READY"      -> new MarkReadyCommand(operatorService, orderId, stallId);
            case "COLLECTED"  -> new CollectOrderCommand(operatorService, orderId, stallId);
            case "CANCELLED"  -> new CancelOrderCommand(operatorService, orderId, stallId);
            default           -> null;
        };
    }
}
