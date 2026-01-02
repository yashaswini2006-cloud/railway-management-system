package com.railway.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Random;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/BookTicketServlet")
public class BookTicketServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    // Database credentials
    private static final String DB_URL = "jdbc:mysql://localhost:3306/railway_management";
    private static final String DB_USER = "root";
    private static final String DB_PASSWORD = "Yashu@2006"; // CHANGE THIS TO YOUR PASSWORD
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        
        // Check if user is logged in
        if(session == null || session.getAttribute("user_id") == null) {
            response.sendRedirect("login.html");
            return;
        }
        
        int userId = (int) session.getAttribute("user_id");
        
        // Get form parameters
        String trainIdStr = request.getParameter("train_id");
        String journeyDate = request.getParameter("journey_date");
        String passengerName = request.getParameter("passenger_name");
        String passengerAgeStr = request.getParameter("passenger_age");
        String passengerGender = request.getParameter("passenger_gender");
        String fareStr = request.getParameter("fare");
        
        Connection conn = null;
        PreparedStatement pst = null;
        ResultSet rs = null;
        
        try {
            int trainId = Integer.parseInt(trainIdStr);
            int passengerAge = Integer.parseInt(passengerAgeStr);
            double totalFare = Double.parseDouble(fareStr);
            
            // Generate unique PNR number
            String pnrNumber = generatePNR();
            
            // Connect to database
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
            
            // Check if seats are available
            String checkSql = "SELECT available_seats FROM trains WHERE train_id = ?";
            pst = conn.prepareStatement(checkSql);
            pst.setInt(1, trainId);
            rs = pst.executeQuery();
            
            if(rs.next()) {
                int availableSeats = rs.getInt("available_seats");
                
                if(availableSeats <= 0) {
                    response.sendRedirect("book_ticket.jsp?train_id=" + trainId + 
                                        "&journey_date=" + journeyDate + "&error=no_seats");
                    return;
                }
            }
            rs.close();
            pst.close();
            
            // Insert booking
            String insertSql = "INSERT INTO bookings (pnr_number, user_id, train_id, " +
                             "passenger_name, passenger_age, passenger_gender, " +
                             "booking_date, journey_date, status, total_fare) " +
                             "VALUES (?, ?, ?, ?, ?, ?, CURDATE(), ?, 'Confirmed', ?)";
            
            pst = conn.prepareStatement(insertSql);
            pst.setString(1, pnrNumber);
            pst.setInt(2, userId);
            pst.setInt(3, trainId);
            pst.setString(4, passengerName);
            pst.setInt(5, passengerAge);
            pst.setString(6, passengerGender);
            pst.setString(7, journeyDate);
            pst.setDouble(8, totalFare);
            
            int rowsInserted = pst.executeUpdate();
            
            if(rowsInserted > 0) {
                // Update available seats
                String updateSql = "UPDATE trains SET available_seats = available_seats - 1 " +
                                 "WHERE train_id = ?";
                pst.close();
                pst = conn.prepareStatement(updateSql);
                pst.setInt(1, trainId);
                pst.executeUpdate();
                
                // Redirect to success page
                response.sendRedirect("booking_success.jsp?pnr=" + pnrNumber);
            } else {
                response.sendRedirect("book_ticket.jsp?train_id=" + trainId + 
                                    "&journey_date=" + journeyDate + "&error=booking_failed");
            }
            
        } catch(Exception e) {
            e.printStackTrace();
            response.sendRedirect("book_ticket.jsp?error=exception");
        } finally {
            try {
                if(rs != null) rs.close();
                if(pst != null) pst.close();
                if(conn != null) conn.close();
            } catch(Exception e) {
                e.printStackTrace();
            }
        }
    }
    
    // Generate unique PNR number
    private String generatePNR() {
        Random random = new Random();
        StringBuilder pnr = new StringBuilder("PNR");
        
        for(int i = 0; i < 6; i++) {
            pnr.append(random.nextInt(10));
        }
        
        return pnr.toString();
    }
}