<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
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
    <title>Add New Train - Railway Management</title>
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
        .back-btn, .logout-btn {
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
            max-width: 800px;
            margin: 40px auto;
            padding: 0 20px;
        }
        .form-box {
            background: white;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .form-box h1 {
            color: #667eea;
            margin-bottom: 10px;
        }
        .form-box p {
            color: #666;
            margin-bottom: 30px;
        }
        .form-group {
            margin-bottom: 20px;
        }
        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: #333;
            font-weight: bold;
        }
        .form-group input,
        .form-group select {
            width: 100%;
            padding: 12px;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 14px;
        }
        .form-group input:focus,
        .form-group select:focus {
            outline: none;
            border-color: #667eea;
        }
        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
        }
        .submit-btn {
            width: 100%;
            padding: 15px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 5px;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
            margin-top: 10px;
        }
        .submit-btn:hover {
            opacity: 0.9;
        }
        .error-message {
            background: #ffebee;
            color: #c62828;
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 20px;
            display: none;
        }
        .success-message {
            background: #e8f5e9;
            color: #2e7d32;
            padding: 15px;
            border-radius: 5px;
            margin-bottom: 20px;
            display: none;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h2>🚂 Add New Train</h2>
        <div class="user-info">
            <a href="admin_dashboard.jsp" class="back-btn">← Back to Dashboard</a>
            <span>👑 Admin: <strong><%= username %></strong></span>
            <a href="LogoutServlet" class="logout-btn">Logout</a>
        </div>
    </div>
    
    <div class="container">
        <div class="form-box">
            <h1>Add New Train</h1>
            <p>Fill in the details to add a new train to the system</p>
            
            <div id="errorMessage" class="error-message"></div>
            <div id="successMessage" class="success-message"></div>
            
            <form action="AddTrainServlet" method="post" onsubmit="return validateForm()">
                <div class="form-row">
                    <div class="form-group">
                        <label for="trainNumber">Train Number *</label>
                        <input type="text" id="trainNumber" name="trainNumber" 
                               placeholder="e.g., 12345" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="trainName">Train Name *</label>
                        <input type="text" id="trainName" name="trainName" 
                               placeholder="e.g., Rajdhani Express" required>
                    </div>
                </div>
                
                <div class="form-row">
                    <div class="form-group">
                        <label for="sourceStation">Source Station *</label>
                        <input type="text" id="sourceStation" name="sourceStation" 
                               placeholder="e.g., New Delhi" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="destinationStation">Destination Station *</label>
                        <input type="text" id="destinationStation" name="destinationStation" 
                               placeholder="e.g., Mumbai Central" required>
                    </div>
                </div>
                
                <div class="form-row">
                    <div class="form-group">
                        <label for="departureTime">Departure Time *</label>
                        <input type="time" id="departureTime" name="departureTime" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="arrivalTime">Arrival Time *</label>
                        <input type="time" id="arrivalTime" name="arrivalTime" required>
                    </div>
                </div>
                
                <div class="form-row">
                    <div class="form-group">
                        <label for="fare">Fare (₹) *</label>
                        <input type="number" id="fare" name="fare" 
                               placeholder="e.g., 1500" min="1" step="0.01" required>
                    </div>
                    
                    <div class="form-group">
                        <label for="totalSeats">Total Seats *</label>
                        <input type="number" id="totalSeats" name="totalSeats" 
                               placeholder="e.g., 500" min="1" required>
                    </div>
                </div>
                
                <div class="form-group">
                    <label for="status">Status *</label>
                    <select id="status" name="status" required>
                        <option value="">-- Select Status --</option>
                        <option value="active">Active</option>
                        <option value="inactive">Inactive</option>
                        <option value="maintenance">Under Maintenance</option>
                    </select>
                </div>
                
                <button type="submit" class="submit-btn">🚆 Add Train</button>
            </form>
        </div>
    </div>
    
    <script>
        function validateForm() {
            const trainNumber = document.getElementById('trainNumber').value.trim();
            const trainName = document.getElementById('trainName').value.trim();
            const fare = parseFloat(document.getElementById('fare').value);
            const totalSeats = parseInt(document.getElementById('totalSeats').value);
            
            // Validate train number
            if (trainNumber.length < 5) {
                showError('Train number must be at least 5 characters');
                return false;
            }
            
            // Validate fare
            if (fare <= 0) {
                showError('Fare must be greater than 0');
                return false;
            }
            
            // Validate seats
            if (totalSeats <= 0 || totalSeats > 2000) {
                showError('Total seats must be between 1 and 2000');
                return false;
            }
            
            return true;
        }
        
        function showError(message) {
            const errorDiv = document.getElementById('errorMessage');
            errorDiv.textContent = message;
            errorDiv.style.display = 'block';
            setTimeout(() => {
                errorDiv.style.display = 'none';
            }, 5000);
        }
        
        // Check for success/error messages from servlet
        const urlParams = new URLSearchParams(window.location.search);
        if (urlParams.get('success') === 'true') {
            const successDiv = document.getElementById('successMessage');
            successDiv.textContent = '✅ Train added successfully!';
            successDiv.style.display = 'block';
            setTimeout(() => {
                window.location.href = 'admin_dashboard.jsp';
            }, 2000);
        }
        if (urlParams.get('error') === 'duplicate') {
            showError('❌ Train number already exists!');
        }
    </script>
</body>
</html>