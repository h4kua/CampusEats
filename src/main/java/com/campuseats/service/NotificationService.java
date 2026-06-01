package com.campuseats.service;

import com.campuseats.dao.NotificationDAO;
import com.campuseats.model.Notification;

import java.sql.SQLException;
import java.util.List;

public class NotificationService {

    private final NotificationDAO notifDAO = new NotificationDAO();

    public void notify(int userId, int orderId, String message) throws SQLException {
        Notification n = new Notification();
        n.setUserId(userId);
        n.setOrderId(orderId);
        n.setMessage(message);
        notifDAO.insert(n);
    }

    public List<Notification> getAll(int userId) throws SQLException {
        return notifDAO.findByUser(userId);
    }

    public int countUnread(int userId) throws SQLException {
        return notifDAO.countUnread(userId);
    }

    public void markRead(int notifId, int userId) throws SQLException {
        notifDAO.markRead(notifId, userId);
    }

    public void markAllRead(int userId) throws SQLException {
        notifDAO.markAllRead(userId);
    }

    public void delete(int notifId, int userId) throws SQLException {
        notifDAO.delete(notifId, userId);
    }

    public void deleteAll(int userId) throws SQLException {
        notifDAO.deleteAll(userId);
    }
}
