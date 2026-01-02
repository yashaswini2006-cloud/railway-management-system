package com.railway.servlet;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/ChangePasswordServlet")
public class ChangePasswordServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    private static final String DB_URL = "jdbc:mysql://localhost:3306/railway_management";
    private static final String DB_USER = "root";
    private static final String DB_PASSWORD = "Yashu@2006";

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Get session
        HttpSession session = request.getSession(false);
        
        // Check if user is logged in
        if (session == null || session.getAttribute("user_id") == null) {
            response.sendRedirect("login.html");
            return;
        }
        
        // Get user ID from session
        int userId = (int) session.getAttribute("user_id");
        
        // Get form parameters
        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");
        
        // Validate inputs
        if (currentPassword == null || currentPassword.trim().isEmpty() ||
            newPassword == null || newPassword.trim().isEmpty() ||
            confirmPassword == null || confirmPassword.trim().isEmpty()) {
            response.sendRedirect("user_profile.jsp?error=missing_fields");
            return;
        }
        
        // Check if new passwords match
        if (!newPassword.equals(confirmPassword)) {
            response.sendRedirect("user_profile.jsp?error=password_mismatch");
            return;
        }
        
        // Check password length
        if (newPassword.length() < 6) {
            response.sendRedirect("user_profile.jsp?error=password_short");
            return;
        }
        
        Connection conn = null;
        PreparedStatement pst = null;
        ResultSet rs = null;
        
        try {
            // Load JDBC driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // Connect to database
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
            
            // First, verify current password
            String checkSql = "SELECT password FROM users WHERE user_id = ?";
            pst = conn.prepareStatement(checkSql);
            pst.setInt(1, userId);
            rs = pst.executeQuery();
            
            if (rs.next()) {
                String storedPassword = rs.getString("password");
                
                // Verify current password
                if (!currentPassword.equals(storedPassword)) {
                    // Current password is wrong
                    response.sendRedirect("user_profile.jsp?error=wrong_password");
                    return;
                }
                
                // Current password is correct, update to new password
                rs.close();
                pst.close();
                
                String updateSql = "UPDATE users SET password = ? WHERE user_id = ?";
                pst = conn.prepareStatement(updateSql);
                pst.setString(1, newPassword);
                pst.setInt(2, userId);
                
                int rowsAffected = pst.executeUpdate();
                
                if (rowsAffected > 0) {
                    // Success - password changed
                    response.sendRedirect("user_profile.jsp?success=password_changed");
                } else {
                    response.sendRedirect("user_profile.jsp?error=update_failed");
                }
            } else {
                // User not found
                response.sendRedirect("user_profile.jsp?error=user_not_found");
            }
            
        } catch (ClassNotFoundException e) {
            System.err.println("MySQL Driver not found!");
            e.printStackTrace();
            response.sendRedirect("user_profile.jsp?error=driver");
        } catch (SQLException e) {
            System.err.println("Database error: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("user_profile.jsp?error=database");
        } catch (Exception e) {
            System.err.println("Error: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("user_profile.jsp?error=unknown");
        } finally {
            // Close resources
            try {
                if (rs != null) rs.close();
                if (pst != null) pst.close();
                if (conn != null) conn.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doPost(request, response);
    }
}