package com.campuseats.pattern.factory;

/**
 * ╔══════════════════════════════════════════════════════════════════╗
 * ║  DESIGN PATTERN 4 — FACTORY METHOD                               ║
 * ╠══════════════════════════════════════════════════════════════════╣
 * ║  Intent:                                                         ║
 * ║    Define an interface for creating an object, but let           ║
 * ║    subclasses decide which class to instantiate. The Factory     ║
 * ║    Method lets a class defer instantiation to subclasses.        ║
 * ║                                                                  ║
 * ║  Role in CampusEats:                                             ║
 * ║    NotificationMessageFactory declares the factory method        ║
 * ║    createMessage(). Concrete subclasses (e.g.                    ║
 * ║    OrderStatusMessageFactory) override it to produce the         ║
 * ║    correct notification text. Adding a new language variant      ║
 * ║    (e.g. EnglishMessageFactory) requires only a new subclass.    ║
 * ╚══════════════════════════════════════════════════════════════════╝
 *
 * <p>This is the <b>Creator</b> (abstract). It declares the factory method
 * {@link #createMessage(int, String)} that concrete subclasses must implement.</p>
 */
public abstract class NotificationMessageFactory {

    /**
     * Factory Method — subclasses override this to produce the notification text
     * appropriate for the given order status.
     *
     * @param orderId  the order that changed status
     * @param status   new status (CONFIRMED / PREPARING / READY / COLLECTED / CANCELLED)
     * @return         human-readable notification message shown to the student
     */
    public abstract String createMessage(int orderId, String status);

    /**
     * Template method that wraps the factory method with any shared pre/post logic.
     * Currently delegates directly to {@link #createMessage(int, String)}.
     */
    public final String buildNotification(int orderId, String status) {
        return createMessage(orderId, status);
    }
}
