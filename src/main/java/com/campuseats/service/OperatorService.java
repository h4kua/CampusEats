package com.campuseats.service;

import com.campuseats.dao.MenuItemDAO;
import com.campuseats.dao.OperatorOrderDAO;
import com.campuseats.dao.StallDAO;
import com.campuseats.model.MenuItem;
import com.campuseats.model.Order;
import com.campuseats.model.Stall;
import com.campuseats.pattern.builder.MenuItemBuilder;
import com.campuseats.pattern.observer.NotificationObserver;
import com.campuseats.pattern.observer.OrderStatusObserver;
import com.campuseats.pattern.observer.OrderStatusSubject;

import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.Set;

/**
 * Service layer for operator operations.
 *
 * <p>Implements {@link OrderStatusSubject} — <b>OBSERVER pattern (Pattern 2)</b>:
 * when an order status changes, every registered {@link OrderStatusObserver} is
 * notified automatically. The {@link NotificationObserver} is registered in the
 * constructor; new observers (email, push, analytics) can be added without
 * touching this class (Open/Closed principle).</p>
 *
 * <p>Uses <b>BUILDER pattern (Pattern 8)</b> in {@link #addMenuItem} to
 * construct {@link MenuItem} objects through a validated fluent API.</p>
 */
public class OperatorService implements OrderStatusSubject {

    private static final Set<String> ALLOWED_STATUSES =
            Set.of("CONFIRMED", "PREPARING", "READY", "COLLECTED", "CANCELLED");

    private final StallDAO         stallDAO    = new StallDAO();
    private final OperatorOrderDAO orderDAO    = new OperatorOrderDAO();
    private final MenuItemDAO      menuItemDAO = new MenuItemDAO();

    // ── PATTERN 2: OBSERVER ──────────────────────────────────────────────────
    /** Registry of all objects interested in order-status transitions. */
    private final List<OrderStatusObserver> observers = new ArrayList<>();

    public OperatorService() {
        // Register the in-app notification observer.
        // To add email alerts: registerObserver(new EmailObserver(emailService));
        // No changes to this class needed — that is the power of Observer.
        registerObserver(new NotificationObserver(new NotificationService()));
    }

    // ── OrderStatusSubject implementation ─────────────────────────────────────

    @Override
    public void registerObserver(OrderStatusObserver observer) {
        observers.add(observer);
    }

    @Override
    public void removeObserver(OrderStatusObserver observer) {
        observers.remove(observer);
    }

    @Override
    public void notifyObservers(int orderId, int userId, String newStatus) {
        for (OrderStatusObserver obs : observers) {
            obs.onStatusChanged(orderId, userId, newStatus);
        }
    }

    // ── Stall ─────────────────────────────────────────────────────────────────

    public Optional<Stall> getStallByOperator(int operatorId) throws SQLException {
        return stallDAO.findByOperatorId(operatorId);
    }

    // ── Orders ────────────────────────────────────────────────────────────────

    public List<Order> getOrders(int stallId) throws SQLException {
        return orderDAO.findByStallOrdered(stallId);
    }

    public List<Order> getOrdersWithItems(int stallId) throws SQLException {
        return orderDAO.findByStallOrderedWithItems(stallId);
    }

    /**
     * Advances an order to {@code newStatus}.
     *
     * <p>On success, calls {@link #notifyObservers} — the Observer pattern
     * broadcasts the change to every registered listener automatically.</p>
     */
    public boolean updateOrderStatus(int orderId, int stallId, String newStatus)
            throws SQLException {
        if (!ALLOWED_STATUSES.contains(newStatus)) return false;

        boolean updated = orderDAO.updateStatus(orderId, stallId, newStatus);
        if (updated) {
            int userId = orderDAO.getUserIdByOrder(orderId);
            if (userId > 0) {
                // PATTERN 2: OBSERVER — all registered observers are notified here
                notifyObservers(orderId, userId, newStatus);
            }
        }
        return updated;
    }

    // ── Menu management ───────────────────────────────────────────────────────

    public List<MenuItem> getMenuItems(int stallId) throws SQLException {
        return menuItemDAO.findAllByStall(stallId);
    }

    public Optional<MenuItem> getMenuItem(int itemId, int stallId) throws SQLException {
        return menuItemDAO.findByIdInStall(itemId, stallId);
    }

    /**
     * Creates a new menu item using the <b>BUILDER pattern (Pattern 8)</b>.
     *
     * <p>The {@link MenuItemBuilder} validates mandatory fields (stallId, name, price)
     * before constructing the object, preventing partially-initialized entities
     * from reaching the DAO layer.</p>
     */
    public void addMenuItem(int stallId, String name, String description,
                            BigDecimal price, String category,
                            boolean veg, boolean halal, boolean spicy) throws SQLException {
        // PATTERN 8: BUILDER — validated, fluent construction of MenuItem
        MenuItem item = new MenuItemBuilder()
                .stallId(stallId)
                .name(name)
                .description(description)
                .price(price)
                .category(category)
                .vegetarian(veg)
                .halal(halal)
                .spicy(spicy)
                .available(true)
                .build();

        menuItemDAO.insert(item);
    }

    public boolean updateMenuItem(int itemId, int stallId, String name, String description,
                                  BigDecimal price, String category,
                                  boolean veg, boolean halal, boolean spicy,
                                  boolean available) throws SQLException {
        MenuItem item = new MenuItem();
        item.setItemId(itemId);
        item.setName(name);
        item.setDescription(description);
        item.setPrice(price);
        item.setCategory(category);
        item.setVegetarian(veg);
        item.setHalal(halal);
        item.setSpicy(spicy);
        item.setAvailable(available);
        return menuItemDAO.update(item, stallId);
    }

    public boolean toggleAvailability(int itemId, int stallId, boolean available)
            throws SQLException {
        return menuItemDAO.setAvailability(itemId, stallId, available);
    }

    public boolean deleteMenuItem(int itemId, int stallId) throws SQLException {
        return menuItemDAO.delete(itemId, stallId);
    }
}
