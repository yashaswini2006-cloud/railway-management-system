<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
    if(session.getAttribute("user_id") == null) {
        response.sendRedirect("login.html");
        return;
    }

    int userId = (int) session.getAttribute("user_id");
    String pnrParam = request.getParameter("pnr");
    
    if(pnrParam == null || pnrParam.isEmpty()) {
        response.sendRedirect("my_bookings.jsp");
        return;
    }
    
    int bookingId = 0;
    try {
        bookingId = Integer.parseInt(pnrParam);
    } catch(NumberFormatException e) {
        response.sendRedirect("my_bookings.jsp");
        return;
    }

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    String pnrNumber = "";
    String passengerName = "";
    String passengerAge = "";
    String passengerGender = "";
    String trainNumber = "";
    String trainName = "";
    String sourceStation = "";
    String destinationStation = "";
    String journeyDate = "";
    String bookingDate = "";
    String status = "";
    String totalFare = "";
    boolean ticketFound = false;
    String errorMessage = "";
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/railway_management", "root", "Yashu@2006");
        
        String sql = "SELECT b.booking_id, b.pnr_number, b.user_id, b.train_id, " +
                     "b.passenger_name, b.passenger_age, b.passenger_gender, " +
                     "b.booking_date, b.journey_date, b.status, b.total_fare, " +
                     "t.train_number, t.train_name, t.source_station, t.destination_station " +
                     "FROM bookings b " +
                     "JOIN trains t ON b.train_id = t.train_id " +
                     "WHERE b.booking_id = ? AND b.user_id = ?";
        
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, bookingId);
        pstmt.setInt(2, userId);
        rs = pstmt.executeQuery();
        
        if(rs.next()) {
            ticketFound = true;
            pnrNumber = rs.getString("pnr_number");
            passengerName = rs.getString("passenger_name");
            passengerAge = rs.getString("passenger_age");
            passengerGender = rs.getString("passenger_gender");
            trainNumber = rs.getString("train_number");
            trainName = rs.getString("train_name");
            sourceStation = rs.getString("source_station");
            destinationStation = rs.getString("destination_station");
            journeyDate = rs.getString("journey_date");
            bookingDate = rs.getString("booking_date");
            status = rs.getString("status");
            totalFare = rs.getString("total_fare");
        }
    } catch(Exception e) {
        errorMessage = e.getMessage();
    } finally {
        try { if(rs != null) rs.close(); } catch(Exception e) {}
        try { if(pstmt != null) pstmt.close(); } catch(Exception e) {}
        try { if(conn != null) conn.close(); } catch(Exception e) {}
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= ticketFound ? "Railway Ticket - " + pnrNumber : "Error" %></title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 20px;
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
        }
        .ticket-container {
            max-width: 850px;
            width: 100%;
            background: white;
            border-radius: 15px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            overflow: hidden;
        }
        .ticket-header {
            background: linear-gradient(135deg, #1e3c72 0%, #2a5298 100%);
            color: white;
            padding: 30px;
            text-align: center;
        }
        .ticket-header h1 {
            font-size: 32px;
            margin-bottom: 10px;
        }
        .ticket-header .pnr {
            font-size: 24px;
            font-weight: bold;
            background: rgba(255,255,255,0.2);
            display: inline-block;
            padding: 10px 30px;
            border-radius: 25px;
            margin-top: 10px;
        }
        .ticket-body {
            padding: 40px;
        }
        .journey-info {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 40px;
            padding: 30px;
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            border-radius: 10px;
            color: white;
        }
        .station {
            text-align: center;
            flex: 1;
        }
        .station-name {
            font-size: 24px;
            font-weight: bold;
            margin-bottom: 5px;
        }
        .station-label {
            font-size: 14px;
            opacity: 0.9;
        }
        .arrow {
            font-size: 40px;
            margin: 0 20px;
        }
        .details-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 25px;
            margin-bottom: 30px;
        }
        .detail-item {
            padding: 20px;
            background: #f8f9fa;
            border-radius: 10px;
            border-left: 4px solid #667eea;
        }
        .detail-label {
            font-size: 12px;
            color: #6c757d;
            text-transform: uppercase;
            letter-spacing: 1px;
            margin-bottom: 8px;
        }
        .detail-value {
            font-size: 18px;
            font-weight: bold;
            color: #2c3e50;
        }
        .status-badge {
            display: inline-block;
            padding: 8px 20px;
            border-radius: 20px;
            font-weight: bold;
            text-transform: uppercase;
            font-size: 14px;
        }
        .status-confirmed {
            background: #d4edda;
            color: #155724;
        }
        .status-pending {
            background: #fff3cd;
            color: #856404;
        }
        .status-cancelled {
            background: #f8d7da;
            color: #721c24;
        }
        .ticket-footer {
            background: #f8f9fa;
            padding: 30px;
            text-align: center;
            border-top: 2px dashed #dee2e6;
        }
        .print-btn {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            padding: 15px 40px;
            font-size: 16px;
            border-radius: 25px;
            cursor: pointer;
            margin: 10px;
            transition: transform 0.3s;
        }
        .print-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(0,0,0,0.2);
        }
        .back-btn {
            background: #6c757d;
            color: white;
            text-decoration: none;
            padding: 15px 40px;
            font-size: 16px;
            border-radius: 25px;
            display: inline-block;
            margin: 10px;
            transition: transform 0.3s;
        }
        .back-btn:hover {
            transform: translateY(-2px);
            background: #5a6268;
        }
        .error-container {
            padding: 40px;
            text-align: center;
        }
        .error-container h1 {
            color: #e74c3c;
            margin-bottom: 20px;
        }
        .error-details {
            background: #f8f9fa;
            padding: 15px;
            border-radius: 8px;
            margin: 20px 0;
            font-family: monospace;
            text-align: left;
        }
        @media print {
            body {
                background: white;
                padding: 0;
            }
            .print-btn, .back-btn {
                display: none;
            }
        }
        @media (max-width: 768px) {
            .details-grid {
                grid-template-columns: 1fr;
            }
            .journey-info {
                flex-direction: column;
            }
            .arrow {
                transform: rotate(90deg);
                margin: 20px 0;
            }
        }
    </style>
