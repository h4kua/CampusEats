package com.campuseats.servlet.student;

import com.campuseats.model.MenuItem;
import com.campuseats.model.Stall;
import com.campuseats.pattern.composite.MenuCategoryGroup;
import com.campuseats.pattern.decorator.MenuItemDisplay;
import com.campuseats.pattern.decorator.MenuItemDisplayFactory;
import com.campuseats.pattern.iterator.StallMenuCollection;
import com.campuseats.service.MenuService;
import com.campuseats.service.OrderService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

/**
 * Handles menu browsing for students.
 *
 * <p>Demonstrates four design patterns in a single servlet:</p>
 * <ul>
 *   <li><b>STRATEGY  (Pattern 3)</b>  — {@code menuService.getMenuByStall()} composes filter strategies.</li>
 *   <li><b>DECORATOR (Pattern 5)</b>  — each MenuItem is wrapped with dietary-badge decorators.</li>
 *   <li><b>ITERATOR  (Pattern 9)</b>  — {@link StallMenuCollection} provides typed category iterators.</li>
 *   <li><b>COMPOSITE (Pattern 10)</b> — {@link MenuCategoryGroup} tree structures the menu hierarchically.</li>
 * </ul>
 */
@WebServlet("/student/menu")
public class StudentMenuServlet extends HttpServlet {

    private final MenuService  menuService  = new MenuService();
    private final OrderService orderService = new OrderService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String stallIdParam = req.getParameter("stallId");
        try {
            if (stallIdParam == null || stallIdParam.isBlank()) {
                showStallList(req, resp);
            } else {
                showStallMenu(req, resp, stallIdParam);
            }
        } catch (SQLException e) {
            req.setAttribute("error", "A system error occurred. Please try again later.");
            req.getRequestDispatcher("/WEB-INF/views/student/stalls.jsp").forward(req, resp);
        }
    }

    private void showStallList(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, ServletException, IOException {
        List<Stall> stalls = menuService.getAllStalls();
        req.setAttribute("stalls", stalls);

        int userId = (int) req.getSession().getAttribute("userId");
        try {
            req.setAttribute("activeOrders", orderService.getActiveOrders(userId));
        } catch (SQLException ignored) {
            // non-critical — stall list still renders without active orders
        }
        req.getRequestDispatcher("/WEB-INF/views/student/stalls.jsp").forward(req, resp);
    }

    private void showStallMenu(HttpServletRequest req, HttpServletResponse resp,
                                String stallIdParam)
            throws SQLException, ServletException, IOException {
        int stallId;
        try {
            stallId = Integer.parseInt(stallIdParam);
        } catch (NumberFormatException e) {
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid stall ID.");
            return;
        }

        Optional<Stall> stallOpt = menuService.getStallById(stallId);
        if (stallOpt.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Stall not found.");
            return;
        }
        Stall stall = stallOpt.get();

        boolean vegOnly   = "1".equals(req.getParameter("veg"));
        boolean halalOnly = "1".equals(req.getParameter("halal"));
        String  q         = req.getParameter("q");

        // PATTERN 3: STRATEGY — filter strategies composed inside getMenuByStall()
        List<MenuItem> items = menuService.getMenuByStall(stallId, vegOnly, halalOnly, q);

        // PATTERN 5: DECORATOR — wrap each MenuItem with dietary-badge decorators
        Map<Integer, MenuItemDisplay> decoratedItems = new LinkedHashMap<>();
        for (MenuItem item : items) {
            decoratedItems.put(item.getItemId(), MenuItemDisplayFactory.build(item));
        }

        // PATTERN 9: ITERATOR — build a collection and iterate by category for category tabs
        StallMenuCollection menuCollection = menuService.getMenuCollection(stallId);
        List<String> categories = menuCollection.getCategories();

        // Example: count items per category using category iterator
        Map<String, Integer> categoryCount = new LinkedHashMap<>();
        for (String cat : categories) {
            int count = 0;
            Iterator<MenuItem> it = menuCollection.createCategoryIterator(cat);
            while (it.hasNext()) { it.next(); count++; }
            categoryCount.put(cat, count);
        }

        // PATTERN 10: COMPOSITE — build menu tree for hierarchical rendering
        MenuCategoryGroup menuTree = menuService.getMenuTree(stallId, stall.getName());

        req.setAttribute("stall",          stall);
        req.setAttribute("items",          items);
        req.setAttribute("decoratedItems", decoratedItems);   // PATTERN 5
        req.setAttribute("categories",     categories);        // PATTERN 9
        req.setAttribute("categoryCount",  categoryCount);     // PATTERN 9
        req.setAttribute("menuTree",       menuTree);          // PATTERN 10
        req.setAttribute("vegOnly",        vegOnly);
        req.setAttribute("halalOnly",      halalOnly);
        req.setAttribute("q",              q != null ? q : "");
        req.getRequestDispatcher("/WEB-INF/views/student/stall-menu.jsp").forward(req, resp);
    }
}
