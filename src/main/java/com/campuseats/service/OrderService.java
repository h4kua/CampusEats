package com.campuseats.service;

import com.campuseats.config.DBUtil;
import com.campuseats.dao.CartDAO;
import com.campuseats.dao.OrderDAO;
import com.campuseats.model.CartItem;
import com.campuseats.model.Order;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;
import java.util.Optional;

public class OrderService {

    private final CartDAO cartDAO = new CartDAO();
    private final OrderDAO orderDAO = new OrderDAO();

    /**
     * Place an order inside a single JDBC transaction:
     *   1. Load cart — must be non-empty
     *   2. INSERT orders                  → get order_id
     *   3. INSERT each order_item row
     *   4. DELETE all cart_items for user
     *   5. COMMIT  (ROLLBACK on any failure)
     *
     * @param pickupTime optional pickup timestamp — pass null if not specified
     * @return generated order_id
     */
    public int placeOrder(int userId, Timestamp pickupTime) throws SQLException {
        List<CartItem> cartItems = cartDAO.getCart(userId);
        if (cartItems.isEmpty()) {
            throw new IllegalStateException("Keranjang kosong. Tambahkan item terlebih dahulu.");
        }

        int stallId = cartItems.get(0).getStallId();
        BigDecimal total = cartItems.stream()
                .map(CartItem::getSubtotal)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        try (Connection conn = DBUtil.getConnection()) {
            conn.setAutoCommit(false);
            try {
                int orderId = orderDAO.insert(conn, userId, stallId, total, pickupTime);

                for (CartItem ci : cartItems) {
                    orderDAO.insertOrderItem(
                            conn, orderId,
                            ci.getItemId(), ci.getQuantity(), ci.getItemPrice());
                }

                cartDAO.clearCart(conn, userId);
                conn.commit();
                return orderId;

            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        }
    }

    public List<Order> getOrderHistory(int userId) throws SQLException {
        return orderDAO.findByUser(userId);
    }

    public List<Order> getActiveOrders(int userId) throws SQLException {
        return orderDAO.findActiveByUser(userId);
    }

    public Optional<Order> getOrderDetail(int orderId, int userId) throws SQLException {
        return orderDAO.findByIdWithItems(orderId, userId);
    }

    /**
     * Removes a completed order (COLLECTED or CANCELLED) from the student's history.
     * Active orders cannot be deleted this way.
     *
     * @return true if deleted; false if the order doesn't exist, isn't owned by userId,
     *         or isn't in a terminal status
     */
    public boolean deleteFromHistory(int orderId, int userId) throws SQLException {
        return orderDAO.deleteFromHistory(orderId, userId);
    }
}
