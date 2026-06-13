package com.campuseats.pattern.observer;

/**
 * ╔══════════════════════════════════════════════════════════════════╗
 * ║  DESIGN PATTERN 2 — OBSERVER  (Observer / Listener interface)    ║
 * ╠══════════════════════════════════════════════════════════════════╣
 * ║  Intent:                                                         ║
 * ║    Define a one-to-many dependency between objects so that when  ║
 * ║    one object (Subject) changes state, all its dependents        ║
 * ║    (Observers) are notified and updated automatically.           ║
 * ║                                                                  ║
 * ║  Role in CampusEats:                                             ║
 * ║    When an operator changes an order's status, every registered  ║
 * ║    observer is automatically notified. Currently the             ║
 * ║    NotificationObserver sends an in-app alert to the student.    ║
 * ║    Adding more observers (email, push-notification) requires     ║
 * ║    zero changes to OperatorService.                              ║
 * ╚══════════════════════════════════════════════════════════════════╝
 *
 * <p>This is the <b>Observer</b> interface. Implement it to react to
 * order-status changes without tight-coupling to {@code OperatorService}.</p>
 */
public interface OrderStatusObserver {

    /**
     * Called by the Subject ({@code OperatorService}) whenever an order's
     * status transitions to a new value.
     *
     * @param orderId   the order that changed
     * @param userId    the student who placed the order (notification target)
     * @param newStatus the new status string (CONFIRMED / PREPARING / READY /
     *                  COLLECTED / CANCELLED)
     */
    void onStatusChanged(int orderId, int userId, String newStatus);
}
