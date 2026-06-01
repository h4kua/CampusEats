package com.campuseats.service;

import com.campuseats.dao.UserDAO;
import com.campuseats.model.User;
import org.mindrot.jbcrypt.BCrypt;

import java.sql.SQLException;
import java.util.Optional;

public class AuthService {

    private final UserDAO userDAO = new UserDAO();

    public User login(String email, String password) throws SQLException {
        Optional<User> userOpt = userDAO.findByEmail(email);
        if (userOpt.isEmpty()) {
            return null;
        }
        User user = userOpt.get();
        if (!BCrypt.checkpw(password, user.getPassword())) {
            return null;
        }
        return user;
    }

    public boolean register(String fullName, String email, String password) throws SQLException {
        return registerWithRole(fullName, email, password, "STUDENT");
    }

    public boolean registerWithRole(String fullName, String email, String password, String role)
            throws SQLException {
        if (userDAO.emailExists(email)) return false;
        User user = new User();
        user.setFullName(fullName);
        user.setEmail(email);
        user.setPassword(BCrypt.hashpw(password, BCrypt.gensalt()));
        user.setRole(role);
        userDAO.insert(user);
        return true;
    }
}
