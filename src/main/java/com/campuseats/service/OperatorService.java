package com.campuseats.service;

import com.campuseats.dao.MenuItemDAO;
import com.campuseats.dao.OperatorOrderDAO;
import com.campuseats.dao.StallDAO;
import com.campuseats.model.MenuItem;
import com.campuseats.model.Order;
import com.campuseats.model.Stall;

import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;
import java.util.Optional;
import java.util.Set;

public class OperatorService {

    private static final Set<String> ALLOWED_STATUSES =
            Set.of("CONFIRMED", "PREPARING", "READY", "COLLECTED", "CANCELLED");

    private final StallDAO             stallDAO    = new StallDAO();
    private final OperatorOrderDAO     orderDAO    = new OperatorOrderDAO();
    private final MenuItemDAO          menuItemDAO = new MenuItemDAO();
    private final NotificationService  notifSvc    = new NotificationService();

    // ── Stall ────────────────────────────────────────────────────────────────

    public Optional<Stall> getStallByOperator(int operatorId) throws SQLException {
        return stallDAO.findByOperatorId(operatorId);
    }

    // ── Orders ───────────────────────────────────────────────────────────────

    public List<Order> getOrders(int stallId) throws SQLException {
        return orderDAO.findByStallOrdered(stallId);
    }

    public List<Order> getOrdersWithItems(int stallId) throws SQLException {
        return orderDAO.findByStallOrderedWithItems(stallId);
    }

    /**
     * Advance an order to newStatus. Only validated statuses are accepted.
     * Ownership is enforced by scoping the UPDATE to stallId.
     * A notification is created for the student on every successful transition.
     */
    public boolean updateOrderStatus(int orderId, int stallId, String newStatus)
            throws SQLException {
        if (!ALLOWED_STATUSES.contains(newStatus)) return false;
        boolean updated = orderDAO.updateStatus(orderId, stallId, newStatus);
        if (updated) {
            int userId = orderDAO.getUserIdByOrder(orderId);
            if (userId > 0) {
                notifSvc.notify(userId, orderId, buildStatusMessage(orderId, newStatus));
            }
        }
        return updated;
    }

    private String buildStatusMessage(int orderId, String status) {
        return switch (status) {
            case "CONFIRMED"  -> "Pesanan #" + orderId + " dikonfirmasi oleh penjual.";
            case "PREPARING"  -> "Pesanan #" + orderId + " sedang dipersiapkan.";
            case "READY"      -> "Pesanan #" + orderId + " siap diambil! Silakan ke kantin.";
            case "COLLECTED"  -> "Pesanan #" + orderId + " telah diambil. Selamat menikmati!";
            case "CANCELLED"  -> "Pesanan #" + orderId + " dibatalkan oleh penjual.";
            default           -> "Status pesanan #" + orderId + " diperbarui menjadi " + status + ".";
        };
    }

    // ── Menu management ──────────────────────────────────────────────────────

    public List<MenuItem> getMenuItems(int stallId) throws SQLException {
        return menuItemDAO.findAllByStall(stallId);
    }

    public Optional<MenuItem> getMenuItem(int itemId, int stallId) throws SQLException {
        return menuItemDAO.findByIdInStall(itemId, stallId);
    }

    public void addMenuItem(int stallId, String name, String description,
                            BigDecimal price, String category,
                            boolean veg, boolean halal, boolean spicy) throws SQLException {
        MenuItem item = new MenuItem();
        item.setStallId(stallId);
        item.setName(name);
        item.setDescription(description);
        item.setPrice(price);
        item.setCategory(category);
        item.setVegetarian(veg);
        item.setHalal(halal);
        item.setSpicy(spicy);
        item.setAvailable(true);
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
