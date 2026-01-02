<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%
    // Check if user is logged in
    if(session.getAttribute("user_id") == null) {
        response.sendRedirect("login.html");
        return;
    }
    
    String username = (String) session.getAttribute("username");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Search Trains - Railway Management</title>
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
            padding: 20px;
        }
        
        .header {
            background: rgba(255, 255, 255, 0.95);
            padding: 15px 30px;
            border-radius: 10px;
            margin-bottom: 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
        }
        
        .header h1 {
            color: #667eea;
            font-size: 24px;
        }
        
        .nav-buttons {
            display: flex;
            gap: 10px;
        }
        
        .btn {
            padding: 10px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-size: 14px;
            text-decoration: none;
            transition: all 0.3s;
        }
        
        .btn-dashboard {
            background: #667eea;
            color: white;
        }
        
        .btn-logout {
            background: #f56565;
            color: white;
        }
        
        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(0, 0, 0, 0.2);
        }
        
        .container {
            max-width: 1200px;
            margin: 0 auto;
        }
        
        .search-card {
            background: white;
            border-radius: 15px;
            padding: 40px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
            margin-bottom: 30px;
        }
        
        .search-card h2 {
            color: #2d3748;
            margin-bottom: 30px;
            font-size: 28px;
            text-align: center;
        }
        
        .search-form {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }
        
        .form-group {
            display: flex;
            flex-direction: column;
        }
        
        .form-group label {
            color: #4a5568;
            font-weight: 600;
            margin-bottom: 8px;
            font-size: 14px;
        }
        
        .form-group select,
        .form-group input {
            padding: 12px;
            border: 2px solid #e2e8f0;
            border-radius: 8px;
            font-size: 14px;
            transition: border-color 0.3s;
        }
        
        .form-group select:focus,
        .form-group input:focus {
            outline: none;
            border-color: #667eea;
        }
        
        .btn-search {
            grid-column: 1 / -1;
            padding: 15px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 18px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .btn-search:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 16px rgba(102, 126, 234, 0.4);
        }
        
        .results-card {
            background: white;
            border-radius: 15px;
            padding: 40px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
        }
        
        .results-card h3 {
            color: #2d3748;
            margin-bottom: 20px;
            font-size: 24px;
        }
        
        .train-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
        }
        
        .train-table thead {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        
        .train-table th {
            padding: 15px;
            text-align: left;
            font-weight: 600;
        }
        
        .train-table td {
            padding: 15px;
            border-bottom: 1px solid #e2e8f0;
        }
        
        .train-table tbody tr {
            transition: background-color 0.3s;
        }
        
        .train-table tbody tr:hover {
            background-color: #f7fafc;
        }
        
        .btn-book {
            padding: 8px 16px;
            background: #48bb78;
            color: white;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-weight: 600;
            transition: all 0.3s;
        }
        
        .btn-book:hover {
            background: #38a169;
            transform: scale(1.05);
        }
        
        .seats-badge {
            padding: 5px 10px;
            border-radius: 15px;
            font-size: 12px;
            font-weight: 600;
        }
        
        .seats-high {
            background: #c6f6d5;
            color: #22543d;
        }
        
        .seats-medium {
            background: #feebc8;
            color: #744210;
        }
        
        .seats-low {
            background: #fed7d7;
            color: #742a2a;
        }
        
        .no-results {
            text-align: center;
            padding: 40px;
            color: #718096;
            font-size: 18px;
        }
        
        .duration {
            color: #667eea;
            font-weight: 600;
        }
    </style>
</head>
<body>
    <!-- Header -->
    <div class="header">
        <h1>🚂 Railway Management System</h1>
        <div class="nav-buttons">
            <a href="user_dashboard.jsp" class="btn btn-dashboard">← Dashboard</a>
            <a href="LogoutServlet" class="btn btn-logout">Logout</a>
        </div>
    </div>
    
    <div class="container">
        <!-- Search Form -->
        <div class="search-card">
            <h2>🔍 Search Trains</h2>
            <form action="search_trains.jsp" method="GET" class="search-form">
                <div class="form-group">
                    <label for="source">From Station</label>
                    <select id="source" name="source" required>
                        <option value="">Select Source Station</option>
                        <option value="New Delhi">New Delhi</option>
                        <option value="Delhi">Delhi</option>
                        <option value="Mumbai">Mumbai</option>
                        <option value="Chennai">Chennai</option>
                        <option value="Bangalore">Bangalore</option>
                        <option value="Kolkata">Kolkata</option>
                        <option value="Pune">Pune</option>
                        <option value="Jaipur">Jaipur</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="destination">To Station</label>
                    <select id="destination" name="destination" required>
                        <option value="">Select Destination Station</option>
                        <option value="New Delhi">New Delhi</option>
                        <option value="Delhi">Delhi</option>
                        <option value="Mumbai">Mumbai</option>
                        <option value="Chennai">Chennai</option>
                        <option value="Bangalore">Bangalore</option>
                        <option value="Kolkata">Kolkata</option>
                        <option value="Pune">Pune</option>
                        <option value="Jaipur">Jaipur</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="journey_date">Journey Date</label>
                    <input type="date" id="journey_date" name="journey_date" required 
                           min="<%= new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date()) %>">
                </div>
                
                <button type="submit" class="btn-search">🔍 Search Trains</button>
            </form>
        </div>
        
        <!-- Search Results -->
        <%
            String source = request.getParameter("source");
            String destination = request.getParameter("destination");
            String journeyDate = request.getParameter("journey_date");
            
            if(source != null && destination != null && journeyDate != null) {
        %>
        <div class="results-card">
            <h3>📋 Available Trains: <%= source %> → <%= destination %></h3>
            <p style="color: #718096; margin-bottom: 20px;">Journey Date: <%= journeyDate %></p>
            
            <%
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    Connection conn = DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/railway_management", "root", "Yashu@2006");
                    
                    String sql = "SELECT * FROM trains WHERE source_station = ? AND destination_station = ? AND status = 'active'";
                    PreparedStatement pst = conn.prepareStatement(sql);
                    pst.setString(1, source);
                    pst.setString(2, destination);
                    ResultSet rs = pst.executeQuery();
                    
                    boolean hasResults = false;
            %>
            
            <table class="train-table">
                <thead>
                    <tr>
                        <th>Train Number</th>
                        <th>Train Name</th>
                        <th>Departure</th>
                        <th>Arrival</th>
                        <th>Duration</th>
                        <th>Fare</th>
                        <th>Available Seats</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        while(rs.next()) {
                            hasResults = true;
                            String trainNumber = rs.getString("train_number");
                            String trainName = rs.getString("train_name");
                            String depTime = rs.getString("departure_time");
                            String arrTime = rs.getString("arrival_time");
                            double fare = rs.getDouble("fare");
                            int availableSeats = rs.getInt("available_seats");
                            int totalSeats = rs.getInt("total_seats");
                            
                            // Calculate duration
                            String duration = "~6 hrs"; // Simplified for now
                            
                            // Determine seat availability class
                            String seatClass = "seats-high";
                            if(availableSeats < totalSeats * 0.3) {
                                seatClass = "seats-low";
                            } else if(availableSeats < totalSeats * 0.6) {
                                seatClass = "seats-medium";
                            }
                    %>
                    <tr>
                        <td><strong><%= trainNumber %></strong></td>
                        <td><%= trainName %></td>
                        <td><%= depTime %></td>
                        <td><%= arrTime %></td>
                        <td class="duration"><%= duration %></td>
                        <td><strong>₹<%= String.format("%.2f", fare) %></strong></td>
                        <td>
                            <span class="seats-badge <%= seatClass %>">
                                <%= availableSeats %> / <%= totalSeats %>
                            </span>
                        </td>
                        <td>
                            <button class="btn-book" onclick="window.location.href='book_ticket.jsp?train_id=<%= rs.getInt("train_id") %>&journey_date=<%= journeyDate %>'">
    Book Now
</button>
                        </td>
                    </tr>
                    <%
                        }
                        
                        if(!hasResults) {
                    %>
                    <tr>
                        <td colspan="8" class="no-results">
                            ❌ No trains found for this route.<br>
                            Please try different stations.
                        </td>
                    </tr>
                    <%
                        }
                    %>
                </tbody>
            </table>
            
            <%
                    rs.close();
                    pst.close();
                    conn.close();
                } catch(Exception e) {
                    out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
                    e.printStackTrace();
                }
            %>
        </div>
        <% } %>
    </div>
</body>
</html>