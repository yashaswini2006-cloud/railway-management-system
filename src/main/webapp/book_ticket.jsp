<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Random" %>
<%
    // Check if user is logged in
    if(session.getAttribute("user_id") == null) {
        response.sendRedirect("login.html");
        return;
    }
    
    int userId = (int) session.getAttribute("user_id");
    String username = (String) session.getAttribute("username");
    
    // Get train_id and journey_date from URL
    String trainIdStr = request.getParameter("train_id");
    String journeyDate = request.getParameter("journey_date");
    
    if(trainIdStr == null || journeyDate == null) {
        response.sendRedirect("search_trains.jsp");
        return;
    }
    
    int trainId = Integer.parseInt(trainIdStr);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Book Ticket - Railway Management</title>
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
        
        .btn-back {
            background: #4299e1;
            color: white;
        }
        
        .btn-dashboard {
            background: #667eea;
            color: white;
        }
        
        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(0, 0, 0, 0.2);
        }
        
        .container {
            max-width: 1000px;
            margin: 0 auto;
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 30px;
        }
        
        .card {
            background: white;
            border-radius: 15px;
            padding: 30px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
        }
        
        .card h2 {
            color: #2d3748;
            margin-bottom: 20px;
            font-size: 24px;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .train-details {
            grid-column: 1 / -1;
        }
        
        .detail-row {
            display: flex;
            justify-content: space-between;
            padding: 15px;
            background: #f7fafc;
            border-radius: 8px;
            margin-bottom: 10px;
        }
        
        .detail-label {
            color: #718096;
            font-weight: 600;
        }
        
        .detail-value {
            color: #2d3748;
            font-weight: 700;
        }
        
        .route-display {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 15px;
            padding: 20px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 10px;
            margin-bottom: 20px;
            font-size: 20px;
            font-weight: 700;
        }
        
        .form-group {
            margin-bottom: 20px;
        }
        
        .form-group label {
            display: block;
            color: #4a5568;
            font-weight: 600;
            margin-bottom: 8px;
            font-size: 14px;
        }
        
        .form-group input,
        .form-group select {
            width: 100%;
            padding: 12px;
            border: 2px solid #e2e8f0;
            border-radius: 8px;
            font-size: 14px;
            transition: border-color 0.3s;
        }
        
        .form-group input:focus,
        .form-group select:focus {
            outline: none;
            border-color: #667eea;
        }
        
        .fare-summary {
            background: #f7fafc;
            padding: 20px;
            border-radius: 10px;
            margin-top: 20px;
        }
        
        .fare-row {
            display: flex;
            justify-content: space-between;
            padding: 10px 0;
            border-bottom: 1px solid #e2e8f0;
        }
        
        .fare-row:last-child {
            border-bottom: none;
            padding-top: 15px;
            font-size: 20px;
            font-weight: 700;
            color: #667eea;
        }
        
        .btn-submit {
            width: 100%;
            padding: 15px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 8px;
            font-size: 18px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
            margin-top: 20px;
        }
        
        .btn-submit:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 16px rgba(102, 126, 234, 0.4);
        }
        
        .required {
            color: #f56565;
        }
    </style>
