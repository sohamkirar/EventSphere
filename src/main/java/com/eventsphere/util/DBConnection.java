package com.eventsphere.util;

import com.eventsphere.exception.DatabaseException;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.Properties;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * Centralized JDBC database connectivity provider for EventSphere.
 * <p>
 * Configuration resolution follows a prioritized hierarchy:
 * <ol>
 *   <li>System Environment Variables ({@code DB_URL}, {@code DB_USERNAME}, {@code DB_PASSWORD} or {@code EVENTSPHERE_*})</li>
 *   <li>JVM System Properties ({@code -Ddb.url}, {@code -Ddb.username}, {@code -Ddb.password})</li>
 *   <li>Classpath Configuration File ({@code db.properties})</li>
 * </ol>
 * Passwords and sensitive credentials are never hard-coded in Java source code.
 */
public final class DBConnection {

    private static final Logger LOGGER = Logger.getLogger(DBConnection.class.getName());
    private static final String CONFIG_FILE = "db.properties";
    private static final String DRIVER_CLASS = "com.mysql.cj.jdbc.Driver";

    private static String jdbcUrl;
    private static String jdbcUsername;
    private static String jdbcPassword;
    private static boolean driverLoaded = false;

    static {
        loadConfiguration();
        loadDriver();
    }

    private DBConnection() {
        throw new AssertionError("DBConnection is a utility class and cannot be instantiated.");
    }

    /**
     * Loads and resolves database connection settings according to configuration priority.
     */
    public static synchronized void loadConfiguration() {
        Properties fileProps = new Properties();

        // 1. Load from classpath db.properties
        try (InputStream stream = DBConnection.class.getClassLoader().getResourceAsStream(CONFIG_FILE)) {
            if (stream != null) {
                fileProps.load(stream);
                LOGGER.fine("DBConnection: Loaded properties from " + CONFIG_FILE);
            } else {
                LOGGER.info("DBConnection: " + CONFIG_FILE + " not found on classpath. Will rely on Environment / System properties.");
            }
        } catch (IOException e) {
            LOGGER.log(Level.WARNING, "DBConnection: Unable to read " + CONFIG_FILE, e);
        }

        // 2. Resolve URL
        String envUrl = System.getenv("DB_URL");
        if (envUrl == null) envUrl = System.getenv("EVENTSPHERE_DB_URL");
        String sysUrl = System.getProperty("db.url");
        jdbcUrl = sysUrl != null ? sysUrl : (envUrl != null ? envUrl : fileProps.getProperty("db.url"));

        // Default URL if none provided
        if (jdbcUrl == null || jdbcUrl.trim().isEmpty()) {
            jdbcUrl = "jdbc:mysql://localhost:3306/eventsphere_db";
        }

        // 3. Resolve Username
        String envUser = System.getenv("DB_USERNAME");
        if (envUser == null) envUser = System.getenv("EVENTSPHERE_DB_USERNAME");
        String sysUser = System.getProperty("db.username");
        jdbcUsername = sysUser != null ? sysUser : (envUser != null ? envUser : fileProps.getProperty("db.username", "root"));

        // 4. Resolve Password
        String envPass = System.getenv("DB_PASSWORD");
        if (envPass == null) envPass = System.getenv("EVENTSPHERE_DB_PASSWORD");
        String sysPass = System.getProperty("db.password");
        jdbcPassword = sysPass != null ? sysPass : (envPass != null ? envPass : fileProps.getProperty("db.password"));

        // Warning if default placeholder remains
        if ("YOUR_LOCAL_PASSWORD".equals(jdbcPassword)) {
            LOGGER.warning("DBConnection: 'YOUR_LOCAL_PASSWORD' detected. Update db.properties or set DB_PASSWORD environment variable.");
        }
    }

    /**
     * Loads and registers the MySQL Connector/J driver.
     */
    private static void loadDriver() {
        try {
            Class.forName(DRIVER_CLASS);
            driverLoaded = true;
            LOGGER.fine("DBConnection: MySQL Connector/J driver loaded successfully.");
        } catch (ClassNotFoundException e) {
            LOGGER.log(Level.SEVERE, "DBConnection: MySQL JDBC Driver (" + DRIVER_CLASS + ") not found in classpath.", e);
        }
    }

