package com.campuseats.pattern.command;

import com.campuseats.service.OperatorService;

import java.sql.SQLException;

/**
 * DESIGN PATTERN 7 — COMMAND  (Abstract Concrete Command base)
 *
 * <p>Holds the Receiver ({@link OperatorService}) and common fields (orderId, stallId).
 * Each concrete subclass supplies the target status string and description.</p>
 */
public abstract class AbstractOrderStatusCommand implements OrderCommand {

    protected final OperatorService operatorService;
    protected final int             orderId;
    protected final int             stallId;

    private boolean result = false;

    protected AbstractOrderStatusCommand(OperatorService operatorService,
                                         int orderId, int stallId) {
        this.operatorService = operatorService;
        this.orderId         = orderId;
        this.stallId         = stallId;
    }

    /** @return the status string this command transitions the order to */
    protected abstract String targetStatus();

    @Override
    public void execute() throws SQLException {
        result = operatorService.updateOrderStatus(orderId, stallId, targetStatus());
    }

    /** @return whether the last {@link #execute()} call was successful */
    public boolean wasSuccessful() { return result; }
}
