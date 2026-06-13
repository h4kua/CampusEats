package com.campuseats.config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * ╔══════════════════════════════════════════════════════════════════╗
 * ║  DESIGN PATTERN 1 — SINGLETON                                    ║
 * ╠══════════════════════════════════════════════════════════════════╣
 * ║  Intent:                                                         ║
 * ║    Ensure DBUtil has only ONE instance for the entire JVM and    ║
 * ║    provide a global point of access to it.                       ║
 * ║                                                                  ║
 * ║  Implementation: Bill Pugh Initialization-on-Demand Holder       ║
 * ║    - Thread-safe without synchronization overhead                ║
 * ║    - Lazy-initialized (created only when first requested)        ║
 * ║                                                                  ║
 * ║  Participants:                                                    ║
 * ║    - DBUtil          → Singleton class                           ║
 * ║    - SingletonHolder → Inner class that holds the sole instance  ║
 * ╚══════════════════════════════════════════════════════════════════╝
 */
public class DBUtil {

    private static final String URL =
        "jdbc:mysql://localhost:3306/campuseats" +
        "?useSSL=false&serverTimezone=Asia/Shanghai" +
        "&allowPublicKeyRetrieval=true&characterEncoding=UTF-8";
    private static final String USER     = "root";
    private static final String PASSWORD = "1234";

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("MySQL JDBC Driver not found", e);
        }
    }

    // ── Singleton infrastructure ─────────────────────────────────────────────

    /**
     * Private constructor — prevents any external code from calling {@code new DBUtil()}.
     * This is the cornerstone of the Singleton pattern.
     */
    private DBUtil() {}

    /**
     * Inner static class loaded by the JVM only when {@link #getInstance()} is first
     * called. The JVM guarantees class loading is atomic, so no explicit locking needed.
     */
    private static final class SingletonHolder {
        private static final DBUtil INSTANCE = new DBUtil();
    }

    /**
     * Returns the one-and-only DBUtil instance.
     * Usage: {@code DBUtil.getInstance().openConnection()}
     */
    public static DBUtil getInstance() {
        return SingletonHolder.INSTANCE;
    }

    // ── Connection factory ───────────────────────────────────────────────────

    /**
     * Opens and returns a new JDBC {@link Connection}.
     * Callers are responsible for closing the connection (use try-with-resources).
     *
     * <p>Called via the singleton: {@code DBUtil.getInstance().openConnection()}</p>
     */
    public Connection openConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    /**
     * Static convenience wrapper — delegates to the singleton instance.
     * Kept for backward compatibility with existing DAO code.
     *
     * <p>Internally calls {@code getInstance().openConnection()}, so the
     * Singleton guarantee is still upheld.</p>
     */
    public static Connection getConnection() throws SQLException {
        return SingletonHolder.INSTANCE.openConnection();
    }
}