    /**
     * Establishes and returns an active JDBC {@link Connection}.
     *
     * @return active database connection
     * @throws DatabaseException if connection cannot be established
     */
    public static Connection getConnection() {
        if (!driverLoaded) {
            loadDriver();
            if (!driverLoaded) {
                throw new DatabaseException("MySQL JDBC Driver could not be loaded. Ensure mysql-connector-j is in classpath.");
            }
        }

        Properties connectionProps = new Properties();
        if (jdbcUsername != null) connectionProps.put("user", jdbcUsername);
        if (jdbcPassword != null && !"YOUR_LOCAL_PASSWORD".equals(jdbcPassword)) {
            connectionProps.put("password", jdbcPassword);
        } else if (jdbcPassword != null) {
            connectionProps.put("password", jdbcPassword);
        }

        // Recommended MySQL Connector/J connection properties
        connectionProps.put("allowPublicKeyRetrieval", "true");
        connectionProps.put("useSSL", "false");
        connectionProps.put("serverTimezone", "UTC");
        connectionProps.put("characterEncoding", "UTF-8");

        try {
            return DriverManager.getConnection(jdbcUrl, connectionProps);
        } catch (SQLException e) {
            LOGGER.log(Level.SEVERE, "DBConnection: Connection failure to " + jdbcUrl + " (User: " + jdbcUsername + ")", e);
            throw new DatabaseException("Database connection failure: " + e.getMessage(), e);
        }
    }

    /**
     * Executes a lightweight ping query ("SELECT 1") to verify database connectivity.
     *
     * @return true if database responds successfully, false otherwise
     */
    public static boolean testConnection() {
        try (Connection conn = getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery("SELECT 1")) {
            return rs.next();
        } catch (Exception e) {
            LOGGER.log(Level.FINE, "DBConnection: Ping test failed: " + e.getMessage());
            return false;
        }
    }

    /**
     * Safely closes an AutoCloseable resource (Connection, Statement, ResultSet) without throwing checked exceptions.
     *
     * @param closeable resource to close
     */
    public static void closeQuietly(AutoCloseable closeable) {
        if (closeable != null) {
            try {
                closeable.close();
            } catch (Exception e) {
                LOGGER.log(Level.FINE, "DBConnection: Error closing resource quietly", e);
            }
        }
    }

    /**
     * Safely closes multiple AutoCloseable resources in sequential order.
     *
     * @param closeables resources to close
     */
    public static void closeQuietly(AutoCloseable... closeables) {
        if (closeables != null) {
            for (AutoCloseable c : closeables) {
                closeQuietly(c);
            }
        }
    }

    public static String getJdbcUrl() {
        return jdbcUrl;
    }

    public static String getJdbcUsername() {
        return jdbcUsername;
    }

    public static boolean isDriverLoaded() {
        return driverLoaded;
    }

    /**
     * Diagnostic entry point to test database connectivity directly from the terminal or IDE.
     *
     * @param args command-line arguments
     */
    public static void main(String[] args) {
        System.out.println("==================================================");
        System.out.println("  EventSphere - Database Connectivity Diagnostic  ");
        System.out.println("==================================================");
        System.out.println("JDBC Driver Loaded : " + isDriverLoaded());
        System.out.println("Configured URL     : " + getJdbcUrl());
        System.out.println("Configured User    : " + getJdbcUsername());
        System.out.println("Password Provided  : " + (jdbcPassword != null && !jdbcPassword.isEmpty() && !"YOUR_LOCAL_PASSWORD".equals(jdbcPassword)));
        System.out.println("--------------------------------------------------");

        try (Connection conn = getConnection()) {
            DatabaseMetaData meta = conn.getMetaData();
            System.out.println("STATUS: Connection Successful! [OK]");
            System.out.println("RDBMS Product : " + meta.getDatabaseProductName() + " " + meta.getDatabaseProductVersion());
            System.out.println("Driver Version: " + meta.getDriverName() + " " + meta.getDriverVersion());
            System.out.println("Catalog / DB  : " + conn.getCatalog());

            // Execute test query SELECT 1
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery("SELECT 1")) {
                if (rs.next()) {
                    System.out.println("SQL Query Test: SELECT 1 => " + rs.getInt(1) + " [PASSED]");
                }
            }

            // List available tables
            try (ResultSet tables = meta.getTables(conn.getCatalog(), null, "%", new String[]{"TABLE"})) {
                System.out.println("Tables found in database:");
                int count = 0;
                while (tables.next()) {
                    count++;
                    System.out.println("  - " + tables.getString("TABLE_NAME"));
                }
                System.out.println("Total tables: " + count);
            }
        } catch (Exception e) {
            System.err.println("STATUS: Connection Failed! [ERROR]");
            System.err.println("Message: " + e.getMessage());
            System.err.println("Hint: Verify that MySQL is running and your credentials in src/main/resources/db.properties are correct.");
        }
        System.out.println("==================================================");
    }
}
