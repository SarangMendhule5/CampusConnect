<%@page import="java.sql.*, com.lostfound.connection.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>My Activity | CampusConnect</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2">
</head>
<body>
    <%
        if (session.getAttribute("name") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        int loggedInUser = (int) session.getAttribute("uid");
        request.setAttribute("activeNav", "activity");
    %>

    <div class="shell">
        <%@ include file="_sidebar.jsp" %>

        <main class="main">
            <header class="topbar">
                <%@ include file="_who.jsp" %>
            </header>

            <div class="page-head">
                <h1>My Activity</h1>
                <p>Track your lost items and found reports here.</p>
            </div>

            <div class="item-grid">
                <%
                    Connection con = null;
                    boolean hasActivity = false;
                    try {
                        con = DBConnection.getConnection();

                        // COMPLEX QUERY: Get items POSTED by user OR CLAIMED by user
                        String sql = "SELECT i.*, u1.name as owner_name, u1.phone as owner_phone, " +
                                     "u2.uid as claimant_id, u2.name as claimant_name " +
                                     "FROM items i " +
                                     "JOIN users u1 ON i.posted_by = u1.uid " +
                                     "LEFT JOIN claims c ON i.item_id = c.item_id " +
                                     "LEFT JOIN users u2 ON c.claimant_id = u2.uid " +
                                     "WHERE i.posted_by = ? OR c.claimant_id = ? " +
                                     "ORDER BY i.item_id DESC";

                        PreparedStatement st = con.prepareStatement(sql);
                        st.setInt(1, loggedInUser);
                        st.setInt(2, loggedInUser);

                        ResultSet rs = st.executeQuery();
                        while(rs.next()) {
                            hasActivity = true;
                            int postedBy = rs.getInt("posted_by");
                            String status = rs.getString("status");
                            String typeClass = rs.getString("type").equalsIgnoreCase("LOST") ? "lost" : "found";
                            String pillClass = status.equals("PENDING") ? "st-pending" : (status.equals("CLAIMED") ? "st-claimed" : "st-available");
                            int step = status.equals("CLAIMED") ? 3 : (status.equals("PENDING") ? 2 : 1);

                            String category = rs.getString("category");
                            String icon = "🎒";
                            if ("Electronics".equals(category)) icon = "📱";
                            else if ("Keys".equals(category)) icon = "🔑";
                            else if ("Wallets".equals(category)) icon = "👛";
                            else if ("Books".equals(category)) icon = "📚";
                            else if ("ID Cards".equals(category)) icon = "💳";
                            else if ("Clothing".equals(category)) icon = "👕";
                %>
                    <article class="card card-<%= typeClass %>">
                        <div class="card-banner">
                            <span class="chip"><%= (postedBy == loggedInUser) ? "MY POST" : "MY CLAIM" %></span>
                            <span aria-hidden="true"><%= icon %></span>
                        </div>

                        <div class="card-body">
                            <h3 class="card-title"><%= rs.getString("title") %></h3>

                            <div class="steps s<%= step %>" aria-hidden="true"><i></i><i></i><i></i></div>
                            <div class="status-row">
                                <span class="cat-label"><%= rs.getString("type") %></span>
                                <span class="pill <%= pillClass %>"><%= status %></span>
                            </div>

                            <div class="actions">
                                <% if(status.equals("PENDING") && postedBy == loggedInUser) { %>
                                    <div class="note note-warn">
                                        <p>Request from: <%= rs.getString("claimant_name") %></p>
                                        <form action="ApproveClaimServlet" method="POST">
                                            <input type="hidden" name="itemId" value="<%= rs.getInt("item_id") %>">
                                            <button type="submit" class="btn btn-green">Approve Request</button>
                                        </form>
                                    </div>
                                <% } else if(status.equals("CLAIMED")) { %>
                                    <div class="note note-ok" style="text-align:center;">Verified &amp; Closed</div>
                                <% } else { %>
                                    <p class="card-desc"><%= rs.getString("description") %></p>
                                <% } %>

                                <% if(postedBy == loggedInUser) { %>
                                    <a href="DeleteServlet?id=<%= rs.getInt("item_id") %>" class="delete-link" onclick="return confirm('Delete this post?')">🗑 Delete Post</a>
                                <% } %>
                            </div>
                        </div>
                    </article>
                <%
                        }
                        if (!hasActivity) {
                %>
                    <div class="empty-state">
                        <div class="emoji">🤝</div>
                        <p>No personal activity yet. Go help someone!</p>
                    </div>
                <%
                        }
                    } catch(Exception e) { out.println(e); }
                    finally { if(con!=null) con.close(); }
                %>
            </div>
        </main>
    </div>
</body>
</html>
