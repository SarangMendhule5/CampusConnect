<%@page import="java.sql.*, java.text.SimpleDateFormat, com.lostfound.connection.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>CampusConnect | Student Dashboard</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2">
</head>
<body>
    <%
        if (session.getAttribute("name") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        int loggedInUser = (int) session.getAttribute("uid");
        String userRole = (String) session.getAttribute("role");
        request.setAttribute("activeNav", "dashboard");

        // Dashboard summary numbers (display only)
        int stActive = 0, stLost = 0, stFound = 0, stReturned = 0;
        try (Connection stCon = DBConnection.getConnection();
             PreparedStatement stPs = stCon.prepareStatement(
                "SELECT " +
                "SUM(CASE WHEN status <> 'RETURNED' THEN 1 ELSE 0 END) AS active_cnt, " +
                "SUM(CASE WHEN status <> 'RETURNED' AND type = 'LOST' THEN 1 ELSE 0 END) AS lost_cnt, " +
                "SUM(CASE WHEN status <> 'RETURNED' AND type = 'FOUND' THEN 1 ELSE 0 END) AS found_cnt, " +
                "SUM(CASE WHEN status = 'RETURNED' THEN 1 ELSE 0 END) AS returned_cnt " +
                "FROM items");
             ResultSet stRs = stPs.executeQuery()) {
            if (stRs.next()) {
                stActive = stRs.getInt("active_cnt");
                stLost = stRs.getInt("lost_cnt");
                stFound = stRs.getInt("found_cnt");
                stReturned = stRs.getInt("returned_cnt");
            }
        } catch (Exception ignored) { }
    %>

    <div class="shell">
        <%@ include file="_sidebar.jsp" %>

        <main class="main">
            <header class="topbar">
                <%@ include file="_who.jsp" %>

                <form action="index.jsp" method="GET" class="search">
                    <label for="searchBox" class="sr-only">Search items</label>
                    <input type="text" id="searchBox" name="search" placeholder="Search items here..."
                           value="<%= (request.getParameter("search") != null) ? request.getParameter("search") : "" %>">

                    <label for="catBox" class="sr-only">Category</label>
                    <select id="catBox" name="category" onchange="this.form.submit()">
                        <option value="">All Categories</option>
                        <option value="Electronics" <%= "Electronics".equals(request.getParameter("category")) ? "selected" : "" %>>Electronics</option>
                        <option value="Keys" <%= "Keys".equals(request.getParameter("category")) ? "selected" : "" %>>Keys</option>
                        <option value="Wallets" <%= "Wallets".equals(request.getParameter("category")) ? "selected" : "" %>>Wallets</option>
                        <option value="Books" <%= "Books".equals(request.getParameter("category")) ? "selected" : "" %>>Books</option>
                        <option value="Other" <%= "Other".equals(request.getParameter("category")) ? "selected" : "" %>>Other</option>
                    </select>
                </form>
            </header>

            <% if(request.getParameter("msg") != null) { %>
                <div id="toastMessage" class="floating-alert">
                    <span class="tick">✔</span>
                    <span>
                        <%
                           String msg = request.getParameter("msg");
                           if(msg.equals("claimed")) out.print("Item request sent to founder!");
                           else if(msg.equals("approved")) out.print("Claim approved! Details visible.");
                           else if(msg.equals("returned")) out.print("Item marked as successfully returned.");
                           else if(msg.equals("deleted")) out.print("Post removed successfully.");
                           else if(msg.equals("posted")) out.print("Item successfully reported!");
                        %>
                    </span>
                </div>
            <% } %>

            <% if(!"admin".equals(userRole)) { %>
            <div id="postModal" class="modal-overlay">
                <div class="modal-card">
                    <span id="closeModal" class="close-btn">&times;</span>
                    <h2>Report Item</h2>
                    <form action="PostItemServlet" method="POST">
                        <input type="text" name="title" class="input-field" placeholder="Item Name" required>
                        <select name="category" class="input-field">
                            <option value="Electronics">Electronics</option>
                            <option value="ID Cards">ID Cards</option>
                            <option value="Keys">Keys</option>
                            <option value="Wallets">Wallets</option>
                            <option value="Books">Books</option>
                            <option value="Clothing">Clothing</option>
                            <option value="Other">Other</option>
                        </select>
                        <select name="type" class="input-field">
                            <option value="LOST">I Lost This</option>
                            <option value="FOUND">I Found This</option>
                        </select>
                        <textarea name="desc" class="input-field" placeholder="Description..." rows="3" required></textarea>
                        <button type="submit" class="btn btn-violet">Post Item</button>
                    </form>
                </div>
            </div>
            <% } %>

            <div id="claimModal" class="modal-overlay">
                <div class="modal-card center">
                    <h2>Privacy Consent</h2>
                    <p>
                        By clicking "Agree", your <strong>Name and Contact info</strong> will be sent to the founder.
                        They must approve your request before you can see their contact details.
                    </p>
                    <form action="ClaimServlet" method="POST">
                        <input type="hidden" name="itemId" id="modalItemId">
                        <div class="modal-row">
                            <button type="submit" class="btn btn-green btn-inline">I Agree</button>
                            <button type="button" onclick="closeClaimModal()" class="btn btn-ghost btn-inline">Cancel</button>
                        </div>
                    </form>
                </div>
            </div>

            <section class="stats" aria-label="Campus summary">
                <div class="stat"><div class="stat-icon ic-violet">📋</div><div><b><%= stActive %></b><span>Active items</span></div></div>
                <div class="stat"><div class="stat-icon ic-orange">🔎</div><div><b><%= stLost %></b><span>Lost reports</span></div></div>
                <div class="stat"><div class="stat-icon ic-teal">🎁</div><div><b><%= stFound %></b><span>Found items</span></div></div>
                <div class="stat"><div class="stat-icon ic-amber">🏅</div><div><b><%= stReturned %></b><span>Returned to owners</span></div></div>
            </section>

            <div class="section-head">
                <h2>Campus board</h2>
                <span>Latest posts first</span>
            </div>

            <div class="item-grid">
                <%
                    Connection con = null;
                    boolean hasItems = false;
                    SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy | hh:mm a");
                    sdf.setTimeZone(java.util.TimeZone.getTimeZone("IST"));
                    try {
                        con = DBConnection.getConnection();
                        String search = request.getParameter("search");
                        String cat = request.getParameter("category");

                        StringBuilder baseSql = new StringBuilder(
    "SELECT i.*, u1.name as owner_name, u1.phone as owner_phone, u1.email as owner_email, u1.roll_no as owner_roll, " +
    "u2.uid as claimant_id, u2.name as claimant_name, u2.phone as claimant_phone, u2.email as claimant_email, u2.roll_no as claimant_roll " +
    "FROM items i " +
    "JOIN users u1 ON i.posted_by = u1.uid " +
    "LEFT JOIN claims c ON i.item_id = c.item_id " +
    "LEFT JOIN users u2 ON c.claimant_id = u2.uid WHERE 1=1 "
);

                        baseSql.append(" AND i.status != 'RETURNED' ");

                        if(search != null && !search.trim().isEmpty()) baseSql.append(" AND (i.title LIKE ? OR i.description LIKE ?) ");
                        if(cat != null && !cat.trim().isEmpty()) baseSql.append(" AND i.category = ? ");
                        baseSql.append(" ORDER BY i.item_id DESC");

                        PreparedStatement st = con.prepareStatement(baseSql.toString());
                        int pIdx = 1;
                        if(search != null && !search.trim().isEmpty()) {
                            st.setString(pIdx++, "%" + search + "%");
                            st.setString(pIdx++, "%" + search + "%");
                        }
                        if(cat != null && !cat.trim().isEmpty()) st.setString(pIdx++, cat);

                        ResultSet rs = st.executeQuery();
                        while(rs.next()) {
                            hasItems = true;
                            String desc = rs.getString("description");
                            if(desc == null || desc.trim().isEmpty()) desc = "No additional details provided.";
                            Timestamp ts = rs.getTimestamp("created_at");
                            String dateStr = (ts != null) ? sdf.format(ts) : "Recently";
                            int currentItemId = rs.getInt("item_id");
                            int postedBy = rs.getInt("posted_by");
                            int claimantIdFromDb = rs.getInt("claimant_id");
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
                            <span class="chip"><%= rs.getString("type") %></span>
                            <span aria-hidden="true"><%= icon %></span>
                        </div>

                        <div class="card-body">
                            <h3 class="card-title"><%= rs.getString("title") %></h3>
                            <p class="card-meta">Posted by <strong><%= rs.getString("owner_name") %></strong> &middot; <%= dateStr %></p>
                            <p class="card-desc"><%= desc %></p>

                            <div class="steps s<%= step %>" aria-hidden="true"><i></i><i></i><i></i></div>
                            <div class="status-row">
                                <span class="cat-label"><%= (category != null) ? category : "Other" %></span>
                                <span class="pill <%= pillClass %>"><%= status %></span>
                            </div>

                            <div class="actions">
                                <% if(status.equals("AVAILABLE")) { %>
                                    <% if(postedBy != loggedInUser && !"admin".equals(userRole)) { %>
                                        <button type="button" class="btn btn-violet" onclick="openClaimModal('<%= currentItemId %>')">Claim This Item</button>
                                    <% } else if (postedBy == loggedInUser) { %>
                                        <div class="note note-wait">Awaiting Requests</div>
                                    <% } %>
                                <% } else if(status.equals("PENDING")) { %>
                                    <% if(loggedInUser == postedBy) { %>
                                        <div class="note note-warn">
                                            <p>Request from: <%= rs.getString("claimant_name") %></p>
                                            <form action="ApproveClaimServlet" method="POST">
                                                <input type="hidden" name="itemId" value="<%= currentItemId %>">
                                                <button type="submit" class="btn btn-green">Approve &amp; Show Contact</button>
                                            </form>
                                        </div>
                                    <% } else if(loggedInUser == claimantIdFromDb) { %>
                                        <div class="note note-wait">⌛ Request Sent. Waiting...</div>
                                    <% } else { %>
                                        <div class="note note-wait">Item being verified</div>
                                    <% } %>
                                <% } else if(status.equals("CLAIMED")) { %>
                                    <div class="note note-done">✔ Handover Ready</div>
                                    <% if(loggedInUser == postedBy || loggedInUser == claimantIdFromDb) { %>
                                        <div class="note note-ok">
                                             👤 <%= (loggedInUser == postedBy) ? rs.getString("claimant_name") : rs.getString("owner_name") %><br>
                                             🆔 Roll: <%= (loggedInUser == postedBy) ? rs.getString("claimant_roll") : rs.getString("owner_roll") %><br>
                                             📞 <%= (loggedInUser == postedBy) ? rs.getString("claimant_phone") : rs.getString("owner_phone") %>
                                        </div>
                                        <% if(loggedInUser == postedBy) { %>
                                            <form action="CompleteHandoverServlet" method="POST">
                                                <input type="hidden" name="itemId" value="<%= currentItemId %>">
                                                <button type="submit" class="btn btn-violet">Handover Completed</button>
                                            </form>
                                        <% } %>
                                    <% } %>
                                <% } %>

                                <% if(postedBy == loggedInUser || "admin".equals(userRole)) { %>
                                    <a href="DeleteServlet?id=<%= currentItemId %>" class="delete-link"
                                       onclick="return confirm('Delete this post permanently?')">
                                       🗑 <%= ("admin".equals(userRole) && postedBy != loggedInUser) ? "Admin Delete" : "Remove Post" %>
                                    </a>
                                <% } %>
                            </div>
                        </div>
                    </article>
                <%  }
                    if (!hasItems) { %>
                    <div class="empty-state">
                        <div class="emoji">🔍</div>
                        <p>No active items.<br>Admins can view historical data in Return Logs.</p>
                    </div>
                <% }
                    } catch(Exception e) { out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>"); }
                    finally { if(con!=null) con.close(); }
                %>
            </div>
        </main>
    </div>

    <script>
        const postModal = document.getElementById("postModal");
        const claimModal = document.getElementById("claimModal");
        const modalInput = document.getElementById("modalItemId");

        const openBtn = document.getElementById("openModal");
        if(openBtn) openBtn.onclick = () => postModal.style.display = "flex";

        const closeBtn = document.getElementById("closeModal");
        if(closeBtn) closeBtn.onclick = () => postModal.style.display = "none";

        // Opened from another page via "Post New Item"
        if (postModal && new URLSearchParams(window.location.search).get("post") === "1") {
            postModal.style.display = "flex";
        }

        function openClaimModal(itemId) {
            modalInput.value = itemId;
            claimModal.style.display = "flex";
        }
        function closeClaimModal() {
            claimModal.style.display = "none";
        }
        window.onclick = (e) => {
            if (postModal && e.target == postModal) postModal.style.display = "none";
            if (e.target == claimModal) claimModal.style.display = "none";
        }
        // Auto-hide the floating message after 4 seconds
        window.onload = function() {
            const toast = document.getElementById("toastMessage");
            if(toast) {
                setTimeout(() => {
                    toast.classList.add("fade-out");
                    setTimeout(() => {
                        toast.remove();
                    }, 500); // Wait for transition to finish
                }, 4000); // 4 seconds
            }
        };
    </script>
</body>
</html>
