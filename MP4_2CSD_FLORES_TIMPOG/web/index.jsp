<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Prevent caching
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
    
    // Captcha params
    String captchaError = request.getParameter("captchaError");
    String attemptsStr  = request.getParameter("attempts");
    int remainingAttempts = 3;
    if (attemptsStr != null) {
        try {
            remainingAttempts = 3 - Integer.parseInt(attemptsStr);
        } catch (NumberFormatException ignored) {}
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Login Page | Secure Log-in System</title>
        <link rel="stylesheet" href="<%= request.getContextPath() %>/CSS/index-style.css">
    </head>
    <body>
        <%= application.getAttribute("header") %>

        <div class="container">
            <h3 style="text-align:center;">Secure Log-in System</h3>

            <%-- Captcha error --%>
            <% if ("true".equals(captchaError)) { %>
                <p class="error-msg">
                    Incorrect CAPTCHA. You have <%= remainingAttempts %> attempt(s) remaining.
                </p>
            <% } %>

            <form action="<%= request.getContextPath() %>/login" method="post">

                <label>Username</label>
                <input type="text" name="username" required>

                <label>Password</label>
                <input type="password" name="password" required>

                <label>CAPTCHA</label>
                <div class="captcha-row">
                    <img id="captchaImg"
                         src="<%= request.getContextPath() %>/captcha?ts=<%= System.currentTimeMillis() %>"
                         alt="CAPTCHA image"
                         title="Click to refresh"
                         onclick="refreshCaptcha()"
                         height="50">
                    <br>
                    <span class="captcha-hint">(click image to refresh)</span>
                </div>

                <label>Enter CAPTCHA</label>
                <input type="text" name="captchaInput" autocomplete="off" required>

                <input type="submit" value="Login">
            </form>
        </div>

        <%
            String footer = (String) application.getAttribute("footer");
            footer = footer.replace("{{date}}", new java.util.Date().toString());
            out.print(footer);
        %>

        <script>
            /** reload captcha */
            function refreshCaptcha() {
                document.getElementById('captchaImg').src =
                    '<%= request.getContextPath() %>/captcha?ts=' + new Date().getTime();
            }
        </script>
    </body>
</html>
