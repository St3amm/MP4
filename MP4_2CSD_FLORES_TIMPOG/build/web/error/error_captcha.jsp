<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>CAPTCHA Failed</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/CSS/index-style.css">
    <style>
        .error-box {
            text-align: center;
            padding: 30px;
            background: #fff3f3;
            border: 1px solid #f5a5a5;
            border-radius: 8px;
            margin-top: 40px;
        }
        .error-box h2 { color: #c0392b; }
        .error-box p  { color: #555; }
        .error-box a  {
            display: inline-block;
            margin-top: 15px;
            padding: 8px 20px;
            background: #3498db;
            color: white;
            border-radius: 4px;
            text-decoration: none;
        }
        .error-box a:hover { background: #2980b9; }
    </style>
</head>
<body>
    <%= application.getAttribute("header") %>

    <div class="container">
        <div class="error-box">
            <h2>CAPTCHA Verification Failed</h2>
            <p>
                You have exceeded the maximum number of CAPTCHA attempts (3).
                <br>Your session has been terminated for security reasons.
            </p>
            <a href="<%= request.getContextPath() %>/index.jsp">Try Again</a>
        </div>
    </div>

    <%
        String footer = (String) application.getAttribute("footer");
        footer = footer.replace("{{date}}", new java.util.Date().toString());
        out.print(footer);
    %>
</body>
</html>
