package com.eventsphere.util;

import org.junit.jupiter.api.Assumptions;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.ResultSet;
import java.sql.Statement;

import static org.junit.jupiter.api.Assertions.*;

public class DBConnectionTest {

    @Test
    @DisplayName("Verify PostgreSQL JDBC Driver is registered and loaded")
    public void testDriverRegistration() {
        assertTrue(DBConnection.isDriverLoaded(), "PostgreSQL JDBC Driver (com.mysql.cj.jdbc.Driver) must be loaded.");
    }

    @Test
    @DisplayName("Verify database configuration parameters are populated")
    public void testConfigurationParameters() {
        assertNotNull(DBConnection.getJdbcUrl(), "JDBC URL should be resolved.");
        assertTrue(DBConnection.getJdbcUrl().startsWith("jdbc:postgresql://"), "JDBC URL should target PostgreSQL protocol.");
        assertNotNull(DBConnection.getJdbcUsername(), "JDBC Username should be resolved.");
    }

    @Test
    @DisplayName("Verify live database connectivity and try-with-resources resource management")
    public void testDatabaseConnectivityIfAvailable() {
        boolean isConnected = DBConnection.testConnection();

        // If local database is active, thoroughly verify queries and metadata via try-with-resources
        if (isConnected) {
            try (Connection conn = DBConnection.getConnection();
                 Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery("SELECT 1")) {

                assertNotNull(conn, "Connection must not be null.");
                assertFalse(conn.isClosed(), "Connection must be open.");
                assertTrue(rs.next(), "Test query 'SELECT 1' must yield a result.");
                assertEquals(1, rs.getInt(1), "Result of 'SELECT 1' must equal 1.");

                DatabaseMetaData meta = conn.getMetaData();
                assertNotNull(meta.getDatabaseProductName(), "Database product name must be present.");
                System.out.println("Live DB Test Passed: Connected to " + meta.getDatabaseProductName() + " " + meta.getDatabaseProductVersion());
            } catch (Exception e) {
                fail("Live database test failed: " + e.getMessage());
            }
        } else {
            System.out.println("Notice: Local PostgreSQL server is not currently reachable with test credentials. Skipping live ping assertion.");
            Assumptions.assumeTrue(isConnected, "Local PostgreSQL server is offline; skipping live execution.");
        }
    }
}