</head>
<body>
    <div class="ticket-container">
        <% if(!ticketFound || !errorMessage.isEmpty()) { %>
            <div class="ticket-header">
                <h1>❌ Error</h1>
            </div>
            <div class="error-container">
                <h1><%= !errorMessage.isEmpty() ? "Error Loading Ticket" : "Ticket Not Found" %></h1>
                <% if(!errorMessage.isEmpty()) { %>
                    <p><strong>Error Message:</strong></p>
                    <div class="error-details"><%= errorMessage %></div>
                <% } else { %>
                    <p>The requested ticket could not be found or you don't have permission to view it.</p>
                <% } %>
                <a href="my_bookings.jsp" class="back-btn">← Back to My Bookings</a>
            </div>
        <% } else { %>
            <div class="ticket-header">
                <h1>🚆 Railway E-Ticket</h1>
                <div class="pnr">PNR: <%= pnrNumber %></div>
            </div>
            <div class="ticket-body">
                <div class="journey-info">
                    <div class="station">
                        <div class="station-name"><%= sourceStation %></div>
                        <div class="station-label">FROM</div>
                    </div>
                    <div class="arrow">→</div>
                    <div class="station">
                        <div class="station-name"><%= destinationStation %></div>
                        <div class="station-label">TO</div>
                    </div>
                </div>
                <div class="details-grid">
                    <div class="detail-item">
                        <div class="detail-label">Passenger Name</div>
                        <div class="detail-value"><%= passengerName %></div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Age</div>
                        <div class="detail-value"><%= passengerAge %> years</div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Gender</div>
                        <div class="detail-value"><%= passengerGender %></div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Train Number</div>
                        <div class="detail-value"><%= trainNumber %></div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Train Name</div>
                        <div class="detail-value"><%= trainName %></div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Journey Date</div>
                        <div class="detail-value"><%= journeyDate %></div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Booking Date</div>
                        <div class="detail-value"><%= bookingDate %></div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Total Fare</div>
                        <div class="detail-value">₹<%= totalFare %></div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Booking Status</div>
                        <div class="detail-value">
                            <span class="status-badge <%= status.equalsIgnoreCase("confirmed") ? "status-confirmed" : status.equalsIgnoreCase("pending") ? "status-pending" : "status-cancelled" %>">
                                <%= status %>
                            </span>
                        </div>
                    </div>
                    <div class="detail-item">
                        <div class="detail-label">Booking ID</div>
                        <div class="detail-value">#<%= bookingId %></div>
                    </div>
                </div>
            </div>
            <div class="ticket-footer">
                <p style="color: #6c757d; margin-bottom: 20px;">
                    ⚠️ Please carry a valid ID proof during your journey
                </p>
                <button onclick="window.print()" class="print-btn">🖨️ Print Ticket</button>
                <a href="my_bookings.jsp" class="back-btn">← Back to My Bookings</a>
            </div>
        <% } %>
    </div>
</body>
</html>