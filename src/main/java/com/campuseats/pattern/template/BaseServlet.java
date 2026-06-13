package com.campuseats.pattern.template;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

/**
 * ╔══════════════════════════════════════════════════════════════════╗
 * ║  DESIGN PATTERN 6 — TEMPLATE METHOD                              ║
 * ╠══════════════════════════════════════════════════════════════════╣
 * ║  Intent:                                                         ║
 * ║    Define the skeleton of an algorithm in an operation,          ║
 * ║    deferring some steps to subclasses. Template Method lets      ║
 * ║    subclasses redefine certain steps without changing the        ║
 * ║    algorithm's overall structure.                                ║
 * ║                                                                  ║
 * ║  Role in CampusEats:                                             ║
 * ║    Every servlet follows the same skeleton:                      ║
 * ║      1. Validate session attributes                              ║
 * ║      2. Execute domain logic (process GET or POST)               ║
 * ║      3. Handle SQLException uniformly                            ║
 * ║      4. Forward to error page on failure                         ║
 * ║    Subclasses only override processGet() / processPost() —       ║
 * ║    the boilerplate is inherited.                                 ║
 * ╚══════════════════════════════════════════════════════════════════╝
 *
 * <p>Extend this class instead of {@link HttpServlet} to get the common
 * session-validation and error-handling template for free.</p>
 */
public abstract class BaseServlet extends HttpServlet {

    // ── Template methods (doGet / doPost are the template) ──────────────────

    /**
     * Template method for GET requests.
     * Catches {@link SQLException} and forwards to the error view automatically.
     */
    @Override
    protected final void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            processGet(req, resp);
        } catch (SQLException e) {
            handleDatabaseError(req, resp, e);
        }
    }

    /**
     * Template method for POST requests.
     * Catches {@link SQLException} and forwards to the error view automatically.
     */
    @Override
    protected final void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            processPost(req, resp);
        } catch (SQLException e) {
            handleDatabaseError(req, resp, e);
        }
    }

    // ── Hook methods (overridden by concrete subclasses) ─────────────────────

    /**
     * Subclasses override this to handle GET logic.
     * Default implementation returns 405 Method Not Allowed.
     */
    protected void processGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException, SQLException {
        resp.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
    }

    /**
     * Subclasses override this to handle POST logic.
     * Default implementation returns 405 Method Not Allowed.
     */
    protected void processPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException, SQLException {
        resp.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
    }

    // ── Common helper ─────────────────────────────────────────────────────────

    /** Returns the userId stored in the current session (set by LoginFilter). */
    protected int getSessionUserId(HttpServletRequest req) {
        Object uid = req.getSession(false) != null
                   ? req.getSession().getAttribute("userId")
                   : null;
        return uid instanceof Integer ? (Integer) uid : 0;
    }

    /** Returns the user role stored in the current session. */
    protected String getSessionRole(HttpServletRequest req) {
        Object role = req.getSession(false) != null
                    ? req.getSession().getAttribute("role")
                    : null;
        return role instanceof String ? (String) role : "";
    }

    // ── Invariant error handler (not overrideable) ────────────────────────────

    private void handleDatabaseError(HttpServletRequest req,
                                     HttpServletResponse resp,
                                     SQLException e) throws ServletException, IOException {
        System.err.println("[BaseServlet] Database error in " +
                           getClass().getSimpleName() + ": " + e.getMessage());
        req.setAttribute("errorMsg", "A system error occurred. Please try again.");
        req.getRequestDispatcher("/WEB-INF/views/error.jsp").forward(req, resp);
    }
}
