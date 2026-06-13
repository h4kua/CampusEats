package com.campuseats.pattern.factory;

/**
 * DESIGN PATTERN 4 — FACTORY METHOD  (Concrete Creator)
 *
 * <p>Produces English notification messages for each order-status transition.
 * Swap this with another {@link NotificationMessageFactory} subclass to change all
 * notification text without touching the Observer or Service layers.</p>
 */
public class OrderStatusMessageFactory extends NotificationMessageFactory {

    /**
     * Concrete Factory Method — decides which message String to create
     * based on the incoming {@code status}.
     */
    @Override
    public String createMessage(int orderId, String status) {
        return switch (status) {
            case "CONFIRMED"  -> "Order #" + orderId + " has been confirmed by the seller.";
            case "PREPARING"  -> "Order #" + orderId + " is being prepared.";
            case "READY"      -> "Order #" + orderId + " is ready for pickup! Please head to the canteen.";
            case "COLLECTED"  -> "Order #" + orderId + " has been collected. Enjoy your meal!";
            case "CANCELLED"  -> "Order #" + orderId + " was cancelled by the seller.";
            default           -> "Order #" + orderId + " status updated to " + status + ".";
        };
    }
}
