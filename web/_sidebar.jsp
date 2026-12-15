<%-- Shared purple sidebar. The including page sets request attribute "activeNav". --%>
<%
    boolean sbAdmin = "admin".equals((String) session.getAttribute("role"));
    String sbActive = String.valueOf(request.getAttribute("activeNav"));
%>
<aside class="sidebar">
    <div class="brand">
        <span class="brand-mark">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 12V4a1 1 0 0 1 1-1h8l9 9-9 9z"/><circle cx="8" cy="8" r="1.5"/></svg>
        </span>
        <span class="brand-name">Campus<br>Connect</span>
    </div>

    <nav class="nav">
        <a class="nav-item <%= "dashboard".equals(sbActive) ? "active" : "" %>" href="index.jsp">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M3 11l9-8 9 8v9a1 1 0 0 1-1 1h-5v-6H9v6H4a1 1 0 0 1-1-1z"/></svg>
            Dashboard
        </a>

        <% if (sbAdmin) { %>
            <a class="nav-item <%= "logs".equals(sbActive) ? "active" : "" %>" href="admin_logs.jsp">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M8 6h12M8 12h12M8 18h12M4 6h.01M4 12h.01M4 18h.01"/></svg>
                Return Logs
            </a>
            <a class="nav-item <%= "users".equals(sbActive) ? "active" : "" %>" href="manage_users.jsp">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="9" cy="8" r="3.5"/><path d="M2.5 20c0-3.5 3-6 6.5-6s6.5 2.5 6.5 6"/><path d="M16 4.5a3.5 3.5 0 0 1 0 7M18 14c2.2.6 3.5 2.6 3.5 6"/></svg>
                Users
            </a>
        <% } else { %>
            <a class="nav-item <%= "activity".equals(sbActive) ? "active" : "" %>" href="myactivity.jsp">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>
                My Activity
            </a>
            <% if ("dashboard".equals(sbActive)) { %>
                <button type="button" class="nav-item" id="openModal">
            <% } else { %>
                <a class="nav-item" href="index.jsp?post=1">
            <% } %>
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><path d="M12 8v8M8 12h8"/></svg>
                Post New Item
            <% if ("dashboard".equals(sbActive)) { %></button><% } else { %></a><% } %>
        <% } %>

        <a class="nav-item nav-logout" href="logout.jsp">
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M9 21H5a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1h4M16 17l5-5-5-5M21 12H9"/></svg>
            Logout
        </a>
    </nav>

    <div class="side-card">
        <% if (sbAdmin) { %>
            <div class="emoji">🛡️</div>
            <strong>Admin tools</strong>
            <p>Review completed returns and manage campus users.</p>
        <% } else { %>
            <div class="emoji">🎒</div>
            <strong>Found something?</strong>
            <p>Post it so the owner can claim it.</p>
        <% } %>
    </div>
</aside>
