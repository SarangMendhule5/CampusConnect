<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Login | CampusConnect</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2">
</head>
<body class="auth">
    <main class="auth-left">
        <div class="auth-brand">
            <span class="brand-mark">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 12V4a1 1 0 0 1 1-1h8l9 9-9 9z"/><circle cx="8" cy="8" r="1.5"/></svg>
            </span>
            CampusConnect
        </div>

        <div class="auth-form">
            <h1>Login</h1>
            <p class="auth-sub">Enter your account details</p>

            <% String msgParam = request.getParameter("msg"); %>
            <% if ("error".equals(msgParam)) { %>
                <p class="auth-alert" role="alert">Invalid roll number or password.</p>
            <% } else if ("loggedout".equals(msgParam)) { %>
                <p class="auth-note">You have been logged out.</p>
            <% } %>
            <% if ("server".equals(request.getParameter("error"))) { %>
                <p class="auth-alert" role="alert">Something went wrong on our side. Please try again.</p>
            <% } %>

            <form action="LoginServlet" method="POST">
                <div class="line-field">
                    <label for="uroll" class="sr-only">Roll Number</label>
                    <input type="text" id="uroll" name="uroll" class="line-input" placeholder="Roll Number" autocomplete="username" required>
                </div>

                <div class="line-field">
                    <label for="upass" class="sr-only">Password</label>
                    <input type="password" id="upass" name="upass" class="line-input" placeholder="Password" autocomplete="current-password" required>
                    <button type="button" class="eye-btn" id="eyeBtn" aria-label="Show password">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M1 12s4-7 11-7 11 7 11 7-4 7-11 7S1 12 1 12z"/><circle cx="12" cy="12" r="3"/></svg>
                    </button>
                </div>

                <button type="submit" class="auth-btn">Login</button>
            </form>
        </div>

        <div class="auth-bottom">
            <span>Don't have an account?</span>
            <a class="auth-pill" href="register.jsp">Sign up</a>
        </div>
    </main>

    <aside class="auth-right">
        <div class="welcome">
            <h2>Welcome to <span>campus portal</span></h2>
            <p>Login to access your account and get lost belongings back to their owners.</p>
        </div>
        <%@ include file="_auth_art.jsp" %>
    </aside>

    <script>
        const pw = document.getElementById("upass");
        const eye = document.getElementById("eyeBtn");
        eye.addEventListener("click", () => {
            const show = pw.type === "password";
            pw.type = show ? "text" : "password";
            eye.setAttribute("aria-label", show ? "Hide password" : "Show password");
        });
    </script>
</body>
</html>
