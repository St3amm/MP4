<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.Random"%>
<!DOCTYPE html>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    String captchaChars = config.getServletContext().getInitParameter("captchaAlphabet");
    String lengthParam = config.getServletContext().getInitParameter("captchaLength");

    int length = 5;
    try {
        length = Integer.parseInt(lengthParam);
    } catch (Exception ignored) {
    }

    if (captchaChars == null || captchaChars.isEmpty()) {
        captchaChars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
    }

    StringBuilder initialCaptcha = new StringBuilder();
    Random rand = new Random();
    for (int i = 0; i < length; i++) {
        initialCaptcha.append(captchaChars.charAt(rand.nextInt(captchaChars.length())));
    }

    session.setAttribute("captcha", initialCaptcha.toString());
%>
<html>
    <head>
        <title>System Login</title>
        <link rel="stylesheet" type="text/css" href="<%= request.getContextPath()%>/css/index.css">
    </head>
    <body>
        <div class="starfield-matrix" id="starfieldField"></div>

        <jsp:include page="/views/header.jsp"/>

        <div class="login-viewport-wrapper">
            
            <h2>System Login</h2>

            <form action="<%= request.getContextPath()%>/CaptchaServlet" method="POST">
                <div>
                    <label>Username:</label>
                    <input type="text" name="username" value="<%= request.getParameter("username") != null ? request.getParameter("username") : ""%>" required>
                </div>

                <div>
                    <label>Password:</label>
                    <input type="password" name="password" required>
                </div>

                <%-- Error Feedback Section --%>
                <%
                    String captchaErr = (String) session.getAttribute("captchaError");
                    if (captchaErr != null) {
                %>
                <div style="color: red">
                    <%= captchaErr%>
                </div>
                <%
                        session.removeAttribute("captchaError");
                    }
                %>

                <%
                    String loginError = (String) request.getAttribute("loginError");
                    if (loginError != null) {
                %>
                <div style="color: red; margin: 10px 0; font-weight: bold;">
                    <%= loginError%>
                </div>
                <% }%>

                <div class="captcha-container" style="margin: 15px 0; display: flex; align-items: center; gap: 10px;">
                    <span id="captchaText"
                          style="font-family: 'Courier New', Courier, monospace;
                          font-weight: bold;
                          font-size: 24px;
                          background: #e3e3e3;
                          padding: 5px 15px;
                          letter-spacing: 5px;
                          border-radius: 4px;
                          border: 1px dashed #999;
                          user-select: none;">
                        <%= session.getAttribute("captcha")%>
                    </span>

                    <button type="button" onclick="refreshCaptcha()" style="padding: 5px 10px; cursor: pointer;">
                        🔄 Refresh
                    </button>
                </div>

                <div style="margin-bottom: 15px;">
                    <label style="display: block; margin-bottom: 5px;">
                        Type the characters shown above:
                    </label>
                    <input type="text" name="userInput" autocomplete="off" required style="width: 150px;">
                </div>

                <button type="submit">Login</button>   
            </form>
            
        </div>

        <jsp:include page="/views/footer.jsp"/>

        <script>
            function refreshCaptcha() {
                fetch('<%= request.getContextPath()%>/CaptchaGeneratorServlet')
                        .then(response => response.text())
                        .then(data => {
                            document.getElementById("captchaText").innerText = data.trim();
                        })
                        .catch(err => console.error("Error updating verification token visual:", err));
            }

            // Subdued Star Ambient Generation Module
            function buildAmbientStarfield() {
                const container = document.getElementById('starfieldField');
                const starDensityCount = 60;

                for (let i = 0; i < starDensityCount; i++) {
                    const star = document.createElement('div');
                    star.className = 'ambient-star';
                    
                    star.style.left = (Math.random() * 100) + 'vw';
                    star.style.top = (Math.random() * 100) + 'vh';
                    
                    const dimensions = (Math.random() * 1.3 + 0.5) + 'px';
                    star.style.width = dimensions;
                    star.style.height = dimensions;
                    
                    star.style.animationDelay = (Math.random() * 6) + 's';
                    star.style.animationDuration = (Math.random() * 4 + 4) + 's';
                    
                    container.appendChild(star);
                }
            }

            // Occasional Background Water Ripple Module
            window.addEventListener('click', function(e) {
                // Ignore interactive form controls entirely
                if (e.target.matches('input, select, button, a, textarea')) return;
                
                let wave = document.createElement('div');
                wave.className = 'bg-water-ripple';
                wave.style.left = e.pageX + 'px';
                wave.style.top = e.pageY + 'px';
                document.body.appendChild(wave);
                
                setTimeout(() => wave.remove(), 1400);
            });

            document.addEventListener('DOMContentLoaded', buildAmbientStarfield);
        </script>
    </body>
</html>