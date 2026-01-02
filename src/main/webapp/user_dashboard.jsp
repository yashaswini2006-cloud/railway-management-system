<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Check if user is logged in
    if (session.getAttribute("username") == null) {
        response.sendRedirect("login.html");
        return;
    }
    
    String username = (String) session.getAttribute("username");
    String email = (String) session.getAttribute("email");
%>
<!DOCTYPE html>
<html>
<head>
    <title>User Dashboard - Railway Management</title>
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
        .logout-btn:hover {
            background: #f0f0f0;
        }
        .container {
            max-width: 1200px;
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
        .dashboard-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
        }
        .card {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            text-align: center;
            cursor: pointer;
            transition: transform 0.3s;
        }
        .card:hover {
            transform: translateY(-5px);
            box-shadow: 0 5px 20px rgba(0,0,0,0.2);
        }
        .card-icon {
            font-size: 48px;
            margin-bottom: 15px;
        }
        .card h3 {
            color: #333;
            margin-bottom: 10px;
        }
        .card p {
            color: #666;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h2>🚂 Railway Management System</h2>
        <div class="user-info">
            <span>Welcome, <strong><%= username %></strong></span>
            <a href="LogoutServlet" class="logout-btn">Logout</a>
        </div>
    </div>
    
    <div class="container">
        <div class="welcome-box">
            <h1>Welcome to Your Dashboard!</h1>
            <p>Email: <%= email %></p>
        </div>
        
        <div class="dashboard-grid">
           <div class="card" onclick="window.location.href='search_trains.jsp'">
    <div class="card-icon">🔍</div>
    <h3>Search Trains</h3>
    <p>Find trains between stations</p>
</div>
            
            <div class="card" onclick="window.location.href='search_trains.jsp'">
                <div class="card-icon">🎫</div>
                <h3>Book Tickets</h3>
                <p>Book your journey</p>
            </div>
            
            <div class="card" onclick="window.location.href='my_bookings.jsp'">
    <div class="card-icon">📋</div>
    <h3>My Bookings</h3>
    <p>View booking history</p>
</div>
            
           <div class="card" onclick="window.location.href='user_profile.jsp'">
    <div class="card-icon">👤</div>
    <h3>My Profile</h3>
    <p>View and edit your profile</p>
</div>
        </div>
    </div>
</body>
</html>