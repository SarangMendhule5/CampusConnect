<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Register | CampusConnect</title>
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
            <h1>Sign up</h1>
            <p class="auth-sub">Create your student account</p>

            <% if (request.getParameter("error") != null) { %>
                <p class="auth-alert" role="alert">Registration failed. Please check your details and try again.</p>
            <% } %>

            <form action="RegisterServlet" method="POST">
                <div class="line-field">
                    <label for="uname" class="sr-only">Full Name</label>
                    <input type="text" id="uname" name="uname" class="line-input" placeholder="Full Name" autocomplete="name" required>
                </div>
                <div class="line-field">
                    <label for="uemail" class="sr-only">Email</label>
                    <input type="email" id="uemail" name="uemail" class="line-input" placeholder="Email" autocomplete="email" required>
                </div>

                <%-- Roll Number Field --%>
                <div class="line-field">
                    <label for="uroll" class="sr-only">Roll Number</label>
                    <input type="text" id="uroll" name="uroll" class="line-input" placeholder="Roll Number (e.g. 21CS001)" autocomplete="username" required>
                </div>

                <div class="line-field">
                    <label for="upass" class="sr-only">Password</label>
                    <input type="password" id="upass" name="upass" class="line-input" placeholder="Password" autocomplete="new-password" required>
                    <button type="button" class="eye-btn" id="eyeBtn" aria-label="Show password">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M1 12s4-7 11-7 11 7 11 7-4 7-11 7S1 12 1 12z"/><circle cx="12" cy="12" r="3"/></svg>
                    </button>
                </div>
                <div class="line-field">
                    <label for="uphone" class="sr-only">Phone Number</label>
                    <input type="text" id="uphone" name="uphone" class="line-input" placeholder="Phone Number" autocomplete="tel" required>
                </div>

                <button type="submit" class="auth-btn">Register</button>
            </form>
        </div>

        <div class="auth-bottom">
            <span>Already have an account?</span>
            <a class="auth-pill" href="login.jsp">Login</a>
        </div>
    </main>

    <aside class="auth-right">
        <div class="welcome">
            <h2>Join the <span>campus community</span></h2>
            <p>Create an account to report found items, claim your belongings and help others.</p>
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
