<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.railway.util.DBConnection" %>
<%
    // Check if user is logged in and is admin
    if (session.getAttribute("username") == null || !"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.html");
        return;
    }
    
    String username = (String) session.getAttribute("username");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Admin Dashboard - Railway Management</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        body {
            font-family: Arial, sans-serif;
            background: #f5f5f5;
        }
        .navbar {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 15px 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .navbar h2 {
            font-size: 24px;
        }
        .navbar .user-info {
            display: flex;
            align-items: center;
            gap: 20px;
        }
        .logout-btn {
            background: white;
            color: #667eea;
            padding: 8px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            text-decoration: none;
            font-weight: bold;
        }
        .container {
            max-width: 1400px;
            margin: 40px auto;
            padding: 0 20px;
        }
        .welcome-box {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin-bottom: 30px;
        }
        .welcome-box h1 {
            color: #667eea;
            margin-bottom: 10px;
        }
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }
        .stat-card {
            background: white;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            text-align: center;
        }
        .stat-card h2 {
            font-size: 36px;
            color: #667eea;
            margin-bottom: 10px;
        }
        .stat-card p {
            color: #666;
            font-size: 14px;
        }
        .section {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            margin-bottom: 30px;
        }
        .section h2 {
            color: #333;
            margin-bottom: 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .btn {
            background: #667eea;
            color: white;
            padding: 10px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            text-decoration: none;
            display: inline-block;
        }
        .btn:hover {
            background: #764ba2;
        }
        table {
            width: 100%;
            border-collapse: collapse;
        }
        th, td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #ddd;
        }
        th {
            background: #f5f5f5;
            font-weight: bold;
            color: #333;
        }
        tr:hover {
            background: #f9f9f9;
        }
        .action-btn {
            padding: 5px 15px;
            margin: 0 5px;
            border: none;
            border-radius: 3px;
            cursor: pointer;
            font-size: 12px;
        }
        .delete-btn {
            background: #f44336;
            color: white;
        }
        .edit-btn {
            background: #4CAF50;
            color: white;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h2>🚂 Railway Management System - Admin Panel</h2>
        <div class="user-info">
            <span>👑 Admin: <strong><%= username %></strong></span>
            <a href="LogoutServlet" class="logout-btn">Logout</a>
        </div>
    </div>
    
    <div class="container">
        <div class="welcome-box">
            <h1>Admin Dashboard</h1>
            <p>Manage trains, bookings, and users</p>
        </div>
        
        <%
            // Get statistics
            Connection conn = DBConnection.getConnection();
            
            // Count total trains
            Statement stmt1 = conn.createStatement();
            ResultSet rs1 = stmt1.executeQuery("SELECT COUNT(*) as count FROM trains");
            rs1.next();
            int totalTrains = rs1.getInt("count");
            
            // Count total users
            Statement stmt2 = conn.createStatement();
            ResultSet rs2 = stmt2.executeQuery("SELECT COUNT(*) as count FROM users WHERE role='passenger'");
            rs2.next();
            int totalUsers = rs2.getInt("count");
            
            // Count active trains
            Statement stmt3 = conn.createStatement();
            ResultSet rs3 = stmt3.executeQuery("SELECT COUNT(*) as count FROM trains WHERE status='active'");
            rs3.next();
            int activeTrains = rs3.getInt("count");
        %>
        
        <div class="stats-grid">
            <div class="stat-card">
                <h2><%= totalTrains %></h2>
                <p>Total Trains</p>
            </div>
            <div class="stat-card">
                <h2><%= activeTrains %></h2>
                <p>Active Trains</p>
            </div>
            <div class="stat-card">
                <h2><%= totalUsers %></h2>
                <p>Total Users</p>
            </div>
        </div>
        
        <div class="section">
            <h2>
                <span>🚆 Manage Trains</span>
                <a href="add_train.jsp" class="btn">+ Add New Train</a>
            </h2>
            
            <table>
                <thead>
                    <tr>
                        <th>Train Number</th>
                        <th>Train Name</th>
                        <th>Source</th>
                        <th>Destination</th>
                        <th>Departure</th>
                        <th>Arrival</th>
                        <th>Fare (₹)</th>
                        <th>Available Seats</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        Statement stmt = conn.createStatement();
                        ResultSet rs = stmt.executeQuery("SELECT * FROM trains ORDER BY train_id DESC");
                        
                        while(rs.next()) {
                    %>
                    <tr>
                        <td><%= rs.getString("train_number") %></td>
                        <td><%= rs.getString("train_name") %></td>
                        <td><%= rs.getString("source_station") %></td>
                        <td><%= rs.getString("destination_station") %></td>
                        <td><%= rs.getString("departure_time") %></td>
                        <td><%= rs.getString("arrival_time") %></td>
                        <td>₹<%= rs.getString("fare") %></td>
                        <td><%= rs.getInt("available_seats") %>/<%= rs.getInt("total_seats") %></td>
                        <td><%= rs.getString("status") %></td>
                        <td>
                            <button class="action-btn edit-btn" onclick="alert('Edit feature coming soon!')">Edit</button>
                            <form action="DeleteTrainServlet" method="post" style="display:inline;">
                                <input type="hidden" name="train_id" value="<%= rs.getInt("train_id") %>">
                                <button type="submit" class="action-btn delete-btn" 
                                        onclick="return confirm('Are you sure you want to delete this train?')">Delete</button>
                            </form>
                        </td>
                    </tr>
                    <%
                        }
                        rs.close();
                        stmt.close();
                        conn.close();
                    %>
                </tbody>
            </table>
        </div>
    </div>
</body>
</html>