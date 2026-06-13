package com.campuseats.pattern.command;

import com.campuseats.service.OperatorService;

/**
 * DESIGN PATTERN 7 — COMMAND  (Concrete Command)
 * Transitions an order to READY status.
 */
public class MarkReadyCommand extends AbstractOrderStatusCommand {

    public MarkReadyCommand(OperatorService operatorService, int orderId, int stallId) {
        super(operatorService, orderId, stallId);
    }

    @Override protected String targetStatus()  { return "READY"; }
    @Override public    String getDescription(){ return "Mark order #" + orderId + " as ready"; }
}
