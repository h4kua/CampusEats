package com.campuseats.pattern.command;

import com.campuseats.service.OperatorService;

/**
 * DESIGN PATTERN 7 — COMMAND  (Concrete Command)
 * Transitions an order to CONFIRMED status.
 */
public class ConfirmOrderCommand extends AbstractOrderStatusCommand {

    public ConfirmOrderCommand(OperatorService operatorService, int orderId, int stallId) {
        super(operatorService, orderId, stallId);
    }

    @Override protected String targetStatus()  { return "CONFIRMED"; }
    @Override public    String getDescription(){ return "Confirm order #" + orderId; }
}
