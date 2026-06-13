package com.campuseats.pattern.observer;

/**
 * DESIGN PATTERN 2 — OBSERVER (Subject interface)
 *
 * <p>The Subject maintains a list of {@link OrderStatusObserver}s and broadcasts
 * state changes to all of them. {@code OperatorService} implements this interface.</p>
 */
public interface OrderStatusSubject {

    /** Register a new observer to receive order-status events. */
    void registerObserver(OrderStatusObserver observer);

    /** Remove a previously registered observer. */
    void removeObserver(OrderStatusObserver observer);

    /**
     * Notify all registered observers that an order's status changed.
     *
     * @param orderId   the order that changed
     * @param userId    the student owner of the order
     * @param newStatus the new status value
     */
    void notifyObservers(int orderId, int userId, String newStatus);
}
