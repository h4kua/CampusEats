package com.campuseats.pattern.command;

import java.sql.SQLException;

/**
 * ╔══════════════════════════════════════════════════════════════════╗
 * ║  DESIGN PATTERN 7 — COMMAND                                      ║
 * ╠══════════════════════════════════════════════════════════════════╣
 * ║  Intent:                                                         ║
 * ║    Encapsulate a request as an object, thereby letting you        ║
 * ║    parameterize clients with different requests, queue or log    ║
 * ║    requests, and support undoable operations.                    ║
 * ║                                                                  ║
 * ║  Role in CampusEats:                                             ║
 * ║    Each order-status transition (Confirm, Prepare, Mark Ready,   ║
 * ║    Collect, Cancel) is a Command object. OrderStatusServlet       ║
 * ║    (Invoker) receives the user's intent, creates the right       ║
 * ║    command, and calls execute() — completely decoupled from      ║
 * ║    the OperatorService (Receiver).                               ║
 * ╚══════════════════════════════════════════════════════════════════╝
 *
 * <p>This is the <b>Command</b> interface. Concrete commands encapsulate
 * one order-status transition and its side effects (notification).</p>
 */
public interface OrderCommand {

    /** Executes the order-status transition encapsulated by this command. */
    void execute() throws SQLException;

    /** Short human-readable description of what this command does. */
    String getDescription();
}
