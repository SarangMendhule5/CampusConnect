<%-- Greeting block for the top bar (avatar + name) --%>
<%
    String whoName = String.valueOf(session.getAttribute("name"));
    String whoInitial = whoName.isEmpty() ? "?" : whoName.substring(0, 1).toUpperCase();
%>
<div class="who">
    <div class="avatar"><%= whoInitial %></div>
    <div>
        <small>Welcome</small>
        <strong><%= whoName %></strong>
        <% if ("admin".equals((String) session.getAttribute("role"))) { %><span class="admin-tag">ADMIN</span><% } %>
    </div>
</div>
