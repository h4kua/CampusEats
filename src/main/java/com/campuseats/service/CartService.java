package com.campuseats.service;

import com.campuseats.dao.CartDAO;
import com.campuseats.dao.MenuItemDAO;
import com.campuseats.model.CartItem;
import com.campuseats.model.MenuItem;

import java.sql.SQLException;
import java.util.List;
import java.util.Optional;

public class CartService {

    private final CartDAO cartDAO = new CartDAO();
    private final MenuItemDAO menuItemDAO = new MenuItemDAO();

    /**
     * Add one unit of an item to the cart.
     * Enforces single-stall-per-cart: throws IllegalStateException if the
     * existing cart belongs to a different stall.
     */
    public void addToCart(int userId, int itemId, int requestedStallId) throws SQLException {
        Optional<MenuItem> itemOpt = menuItemDAO.findById(itemId);
        if (itemOpt.isEmpty() || !itemOpt.get().isAvailable()) {
            throw new IllegalArgumentException("Menu item is not available.");
        }

        int cartStallId = cartDAO.getStallIdFromCart(userId);
        if (cartStallId != 0 && cartStallId != requestedStallId) {
            throw new IllegalStateException(
                "Your cart already contains items from another stall. " +
                "Please clear your cart before ordering from a different stall.");
        }

        cartDAO.addOrUpdateItem(userId, itemId, 1);
    }

    public List<CartItem> getCart(int userId) throws SQLException {
        return cartDAO.getCart(userId);
    }

    public void updateQuantity(int cartItemId, int userId, int newQuantity) throws SQLException {
        if (newQuantity <= 0) {
            cartDAO.removeItem(cartItemId, userId);
        } else {
            cartDAO.updateQuantity(cartItemId, userId, newQuantity);
        }
    }

    public void removeItem(int cartItemId, int userId) throws SQLException {
        cartDAO.removeItem(cartItemId, userId);
    }

    public void clearCart(int userId) throws SQLException {
        cartDAO.clearCart(userId);
    }
}
