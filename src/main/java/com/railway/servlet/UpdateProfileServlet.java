package com.railway.servlet;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/UpdateProfileServlet")
public class UpdateProfileServlet extends HttpServlet {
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
        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String dateOfBirth = request.getParameter("dateOfBirth");
        String gender = request.getParameter("gender");
        String address = request.getParameter("address");
        
        // Validate required fields
        if (fullName == null || fullName.trim().isEmpty() || 
            email == null || email.trim().isEmpty()) {
            response.sendRedirect("user_profile.jsp?error=missing_fields");
            return;
        }
        
        Connection conn = null;
        PreparedStatement pst = null;
        
        try {
            // Load JDBC driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // Connect to database
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
            
            // Update user profile
            String sql = "UPDATE users SET full_name = ?, email = ?, phone = ?, " +
                        "date_of_birth = ?, gender = ?, address = ? WHERE user_id = ?";
            
            pst = conn.prepareStatement(sql);
            pst.setString(1, fullName);
            pst.setString(2, email);
            pst.setString(3, phone);
            
            // Handle date of birth (can be null)
            if (dateOfBirth != null && !dateOfBirth.trim().isEmpty()) {
                pst.setDate(4, Date.valueOf(dateOfBirth));
            } else {
                pst.setNull(4, Types.DATE);
            }
            
            pst.setString(5, gender);
            pst.setString(6, address);
            pst.setInt(7, userId);
            
            int rowsAffected = pst.executeUpdate();
            
            if (rowsAffected > 0) {
                // Success - profile updated
                response.sendRedirect("user_profile.jsp?success=updated");
            } else {
                // No rows updated
                response.sendRedirect("user_profile.jsp?error=update_failed");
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