</head>
<body>
    <!-- Header -->
    <div class="header">
        <h1>🚂 Railway Management System</h1>
        <div class="nav-buttons">
            <a href="search_trains.jsp" class="btn btn-back">← Back to Search</a>
            <a href="user_dashboard.jsp" class="btn btn-dashboard">Dashboard</a>
        </div>
    </div>
    
    <div class="container">
        <%
            Connection conn = null;
            PreparedStatement pst = null;
            ResultSet rs = null;
            
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                conn = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/railway_management", "root", "Yashu@2006");
                
                // Get train details
                String sql = "SELECT * FROM trains WHERE train_id = ?";
                pst = conn.prepareStatement(sql);
                pst.setInt(1, trainId);
                rs = pst.executeQuery();
                
                if(rs.next()) {
                    String trainNumber = rs.getString("train_number");
                    String trainName = rs.getString("train_name");
                    String source = rs.getString("source_station");
                    String destination = rs.getString("destination_station");
                    String depTime = rs.getString("departure_time");
                    String arrTime = rs.getString("arrival_time");
                    double fare = rs.getDouble("fare");
                    int availableSeats = rs.getInt("available_seats");
        %>
        
        <!-- Train Details Card -->
        <div class="card train-details">
            <h2>🚂 Train Details</h2>
            
            <div class="route-display">
                <span><%= source %></span>
                <span>→</span>
                <span><%= destination %></span>
            </div>
            
            <div class="detail-row">
                <span class="detail-label">Train Number</span>
                <span class="detail-value"><%= trainNumber %></span>
            </div>
            
            <div class="detail-row">
                <span class="detail-label">Train Name</span>
                <span class="detail-value"><%= trainName %></span>
            </div>
            
            <div class="detail-row">
                <span class="detail-label">Departure Time</span>
                <span class="detail-value"><%= depTime %></span>
            </div>
            
            <div class="detail-row">
                <span class="detail-label">Arrival Time</span>
                <span class="detail-value"><%= arrTime %></span>
            </div>
            
            <div class="detail-row">
                <span class="detail-label">Journey Date</span>
                <span class="detail-value"><%= journeyDate %></span>
            </div>
            
            <div class="detail-row">
                <span class="detail-label">Fare per Passenger</span>
                <span class="detail-value">₹<%= String.format("%.2f", fare) %></span>
            </div>
            
            <div class="detail-row">
                <span class="detail-label">Available Seats</span>
                <span class="detail-value"><%= availableSeats %> seats</span>
            </div>
        </div>
        
        <!-- Passenger Details Form -->
        <div class="card">
            <h2>👤 Passenger Details</h2>
            <form action="BookTicketServlet" method="POST" onsubmit="return validateForm()">
                <input type="hidden" name="train_id" value="<%= trainId %>">
                <input type="hidden" name="journey_date" value="<%= journeyDate %>">
                <input type="hidden" name="fare" value="<%= fare %>">
                
                <div class="form-group">
                    <label>Passenger Name <span class="required">*</span></label>
                    <input type="text" name="passenger_name" id="passenger_name" required 
                           placeholder="Enter full name">
                </div>
                
                <div class="form-group">
                    <label>Age <span class="required">*</span></label>
                    <input type="number" name="passenger_age" id="passenger_age" required 
                           min="1" max="120" placeholder="Enter age">
                </div>
                
                <div class="form-group">
                    <label>Gender <span class="required">*</span></label>
                    <select name="passenger_gender" id="passenger_gender" required>
                        <option value="">Select Gender</option>
                        <option value="Male">Male</option>
                        <option value="Female">Female</option>
                        <option value="Other">Other</option>
                    </select>
                </div>
                
                <button type="submit" class="btn-submit">
                    🎫 Confirm Booking
                </button>
            </form>
        </div>
        
        <!-- Fare Summary -->
        <div class="card">
            <h2>💰 Fare Summary</h2>
            
            <div class="fare-summary">
                <div class="fare-row">
                    <span>Base Fare</span>
                    <span>₹<%= String.format("%.2f", fare) %></span>
                </div>
                <div class="fare-row">
                    <span>Number of Passengers</span>
                    <span>1</span>
                </div>
                <div class="fare-row">
                    <span>Total Amount</span>
                    <span>₹<%= String.format("%.2f", fare) %></span>
                </div>
            </div>
        </div>
        
        <%
                } else {
                    out.println("<div class='card'><p style='color:red;'>Train not found!</p></div>");
                }
            } catch(Exception e) {
                out.println("<div class='card'><p style='color:red;'>Error: " + e.getMessage() + "</p></div>");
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
    </div>
    
    <script>
        function validateForm() {
            const name = document.getElementById('passenger_name').value.trim();
            const age = document.getElementById('passenger_age').value;
            const gender = document.getElementById('passenger_gender').value;
            
            if(name === '') {
                alert('Please enter passenger name');
                return false;
            }
            
            if(age < 1 || age > 120) {
                alert('Please enter a valid age (1-120)');
                return false;
            }
            
            if(gender === '') {
                alert('Please select gender');
                return false;
            }
            
            return true;
        }
    </script>
</body>
</html>