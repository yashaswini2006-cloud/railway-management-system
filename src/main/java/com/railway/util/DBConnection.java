package com.railway.util;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnection {
    // Database details
    private static final String URL ="jdbc:mysql://localhost:3306/railway_management";
    private static final String USER = "root";
    private static final String PASSWORD = "Yashu@2006";  // CHANGE THIS to YOUR MySQL password!
    
    // Method to connect to database
    public static Connection getConnection() {
        Connection conn = null;
        try {
            // Load MySQL driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // Create connection
            conn = DriverManager.getConnection(URL, USER, PASSWORD);
            System.out.println("Database connected!");
        } catch (Exception e) {
            System.out.println("Connection failed!");
            e.printStackTrace();
        }
        return conn;
    }
    
    // Test the connection
    public static void main(String[] args) {
        Connection conn = getConnection();
        if (conn != null) {
            System.out.println("SUCCESS! Database is connected.");
        } else {
            System.out.println("FAILED! Check your password and database name.");
        }
    }
}