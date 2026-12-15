<%@page import="java.sql.*, com.lostfound.connection.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Manage Users | CampusConnect Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2">
</head>
<body>
    <%
        // Security check
        if (session.getAttribute("name") == null || !"admin".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }
        request.setAttribute("activeNav", "users");
    %>

    <div class="shell">
        <%@ include file="_sidebar.jsp" %>

        <main class="main">
            <header class="topbar">
                <%@ include file="_who.jsp" %>
            </header>

            <div class="page-head">
                <h1>Registered Users</h1>
                <p>A historical log of all registered campus profiles.</p>
            </div>

            <div class="panel">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Name</th>
                            <th>Email Address</th>
                            <th>Roll Number</th>
                            <th>Phone</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            Connection con = null;
                            try {
                                con = DBConnection.getConnection();
                                String sql = "SELECT name, email, roll_no, phone, role FROM users ORDER BY name ASC";
                                PreparedStatement ps = con.prepareStatement(sql);
                                ResultSet rs = ps.executeQuery();

                                while(rs.next()) {
                                    String role = rs.getString("role");
                        %>
                        <tr>
                            <td><strong><%= rs.getString("name") %></strong></td>
                            <td><%= rs.getString("email") %></td>
                            <td><%= (rs.getString("roll_no") != null) ? rs.getString("roll_no") : "N/A" %></td>
                            <td><%= rs.getString("phone") %></td>
                            <td>
                                <span class="pill <%= role.equalsIgnoreCase("admin") ? "pill-admin" : "pill-student" %>">
                                    <%= role.equalsIgnoreCase("admin") ? "Admin" : "Student" %>
                                </span>
                            </td>
                        </tr>
                        <%
                                }
                            } catch(Exception e) {
                                out.println("<tr><td colspan='5'>Error: " + e.getMessage() + "</td></tr>");
                            } finally {
                                if(con != null) con.close();
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </main>
    </div>
</body>
</html>
