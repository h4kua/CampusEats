package com.campuseats.service;

import com.campuseats.dao.MenuItemDAO;
import com.campuseats.dao.StallDAO;
import com.campuseats.model.MenuItem;
import com.campuseats.model.Stall;
import com.campuseats.pattern.composite.MenuCategoryGroup;
import com.campuseats.pattern.composite.MenuTreeBuilder;
import com.campuseats.pattern.iterator.StallMenuCollection;
import com.campuseats.pattern.strategy.CompositeFilterStrategy;
import com.campuseats.pattern.strategy.HalalFilterStrategy;
import com.campuseats.pattern.strategy.KeywordFilterStrategy;
import com.campuseats.pattern.strategy.MenuFilterStrategy;
import com.campuseats.pattern.strategy.VegetarianFilterStrategy;

import java.sql.SQLException;
import java.util.List;
import java.util.Optional;

/**
 * Service for browsing stalls and menu items.
 *
 * <p>Uses three patterns in this class:
 * <ul>
 *   <li><b>STRATEGY (Pattern 3)</b> — {@link #getMenuByStall} composes filter
 *       strategies at runtime based on user-selected criteria.</li>
 *   <li><b>ITERATOR (Pattern 9)</b> — {@link #getMenuCollection} returns a
 *       {@link StallMenuCollection} that provides typed iterators over
 *       the item list without exposing its internal structure.</li>
 *   <li><b>COMPOSITE (Pattern 10)</b> — {@link #getMenuTree} returns a
 *       {@link MenuCategoryGroup} tree so the view can traverse the menu
 *       as a part-whole hierarchy without conditional instanceof checks.</li>
 * </ul>
 * </p>
 */
public class MenuService {

    private final StallDAO    stallDAO    = new StallDAO();
    private final MenuItemDAO menuItemDAO = new MenuItemDAO();

    public List<Stall> getAllStalls() throws SQLException {
        return stallDAO.findAllActive();
    }

    public Optional<Stall> getStallById(int stallId) throws SQLException {
        return stallDAO.findById(stallId);
    }

    /**
     * Returns menu items for a stall with optional filters.
     * Uses <b>STRATEGY (Pattern 3)</b> to compose filter criteria.
     */
    public List<MenuItem> getMenuByStall(int stallId,
                                          boolean vegOnly,
                                          boolean halalOnly,
                                          String keyword) throws SQLException {
        List<MenuItem> allItems = menuItemDAO.findByStallWithFilters(
                stallId, false, false, null);

        // PATTERN 3: STRATEGY
        CompositeFilterStrategy composite = new CompositeFilterStrategy();
        if (vegOnly)                               composite.add(new VegetarianFilterStrategy());
        if (halalOnly)                             composite.add(new HalalFilterStrategy());
        if (keyword != null && !keyword.isBlank()) composite.add(new KeywordFilterStrategy(keyword));

        return composite.hasStrategies() ? composite.filter(allItems) : allItems;
    }

    /**
     * DESIGN PATTERN 9 — ITERATOR
     *
     * <p>Returns a {@link StallMenuCollection} wrapping the stall's items.
     * Callers use {@code createIterator()} to traverse all items, or
     * {@code createCategoryIterator("Minuman")} to traverse one category —
     * without knowing the underlying list structure.</p>
     *
     * <pre>
     *   StallMenuCollection menu = menuService.getMenuCollection(stallId);
     *   Iterator&lt;MenuItem&gt; drinks = menu.createCategoryIterator("Minuman");
     *   while (drinks.hasNext()) { ... }
     * </pre>
     */
    public StallMenuCollection getMenuCollection(int stallId) throws SQLException {
        List<MenuItem> items = menuItemDAO.findByStallWithFilters(stallId, false, false, null);
        return new StallMenuCollection(items);
    }

    /**
     * DESIGN PATTERN 10 — COMPOSITE
     *
     * <p>Returns a {@link MenuCategoryGroup} tree for the stall.
     * The root node contains one child per category; each category
     * contains {@code MenuLeaf} nodes. Both levels share the same
     * {@code MenuComponent} interface so JSPs can iterate uniformly.</p>
     *
     * <pre>
     *   MenuCategoryGroup tree = menuService.getMenuTree(stallId, stallName);
     *   for (MenuComponent category : tree.getChildren()) {
     *       // category is a MenuCategoryGroup
     *       for (MenuComponent leaf : category.getChildren()) {
     *           // leaf is a MenuLeaf wrapping a MenuItem
     *       }
     *   }
     * </pre>
     */
    public MenuCategoryGroup getMenuTree(int stallId, String stallName) throws SQLException {
        List<MenuItem> items = menuItemDAO.findByStallWithFilters(stallId, false, false, null);
        return MenuTreeBuilder.build(stallName, items);
    }

    /** Applies an ad-hoc list of strategies to a pre-fetched item list. */
    public List<MenuItem> filterItems(List<MenuItem> items,
                                      List<MenuFilterStrategy> strategies) {
        CompositeFilterStrategy composite = new CompositeFilterStrategy();
        strategies.forEach(composite::add);
        return composite.hasStrategies() ? composite.filter(items) : items;
    }
}
