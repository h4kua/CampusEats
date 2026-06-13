package com.campuseats.pattern.command;

import com.campuseats.service.OperatorService;

/**
 * DESIGN PATTERN 7 — COMMAND  (Concrete Command)
 * Transitions an order to CANCELLED status.
 */
public class CancelOrderCommand extends AbstractOrderStatusCommand {

    public CancelOrderCommand(OperatorService operatorService, int orderId, int stallId) {
        super(operatorService, orderId, stallId);
    }

    @Override protected String targetStatus()  { return "CANCELLED"; }
    @Override public    String getDescription(){ return "Cancel order #" + orderId; }
}
