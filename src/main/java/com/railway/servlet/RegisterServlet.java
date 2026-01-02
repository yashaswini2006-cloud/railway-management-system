package com.railway.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import com.railway.util.DBConnection;

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Get form parameters
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirm_password");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        
        // Validate inputs
        if (username == null || username.trim().isEmpty() ||
            password == null || password.trim().isEmpty() ||
            email == null || email.trim().isEmpty()) {
            response.sendRedirect("register.html?error=missing");
            return;
        }
        
        // Check if passwords match
        if (!password.equals(confirmPassword)) {
            response.sendRedirect("register.html?error=password_mismatch");
            return;
        }
        
        Connection conn = null;
        PreparedStatement checkStmt = null;
        PreparedStatement insertStmt = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            
            // Check if username already exists
            String checkSql = "SELECT user_id FROM users WHERE username = ?";
            checkStmt = conn.prepareStatement(checkSql);
            checkStmt.setString(1, username);
            rs = checkStmt.executeQuery();
            
            if (rs.next()) {
                // Username already exists
                response.sendRedirect("register.html?error=failed");
                return;
            }
            
            // Insert new user - WITHOUT full_name column
            String insertSql = "INSERT INTO users (username, password, email, phone, role, created_at) " +
                             "VALUES (?, ?, ?, ?, 'user', NOW())";
            insertStmt = conn.prepareStatement(insertSql);
            insertStmt.setString(1, username);
            insertStmt.setString(2, password);
            insertStmt.setString(3, email);
            insertStmt.setString(4, phone != null ? phone : "");
            
            int rowsInserted = insertStmt.executeUpdate();
            
            if (rowsInserted > 0) {
                // Registration successful
                response.sendRedirect("login.html?success=registered");
            } else {
                // Registration failed
                response.sendRedirect("register.html?error=failed");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("register.html?error=database");
        } finally {
            // Close resources
            try {
                if (rs != null) rs.close();
                if (checkStmt != null) checkStmt.close();
                if (insertStmt != null) insertStmt.close();
                if (conn != null) conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}