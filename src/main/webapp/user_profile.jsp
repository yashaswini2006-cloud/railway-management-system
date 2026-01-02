<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>

<%
    // Session Validation
    if(session.getAttribute("user_id") == null) {
        response.sendRedirect("login.html");
        return;
    }
    
    int userId = (int) session.getAttribute("user_id");
    String username = (String) session.getAttribute("username");
    
    // Fetch user details
    String fullName = "";
    String email = "";
    String phone = "";
    String address = "";
    String dateOfBirth = "";
    String gender = "";
    
    Connection conn = null;
    PreparedStatement pst = null;
    ResultSet rs = null;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/railway_management", "root", "Yashu@2006");
        
        String sql = "SELECT * FROM users WHERE user_id = ?";
        pst = conn.prepareStatement(sql);
        pst.setInt(1, userId);
        rs = pst.executeQuery();
        
        if(rs.next()) {
            fullName = rs.getString("full_name") != null ? rs.getString("full_name") : "";
            email = rs.getString("email") != null ? rs.getString("email") : "";
            phone = rs.getString("phone") != null ? rs.getString("phone") : "";
            address = rs.getString("address") != null ? rs.getString("address") : "";
            
            Date dob = rs.getDate("date_of_birth");
            dateOfBirth = dob != null ? dob.toString() : "";
            
            gender = rs.getString("gender") != null ? rs.getString("gender") : "";
        }
    } catch(Exception e) {
        e.printStackTrace();
    } finally {
        if(rs != null) rs.close();
        if(pst != null) pst.close();
        if(conn != null) conn.close();
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile - Railway Management</title>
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

        .container {
            max-width: 1000px;
            margin: 0 auto;
        }

        /* Header */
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

        .btn {
            padding: 12px 24px;
            border-radius: 8px;
            text-decoration: none;
            font-weight: 600;
            font-size: 15px;
            border: none;
            cursor: pointer;
            display: inline-block;
            transition: all 0.3s ease;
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

        /* Profile Card */
        .profile-card {
            background: white;
            border-radius: 15px;
            padding: 40px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
        }

        .profile-header {
            display: flex;
            align-items: center;
            gap: 20px;
            margin-bottom: 30px;
            padding-bottom: 20px;
            border-bottom: 2px solid #e2e8f0;
        }

        .profile-avatar {
            width: 100px;
            height: 100px;
            border-radius: 50%;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 48px;
            font-weight: 700;
        }

        .profile-info h2 {
            color: #2c3e50;
            font-size: 28px;
            margin-bottom: 5px;
        }

        .profile-info p {
            color: #718096;
            font-size: 16px;
        }

        /* Tabs */
        .tabs {
            display: flex;
            gap: 10px;
            margin-bottom: 30px;
            border-bottom: 2px solid #e2e8f0;
        }

        .tab {
            padding: 12px 24px;
            background: transparent;
            border: none;
            color: #718096;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            border-bottom: 3px solid transparent;
            transition: all 0.3s ease;
        }

        .tab.active {
            color: #667eea;
            border-bottom-color: #667eea;
        }

        .tab:hover {
            color: #667eea;
        }

        /* Tab Content */
        .tab-content {
            display: none;
        }

        .tab-content.active {
            display: block;
        }

        /* Form Styles */
        .form-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            margin-bottom: 20px;
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-group.full-width {
            grid-column: 1 / -1;
        }

        .form-group label {
            display: block;
            color: #2d3748;
            font-weight: 600;
            margin-bottom: 8px;
            font-size: 14px;
        }

        .form-group input,
        .form-group select,
        .form-group textarea {
            width: 100%;
            padding: 12px 16px;
            border: 2px solid #e2e8f0;
            border-radius: 8px;
            font-size: 15px;
            transition: all 0.3s ease;
        }

        .form-group input:focus,
        .form-group select:focus,
        .form-group textarea:focus {
            outline: none;
            border-color: #667eea;
            box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
        }

        .form-group textarea {
            resize: vertical;
            min-height: 100px;
        }

        /* Buttons */
        .btn-primary {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 14px 32px;
            border-radius: 8px;
            border: none;
            font-weight: 600;
            font-size: 16px;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 12px rgba(102, 126, 234, 0.4);
        }

        .btn-secondary {
            background: #e2e8f0;
            color: #2d3748;
            padding: 14px 32px;
            border-radius: 8px;
            border: none;
            font-weight: 600;
            font-size: 16px;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-left: 10px;
        }

        .btn-secondary:hover {
            background: #cbd5e0;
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

        /* Info Cards */
        .info-cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .info-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 20px;
            border-radius: 10px;
            text-align: center;
        }

        .info-card h3 {
            font-size: 32px;
            margin-bottom: 5px;
        }

        .info-card p {
            opacity: 0.9;
            font-size: 14px;
        }

        /* Responsive */
        @media (max-width: 768px) {
            .form-grid {
                grid-template-columns: 1fr;
            }

            .header {
                flex-direction: column;
                align-items: flex-start;
                gap: 15px;
            }

            .profile-header {
                flex-direction: column;
                text-align: center;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <!-- Header -->
        <div class="header">
            <h1>🚂 Railway Management System</h1>
            <div class="nav-buttons">
                <a href="user_dashboard.jsp" class="btn btn-dashboard">← Dashboard</a>
                <a href="LogoutServlet" class="btn btn-logout">Logout</a>
            </div>
        </div>

        <!-- Profile Card -->
        <div class="profile-card">
            <!-- Profile Header -->
            <div class="profile-header">
                <div class="profile-avatar">
                    <%= username.substring(0, 1).toUpperCase() %>
                </div>
                <div class="profile-info">
                    <h2><%= fullName.isEmpty() ? username : fullName %></h2>
                    <p>@<%= username %> • Member since <%= new java.text.SimpleDateFormat("MMM yyyy").format(new java.util.Date()) %></p>
                </div>
            </div>

            <!-- Success/Error Messages -->
            <%
                String success = request.getParameter("success");
                String error = request.getParameter("error");
                
                if("updated".equals(success)) {
            %>
                <div class="success-message">
                    ✓ Profile updated successfully!
                </div>
            <%
                } else if("password_changed".equals(success)) {
            %>
                <div class="success-message">
                    ✓ Password changed successfully!
                </div>
            <%
                } else if(error != null) {
            %>
                <div class="error-message">
                    ✗ <%= error.equals("wrong_password") ? "Current password is incorrect" : "Error updating profile. Please try again." %>
                </div>
            <%
                }
            %>

            <!-- Tabs -->
            <div class="tabs">
                <button class="tab active" onclick="switchTab('profile')">👤 Profile Information</button>
                <button class="tab" onclick="switchTab('security')">🔒 Security</button>
            </div>

            <!-- Profile Tab -->
            <div id="profile-tab" class="tab-content active">
                <form action="UpdateProfileServlet" method="post">
                    <div class="form-grid">
                        <div class="form-group">
                            <label>Username</label>
                            <input type="text" value="<%= username %>" disabled style="background: #f7fafc;">
                        </div>

                        <div class="form-group">
                            <label>Full Name *</label>
                            <input type="text" name="fullName" value="<%= fullName %>" required>
                        </div>

                        <div class="form-group">
                            <label>Email Address *</label>
                            <input type="email" name="email" value="<%= email %>" required>
                        </div>

                        <div class="form-group">
                            <label>Phone Number</label>
                            <input type="tel" name="phone" value="<%= phone %>" pattern="[0-9]{10}" placeholder="10-digit mobile number">
                        </div>

                        <div class="form-group">
                            <label>Date of Birth</label>
                            <input type="date" name="dateOfBirth" value="<%= dateOfBirth %>">
                        </div>

                        <div class="form-group">
                            <label>Gender</label>
                            <select name="gender">
                                <option value="">Select Gender</option>
                                <option value="Male" <%= "Male".equals(gender) ? "selected" : "" %>>Male</option>
                                <option value="Female" <%= "Female".equals(gender) ? "selected" : "" %>>Female</option>
                                <option value="Other" <%= "Other".equals(gender) ? "selected" : "" %>>Other</option>
                            </select>
                        </div>

                        <div class="form-group full-width">
                            <label>Address</label>
                            <textarea name="address" placeholder="Enter your full address"><%= address %></textarea>
                        </div>
                    </div>

                    <button type="submit" class="btn-primary">💾 Save Changes</button>
                    <button type="reset" class="btn-secondary">↺ Reset</button>
                </form>
            </div>

            <!-- Security Tab -->
            <div id="security-tab" class="tab-content">
                <h3 style="color: #2c3e50; margin-bottom: 20px;">Change Password</h3>
                <form action="ChangePasswordServlet" method="post">
                    <div class="form-grid">
                        <div class="form-group full-width">
                            <label>Current Password *</label>
                            <input type="password" name="currentPassword" required minlength="6">
                        </div>

                        <div class="form-group">
                            <label>New Password *</label>
                            <input type="password" name="newPassword" id="newPassword" required minlength="6" placeholder="Minimum 6 characters">
                        </div>

                        <div class="form-group">
                            <label>Confirm New Password *</label>
                            <input type="password" name="confirmPassword" required minlength="6" placeholder="Re-enter new password">
                        </div>
                    </div>

                    <button type="submit" class="btn-primary">🔒 Change Password</button>
                </form>
            </div>
        </div>
    </div>

    <script>
        function switchTab(tabName) {
            // Hide all tabs
            document.querySelectorAll('.tab-content').forEach(tab => {
                tab.classList.remove('active');
            });
            document.querySelectorAll('.tab').forEach(tab => {
                tab.classList.remove('active');
            });

            // Show selected tab
            document.getElementById(tabName + '-tab').classList.add('active');
            event.target.classList.add('active');
        }
    </script>
</body>
</html>