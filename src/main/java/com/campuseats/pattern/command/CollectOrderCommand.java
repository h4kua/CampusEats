package com.campuseats.pattern.command;

import com.campuseats.service.OperatorService;

/**
 * DESIGN PATTERN 7 — COMMAND  (Concrete Command)
 * Transitions an order to COLLECTED status.
 */
public class CollectOrderCommand extends AbstractOrderStatusCommand {

    public CollectOrderCommand(OperatorService operatorService, int orderId, int stallId) {
        super(operatorService, orderId, stallId);
    }

    @Override protected String targetStatus()  { return "COLLECTED"; }
    @Override public    String getDescription(){ return "Mark order #" + orderId + " as collected"; }
}
