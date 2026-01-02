<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    // Check if user is logged in
    if(session.getAttribute("user_id") == null) {
        response.sendRedirect("login.html");
        return;
    }
    
    String pnrNumber = request.getParameter("pnr");
    
    if(pnrNumber == null) {
        response.sendRedirect("user_dashboard.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Booking Successful - Railway Management</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
        }
        
        .success-container {
            background: white;
            border-radius: 20px;
            padding: 50px;
            max-width: 600px;
            width: 100%;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            text-align: center;
            animation: slideIn 0.5s ease-out;
        }
        
        @keyframes slideIn {
            from {
                opacity: 0;
                transform: translateY(-30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .success-icon {
            width: 100px;
            height: 100px;
            background: linear-gradient(135deg, #48bb78 0%, #38a169 100%);
            border-radius: 50%;
            display: flex;
            justify-content: center;
            align-items: center;
            margin: 0 auto 30px;
            animation: checkmark 0.6s ease-in-out 0.3s both;
        }
        
        @keyframes checkmark {
            0% {
                transform: scale(0);
            }
            50% {
                transform: scale(1.2);
            }
            100% {
                transform: scale(1);
            }
        }
        
        .success-icon::before {
            content: "✓";
            color: white;
            font-size: 60px;
            font-weight: bold;
        }
        
        h1 {
            color: #2d3748;
            font-size: 32px;
            margin-bottom: 15px;
        }
        
        .success-message {
            color: #48bb78;
            font-size: 20px;
            font-weight: 600;
            margin-bottom: 30px;
        }
        
        .booking-details {
            background: #f7fafc;
            border-radius: 15px;
            padding: 30px;
            margin: 30px 0;
            text-align: left;
        }
        
        .detail-row {
            display: flex;
            justify-content: space-between;
            padding: 15px 0;
            border-bottom: 1px solid #e2e8f0;
        }
        
        .detail-row:last-child {
            border-bottom: none;
        }
        
        .detail-label {
            color: #718096;
            font-weight: 600;
        }
        
        .detail-value {
            color: #2d3748;
            font-weight: 700;
        }
        
        .pnr-highlight {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 15px 30px;
            border-radius: 10px;
            font-size: 24px;
            font-weight: 700;
            letter-spacing: 2px;
            margin: 20px 0;
        }
        
        .button-group {
            display: flex;
            gap: 15px;
            margin-top: 30px;
        }
        
        .btn {
            flex: 1;
            padding: 15px 30px;
            border: none;
            border-radius: 10px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            text-decoration: none;
            display: inline-block;
            transition: all 0.3s;
        }
        
        .btn-primary {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        
        .btn-secondary {
            background: #e2e8f0;
            color: #2d3748;
        }
        
        .btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 16px rgba(0, 0, 0, 0.2);
        }
        
        .info-message {
            background: #edf2f7;
            padding: 15px;
            border-radius: 10px;
            color: #4a5568;
            font-size: 14px;
            margin-top: 20px;
        }
    </style>
</head>
<body>
    <div class="success-container">
        <div class="success-icon"></div>
        
        <h1>🎉 Booking Successful!</h1>
        <p class="success-message">Your ticket has been booked successfully</p>
        
        <div class="pnr-highlight">
            PNR: <%= pnrNumber %>
        </div>
        
        <%
            Connection conn = null;
            PreparedStatement pst = null;
            ResultSet rs = null;
            
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                conn = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/railway_management", "root", "Yashu@2006");
                
                // Get booking details
                String sql = "SELECT b.*, t.train_number, t.train_name, " +
                           "t.source_station, t.destination_station " +
                           "FROM bookings b " +
                           "JOIN trains t ON b.train_id = t.train_id " +
                           "WHERE b.pnr_number = ?";
                
                pst = conn.prepareStatement(sql);
                pst.setString(1, pnrNumber);
                rs = pst.executeQuery();
                
                if(rs.next()) {
        %>
        
        <div class="booking-details">
            <div class="detail-row">
                <span class="detail-label">Passenger Name</span>
                <span class="detail-value"><%= rs.getString("passenger_name") %></span>
            </div>
            
            <div class="detail-row">
                <span class="detail-label">Train Number</span>
                <span class="detail-value"><%= rs.getString("train_number") %></span>
            </div>
            
            <div class="detail-row">
                <span class="detail-label">Train Name</span>
                <span class="detail-value"><%= rs.getString("train_name") %></span>
            </div>
            
            <div class="detail-row">
                <span class="detail-label">From</span>
                <span class="detail-value"><%= rs.getString("source_station") %></span>
            </div>
            
            <div class="detail-row">
                <span class="detail-label">To</span>
                <span class="detail-value"><%= rs.getString("destination_station") %></span>
            </div>
            
            <div class="detail-row">
                <span class="detail-label">Journey Date</span>
                <span class="detail-value"><%= rs.getDate("journey_date") %></span>
            </div>
            
            <div class="detail-row">
                <span class="detail-label">Status</span>
                <span class="detail-value" style="color: #48bb78;"><%= rs.getString("status") %></span>
            </div>
            
            <div class="detail-row">
                <span class="detail-label">Total Fare</span>
                <span class="detail-value" style="color: #667eea;">₹<%= String.format("%.2f", rs.getDouble("total_fare")) %></span>
            </div>
        </div>
        
        <%
                }
            } catch(Exception e) {
                out.println("<p style='color:red;'>Error loading booking details: " + e.getMessage() + "</p>");
                e.printStackTrace();
            } finally {
                try {
                    if(rs != null) rs.close();
                    if(pst != null) pst.close();
                    if(conn != null) conn.close();
                } catch(Exception e) {
                    e.printStackTrace();
                }
            }
        %>
        
        <div class="info-message">
            💡 <strong>Note:</strong> Please save your PNR number for future reference. 
            You can view this booking in "My Bookings" section.
        </div>
        
       <!-- REPLACE THE OLD button-group DIV WITH THIS -->
        <div class="button-group" style="display: flex; gap: 15px; flex-wrap: wrap; justify-content: center;">
            <!-- NEW: Download Ticket Button -->
            <a href="ticket_view.jsp?pnr=<%= pnrNumber %>" 
               target="_blank"
               class="btn btn-download" 
               style="flex: 1; min-width: 200px; background: linear-gradient(135deg, #48bb78 0%, #38a169 100%); color: white;">
                📥 Download Ticket
            </a>
            
            <!-- View My Bookings Button -->
            <a href="my_bookings.jsp" 
               class="btn btn-primary" 
               style="flex: 1; min-width: 200px;">
                📋 View My Bookings
            </a>
            
            <!-- Go to Dashboard Button -->
            <a href="user_dashboard.jsp" 
               class="btn btn-secondary" 
               style="flex: 1; min-width: 200px;">
                🏠 Go to Dashboard
            </a>
        </div>
    </div>
</body>
</html>