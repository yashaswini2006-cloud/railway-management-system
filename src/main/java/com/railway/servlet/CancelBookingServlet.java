package com.railway.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/CancelBookingServlet")
public class CancelBookingServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    // Database credentials
    private static final String DB_URL = "jdbc:mysql://localhost:3306/railway_management";
    private static final String DB_USER = "root";
    private static final String DB_PASSWORD = "Yashu@2006";  // CHANGE THIS TO YOUR MYSQL PASSWORD!

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Get session
        HttpSession session = request.getSession(false);
        
        // Check if user is logged in
        if (session == null || session.getAttribute("user_id") == null) {
            response.sendRedirect("login.html");
            return;
        }
        
        // Get parameters
        String pnrNumber = request.getParameter("pnr");  // From form hidden input
        Integer userId = (Integer) session.getAttribute("user_id");
        
        // Debug logging
        System.out.println("DEBUG: Attempting to cancel booking");
        System.out.println("DEBUG: PNR = " + pnrNumber);
        System.out.println("DEBUG: User ID = " + userId);
        
        // Validate PNR
        if (pnrNumber == null || pnrNumber.trim().isEmpty()) {
            System.err.println("ERROR: Invalid PNR");
            response.sendRedirect("my_bookings.jsp?error=invalid");
            return;
        }
        
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            // Load JDBC driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // Connect to database
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
            
            // FIXED: Update booking status using correct column names
            String sql = "UPDATE bookings SET status = 'Cancelled' WHERE pnr_number = ? AND user_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, pnrNumber);  // pnr_number is varchar
            pstmt.setInt(2, userId);        // user_id is int
            
            System.out.println("DEBUG: Executing SQL: " + sql);
            System.out.println("DEBUG: With pnr_number = " + pnrNumber + ", user_id = " + userId);
            
            // Execute update
            int rowsAffected = pstmt.executeUpdate();
            
            System.out.println("DEBUG: Rows affected = " + rowsAffected);
            
            if (rowsAffected > 0) {
                // Success - booking cancelled
                System.out.println("SUCCESS: Booking cancelled successfully");
                response.sendRedirect("my_bookings.jsp?success=cancelled");
            } else {
                // No booking found
                System.err.println("ERROR: No booking found with PNR " + pnrNumber + " for user " + userId);
                response.sendRedirect("my_bookings.jsp?error=notfound");
            }
            
        } catch (ClassNotFoundException e) {
            System.err.println("ERROR: MySQL Driver not found!");
            e.printStackTrace();
            response.sendRedirect("my_bookings.jsp?error=driver");
        } catch (Exception e) {
            System.err.println("ERROR: Exception while cancelling booking: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("my_bookings.jsp?error=database");
        } finally {
            // Close resources
            try {
                if (pstmt != null) pstmt.close();
                if (conn != null) conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}

   