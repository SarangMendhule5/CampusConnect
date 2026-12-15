<%@page import="java.sql.*, java.text.SimpleDateFormat, com.lostfound.connection.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Return Logs | CampusConnect Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2">
</head>
<body>
    <%
        String role = (String) session.getAttribute("role");
        if (session.getAttribute("name") == null || !"admin".equals(role)) {
            response.sendRedirect("login.jsp");
            return;
        }
        request.setAttribute("activeNav", "logs");
    %>

    <div class="shell">
        <%@ include file="_sidebar.jsp" %>

        <main class="main">
            <header class="topbar">
                <%@ include file="_who.jsp" %>
            </header>

            <div class="page-head">
                <h1>Successfully Returned Items</h1>
                <p>A historical log of all items that reached their rightful owners.</p>
            </div>

            <div class="panel">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Date</th>
                            <th>Item Name</th>
                            <th>Founder</th>
                            <th>Claimant</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            try (Connection con = DBConnection.getConnection();
                                 PreparedStatement st = con.prepareStatement(
                                    "SELECT i.title, i.created_at, u1.name as founder, u2.name as claimant " +
                                    "FROM items i " +
                                    "JOIN users u1 ON i.posted_by = u1.uid " +
                                    "JOIN claims c ON i.item_id = c.item_id " +
                                    "JOIN users u2 ON c.claimant_id = u2.uid " +
                                    "WHERE i.status = 'RETURNED' ORDER BY i.item_id DESC")) {

                                ResultSet rs = st.executeQuery();
                                SimpleDateFormat sdf = new SimpleDateFormat("dd MMM yyyy");

                                while(rs.next()) {
                        %>
                            <tr>
                                <td><%= sdf.format(rs.getTimestamp("created_at")) %></td>
                                <td><strong><%= rs.getString("title") %></strong></td>
                                <td><%= rs.getString("founder") %></td>
                                <td><%= rs.getString("claimant") %></td>
                                <td><span class="pill pill-student">Completed</span></td>
                            </tr>
                        <%
                                }
                            } catch(Exception e) { e.printStackTrace(); }
                        %>
                    </tbody>
                </table>
            </div>
        </main>
    </div>
</body>
</html>
