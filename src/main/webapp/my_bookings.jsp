<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>

<%
    // Session Validation
    if(session.getAttribute("user_id") == null) {
        response.sendRedirect("login.html");
        return;
    }
    
    int userId = (int) session.getAttribute("user_id");
    String username = (String) session.getAttribute("username");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Bookings - Railway Management</title>
    <style>
        /* Reset and Base Styles */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }

        .container {
            max-width: 1400px;
            margin: 0 auto;
        }

        /* Header Section - EXACT MATCH with search_trains.jsp */
        .header {
            background: white;
            padding: 20px 40px;
            border-radius: 15px;
            margin-bottom: 30px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .header h1 {
            color: #667eea;
            font-size: 32px;
            font-weight: 700;
            margin: 0;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .nav-buttons {
            display: flex;
            gap: 12px;
        }

        /* Button Styles - EXACT COLORS from search_trains.jsp */
        .btn {
            padding: 12px 24px;
            border-radius: 8px;
            text-decoration: none;
            font-weight: 600;
            font-size: 15px;
            border: none;
            cursor: pointer;
            display: inline-block;
            transition: transform 0.2s ease, box-shadow 0.2s ease;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
        }

        .btn-dashboard {
            background: #667eea;
            color: white;
        }

        .btn-logout {
            background: #ef5350;
            color: white;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 12px rgba(0, 0, 0, 0.15);
        }

        /* Main Content Card */
        .bookings-card {
            background: white;
            border-radius: 15px;
            padding: 40px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
        }

        .bookings-card h2 {
            color: #2c3e50;
            font-size: 28px;
            margin-bottom: 30px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        /* Statistics Cards */
        .stats-container {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 20px;
            margin-bottom: 40px;
        }

        .stat-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 25px;
            border-radius: 12px;
            text-align: center;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
            transition: transform 0.3s ease;
        }

        .stat-card:hover {
            transform: translateY(-5px);
        }

        .stat-card h3 {
            font-size: 36px;
            margin-bottom: 8px;
            font-weight: 700;
        }

        .stat-card p {
            font-size: 16px;
            opacity: 0.9;
        }

        /* Bookings Table */
        .table-wrapper {
            overflow-x: auto;
            margin-top: 20px;
        }

        .bookings-table {
            width: 100%;
            border-collapse: collapse;
            background: white;
        }

        .bookings-table thead {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }

        .bookings-table th {
            padding: 15px;
            text-align: left;
            font-weight: 600;
            font-size: 14px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .bookings-table td {
            padding: 15px;
            border-bottom: 1px solid #e2e8f0;
            color: #2d3748;
        }

        .bookings-table tbody tr {
            transition: background-color 0.2s ease;
        }

        .bookings-table tbody tr:hover {
            background-color: #f7fafc;
        }

        /* Badges */
        .pnr-badge {
            background: linear-gradient(135deg, #e0f2fe 0%, #bae6fd 100%);
            color: #075985;
            padding: 6px 12px;
            border-radius: 6px;
            font-family: 'Courier New', monospace;
            font-weight: 700;
            font-size: 13px;
            display: inline-block;
        }

        .status-badge {
            padding: 6px 16px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .status-confirmed {
            background: #c6f6d5;
            color: #22543d;
        }

        .status-cancelled {
            background: #fed7d7;
            color: #742a2a;
        }

        /* View Ticket Button */
        .btn-view {
            background: #4CAF50;
            color: white;
            padding: 10px 20px;
            border-radius: 8px;
            text-decoration: none;
            font-weight: 600;
            font-size: 14px;
            display: inline-block;
            margin-right: 10px;
            transition: all 0.3s ease;
            box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
        }

        .btn-view:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(76, 175, 80, 0.3);
            background: #45a049;
        }

        /* Cancel Button - EXACT COLOR from search_trains.jsp Logout button */
        .btn-cancel {
            background: #ef5350;
            color: white;
            padding: 10px 20px;
            border-radius: 8px;
            border: none;
            cursor: pointer;
            font-weight: 600;
            font-size: 14px;
            transition: all 0.3s ease;
            box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
        }

        .btn-cancel:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(239, 83, 80, 0.3);
            background: #e53935;
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 60px 20px;
        }

        .empty-state h3 {
            color: #4a5568;
            font-size: 24px;
            margin-bottom: 20px;
        }

        .empty-state p {
            color: #718096;
            margin-bottom: 30px;
        }

        .btn-book {
            background: #667eea;
            color: white;
            padding: 14px 32px;
            border-radius: 8px;
            text-decoration: none;
            font-weight: 600;
            display: inline-block;
            transition: all 0.3s ease;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
        }

        .btn-book:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 12px rgba(102, 126, 234, 0.4);
        }

        /* Messages */
        .success-message {
            background: #c6f6d5;
            color: #22543d;
            padding: 15px 20px;
            border-radius: 8px;
            margin-bottom: 20px;
            border-left: 4px solid #48bb78;
            font-weight: 500;
        }

        .error-message {
            background: #fed7d7;
            color: #742a2a;
            padding: 15px 20px;
            border-radius: 8px;
            margin-bottom: 20px;
            border-left: 4px solid #f56565;
            font-weight: 500;
        }

        /* Responsive Design */
        @media (max-width: 768px) {
            .header {
                flex-direction: column;
                align-items: flex-start;
                gap: 15px;
            }

            .nav-buttons {
                width: 100%;
                justify-content: flex-start;
            }

            .stats-container {
                grid-template-columns: 1fr 1fr;
            }

            .bookings-table {
                font-size: 13px;
            }

            .bookings-table th,
            .bookings-table td {
                padding: 10px 8px;
            }
        }

        @media (max-width: 480px) {
            .stats-container {
                grid-template-columns: 1fr;
            }

            .header h1 {
                font-size: 24px;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <!-- Header Section - Same Style as search_trains.jsp -->
        <div class="header">
            <h1>🚂 Railway Management System</h1>
            <div class="nav-buttons">
                <a href="user_dashboard.jsp" class="btn btn-dashboard">← Dashboard</a>
                <a href="LogoutServlet" class="btn btn-logout">Logout</a>
            </div>
        </div>

        <!-- Main Content -->
        <div class="bookings-card">
            <h2>📋 My Bookings</h2>

            <%
                // Display success/error messages
                String message = request.getParameter("success");
                String error = request.getParameter("error");
                
                if ("cancelled".equals(message)) {
            %>
                <div class="success-message">
                    ✓ Booking cancelled successfully!
                </div>
            <%
                } else if (error != null) {
            %>
                <div class="error-message">
                    ✗ <%= error.equals("notfound") ? "Booking not found or already cancelled" : "Error cancelling booking. Please try again." %>
                </div>
            <%
                }

                Connection conn = null;
                PreparedStatement pst = null;
                ResultSet rs = null;
                
                try {
                    // Database Connection
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    conn = DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/railway_management", 
                        "root", 
                        "Yashu@2006"
                    );
                    
                    // Fetch Booking Statistics
                    String statsSql = "SELECT " +
                                     "COUNT(*) as total, " +
                                     "SUM(CASE WHEN status = 'Confirmed' THEN 1 ELSE 0 END) as confirmed, " +
                                     "SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) as cancelled, " +
                                     "SUM(CASE WHEN status = 'Confirmed' THEN total_fare ELSE 0 END) as spent " +
                                     "FROM bookings WHERE user_id = ?";
                    
                    pst = conn.prepareStatement(statsSql);
                    pst.setInt(1, userId);
                    rs = pst.executeQuery();
                    
                    int totalBookings = 0;
                    int confirmedBookings = 0;
                    int cancelledBookings = 0;
                    double totalSpent = 0;
                    
                    if(rs.next()) {
                        totalBookings = rs.getInt("total");
                        confirmedBookings = rs.getInt("confirmed");
                        cancelledBookings = rs.getInt("cancelled");
                        totalSpent = rs.getDouble("spent");
            %>
            
            <!-- Statistics Cards -->
            <div class="stats-container">
                <div class="stat-card">
                    <h3><%= totalBookings %></h3>
                    <p>Total Bookings</p>
                </div>
                <div class="stat-card">
                    <h3><%= confirmedBookings %></h3>
                    <p>Confirmed</p>
                </div>
                <div class="stat-card">
                    <h3><%= cancelledBookings %></h3>
                    <p>Cancelled</p>
                </div>
                <div class="stat-card">
                    <h3>₹<%= String.format("%.0f", totalSpent) %></h3>
                    <p>Total Spent</p>
                </div>
            </div>
            
            <%
                    }
                    rs.close();
                    pst.close();

                    // ✅ CHANGE #1: Updated SQL Query to explicitly fetch booking_id
                    String bookingsSql = "SELECT b.booking_id, b.pnr_number, b.passenger_name, b.passenger_age, " +
                                        "b.journey_date, b.status, " +
                                        "t.train_number, t.train_name, " +
                                        "t.source_station, t.destination_station " +
                                        "FROM bookings b " +
                                        "JOIN trains t ON b.train_id = t.train_id " +
                                        "WHERE b.user_id = ? " +
                                        "ORDER BY b.booking_date DESC";
                    
                    pst = conn.prepareStatement(bookingsSql);
                    pst.setInt(1, userId);
                    rs = pst.executeQuery();

                    if (!rs.isBeforeFirst()) {
                        // No bookings found
            %>
            
            <!-- Empty State -->
            <div class="empty-state">
                <h3>📭 No Bookings Yet</h3>
                <p>You haven't made any train bookings yet. Start your journey today!</p>
                <a href="search_trains.jsp" class="btn-book">🔍 Search Trains</a>
            </div>
            
            <%
                    } else {
                        // Display bookings table
            %>
            
            <!-- Bookings Table -->
            <div class="table-wrapper">
                <table class="bookings-table">
                    <thead>
                        <tr>
                            <th>PNR</th>
                            <th>Train</th>
                            <th>Route</th>
                            <th>Passenger</th>
                            <th>Journey Date</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM yyyy");
                        
                        while(rs.next()) {
                            // ✅ CHANGE #2: Added booking_id variable
                            int bookingId = rs.getInt("booking_id");
                            String pnr = rs.getString("pnr_number");
                            String trainNumber = rs.getString("train_number");
                            String trainName = rs.getString("train_name");
                            String source = rs.getString("source_station");
                            String destination = rs.getString("destination_station");
                            String passengerName = rs.getString("passenger_name");
                            int passengerAge = rs.getInt("passenger_age");
                            Date journeyDate = rs.getDate("journey_date");
                            String status = rs.getString("status");
                            
                            // Check if journey is in the past
                            boolean isPastJourney = journeyDate.before(new java.util.Date());
                            
                            // Can cancel only if: Confirmed status AND future journey
                            boolean canCancel = status.equalsIgnoreCase("Confirmed") && !isPastJourney;
                    %>
                        <tr>
                            <td>
                                <span class="pnr-badge"><%= pnr %></span>
                            </td>
                            <td>
                                <strong><%= trainNumber %></strong><br>
                                <small style="color: #718096;"><%= trainName %></small>
                            </td>
                            <td>
                                <strong><%= source %></strong> → <strong><%= destination %></strong>
                            </td>
                            <td>
                                <%= passengerName %><br>
                                <small style="color: #718096;"><%= passengerAge %> years</small>
                            </td>
                            <td><%= dateFormat.format(journeyDate) %></td>
                            <td>
                                <span class="status-badge <%= status.equalsIgnoreCase("Confirmed") ? "status-confirmed" : "status-cancelled" %>">
                                    <%= status %>
                                </span>
                            </td>
                            <td>
                                <!-- ✅ CHANGE #3: Pass bookingId (number) instead of pnr (string) -->
                                <% if(status.equalsIgnoreCase("Confirmed")) { %>
                                    <a href="ticket_view.jsp?pnr=<%= bookingId %>" 
                                       class="btn-view" 
                                       target="_blank">
                                        📄 View Ticket
                                    </a>
                                <% } %>
                                
                                <!-- Cancel Button - Only for future confirmed bookings -->
                                <% if(canCancel) { %>
                                    <form action="CancelBookingServlet" method="post" style="display:inline;">
                                        <input type="hidden" name="pnr" value="<%= pnr %>">
                                        <button type="submit" class="btn-cancel" 
                                                onclick="return confirm('Are you sure you want to cancel booking <%= pnr %>?');">
                                            Cancel
                                        </button>
                                    </form>
                                <% } else if(!status.equalsIgnoreCase("Confirmed")) { %>
                                    <small style="color: #a0aec0;">
                                        <%= isPastJourney ? "Journey Completed" : "Cancelled" %>
                                    </small>
                                <% } %>
                            </td>
                        </tr>
                    <%
                        }
                    %>
                    </tbody>
                </table>
            </div>
            
            <%
                    }
                    
                } catch(ClassNotFoundException e) {
            %>
                <div class="error-message">
                    <strong>Database Driver Error:</strong> MySQL JDBC driver not found. Please contact administrator.
                </div>
            <%
                    e.printStackTrace();
                } catch(SQLException e) {
            %>
                <div class="error-message">
                    <strong>Database Error:</strong> <%= e.getMessage() %>
                </div>
            <%
                    e.printStackTrace();
                } catch(Exception e) {
            %>
                <div class="error-message">
                    <strong>Error:</strong> <%= e.getMessage() %>
                </div>
            <%
                    e.printStackTrace();
                } finally {
                    // Close all resources
                    try {
                        if(rs != null) rs.close();
                        if(pst != null) pst.close();
                        if(conn != null) conn.close();
                    } catch(SQLException e) {
                        e.printStackTrace();
                    }
                }
            %>
        </div>
    </div>
</body>
</html>