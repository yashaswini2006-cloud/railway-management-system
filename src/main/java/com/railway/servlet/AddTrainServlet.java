package com.railway.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import com.railway.util.DBConnection;

//@WebServlet("/AddTrainServlet")
public class AddTrainServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect("login.html");
            return;
        }
        
        String role = (String) session.getAttribute("role");
        if (!"admin".equals(role)) {
            response.sendRedirect("login.html");
            return;
        }
        
        String trainNumber = request.getParameter("trainNumber");
        String trainName = request.getParameter("trainName");
        String sourceStation = request.getParameter("sourceStation");
        String destinationStation = request.getParameter("destinationStation");
        String departureTime = request.getParameter("departureTime");
        String arrivalTime = request.getParameter("arrivalTime");
        String fareStr = request.getParameter("fare");
        String totalSeatsStr = request.getParameter("totalSeats");
        String status = request.getParameter("status");
        
        try {
            double fare = Double.parseDouble(fareStr);
            int totalSeats = Integer.parseInt(totalSeatsStr);
            
            Connection conn = DBConnection.getConnection();
            
            String checkQuery = "SELECT train_number FROM trains WHERE train_number = ?";
            PreparedStatement checkStmt = conn.prepareStatement(checkQuery);
            checkStmt.setString(1, trainNumber);
            ResultSet rs = checkStmt.executeQuery();
            
            if (rs.next()) {
                response.sendRedirect("add_train.jsp?error=duplicate");
                rs.close();
                checkStmt.close();
                return;
            }
            rs.close();
            checkStmt.close();
            
            String insertQuery = "INSERT INTO trains (train_number, train_name, source_station, " +
                               "destination_station, departure_time, arrival_time, fare, " +
                               "total_seats, available_seats, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
            
            PreparedStatement pstmt = conn.prepareStatement(insertQuery);
            pstmt.setString(1, trainNumber);
            pstmt.setString(2, trainName);
            pstmt.setString(3, sourceStation);
            pstmt.setString(4, destinationStation);
            pstmt.setString(5, departureTime);
            pstmt.setString(6, arrivalTime);
            pstmt.setDouble(7, fare);
            pstmt.setInt(8, totalSeats);
            pstmt.setInt(9, totalSeats);
            pstmt.setString(10, status);
            
            int result = pstmt.executeUpdate();
            
            pstmt.close();
            
            if (result > 0) {
                response.sendRedirect("add_train.jsp?success=true");
            } else {
                response.sendRedirect("add_train.jsp?error=failed");
            }
            
        } catch (SQLException | NumberFormatException e) {
            e.printStackTrace();
            response.sendRedirect("add_train.jsp?error=exception");
        }
    }
}