package com.campuseats.service;

import com.campuseats.dao.MenuItemDAO;
import com.campuseats.dao.StallDAO;
import com.campuseats.model.MenuItem;
import com.campuseats.model.Stall;

import java.sql.SQLException;
import java.util.List;
import java.util.Optional;

public class MenuService {

    private final StallDAO stallDAO = new StallDAO();
    private final MenuItemDAO menuItemDAO = new MenuItemDAO();

    public List<Stall> getAllStalls() throws SQLException {
        return stallDAO.findAllActive();
    }

    public Optional<Stall> getStallById(int stallId) throws SQLException {
        return stallDAO.findById(stallId);
    }

    public List<MenuItem> getMenuByStall(int stallId,
                                          boolean vegOnly,
                                          boolean halalOnly,
                                          String keyword) throws SQLException {
        return menuItemDAO.findByStallWithFilters(stallId, vegOnly, halalOnly, keyword);
    }
}
