package com.campuseats.pattern.command;

import com.campuseats.service.OperatorService;

/**
 * DESIGN PATTERN 7 — COMMAND  (Concrete Command)
 * Transitions an order to PREPARING status.
 */
public class PrepareOrderCommand extends AbstractOrderStatusCommand {

    public PrepareOrderCommand(OperatorService operatorService, int orderId, int stallId) {
        super(operatorService, orderId, stallId);
    }

    @Override protected String targetStatus()  { return "PREPARING"; }
    @Override public    String getDescription(){ return "Start preparing order #" + orderId; }
}
