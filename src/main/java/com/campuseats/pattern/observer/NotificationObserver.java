package com.campuseats.pattern.observer;

import com.campuseats.pattern.factory.NotificationMessageFactory;
import com.campuseats.pattern.factory.OrderStatusMessageFactory;
import com.campuseats.service.NotificationService;

import java.sql.SQLException;

/**
 * DESIGN PATTERN 2 — OBSERVER  (Concrete Observer)
 * DESIGN PATTERN 4 — FACTORY METHOD  (uses OrderStatusMessageFactory)
 *
 * <p>This observer reacts to order-status changes by persisting an in-app
 * notification for the student. It delegates message creation to a
 * {@link NotificationMessageFactory}, keeping the notification text
 * interchangeable without touching this class (Open/Closed principle).</p>
 */
public class NotificationObserver implements OrderStatusObserver {

    private final NotificationService       notificationService;
    private final NotificationMessageFactory messageFactory;

    /**
     * @param notificationService service that persists the notification record
     * @param messageFactory      factory that builds the human-readable message
     */
    public NotificationObserver(NotificationService notificationService,
                                NotificationMessageFactory messageFactory) {
        this.notificationService = notificationService;
        this.messageFactory      = messageFactory;
    }

    /** Convenience constructor using the default Bahasa-Indonesia message factory. */
    public NotificationObserver(NotificationService notificationService) {
        this(notificationService, new OrderStatusMessageFactory());
    }

    /**
     * Triggered by the Subject ({@code OperatorService}) when an order status changes.
     * Builds the appropriate message via the Factory Method and persists it.
     */
    @Override
    public void onStatusChanged(int orderId, int userId, String newStatus) {
        String message = messageFactory.createMessage(orderId, newStatus);
        try {
            notificationService.notify(userId, orderId, message);
        } catch (SQLException e) {
            // Notification failure must not disrupt the order-status transaction.
            System.err.println("[NotificationObserver] Failed to send notification: " + e.getMessage());
        }
    }
}
