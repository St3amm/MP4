    <%@page contentType="text/html" pageEncoding="UTF-8" isErrorPage="true"%>
    <!DOCTYPE html>
    <html>
    <head>
        <title>Session Expired</title>
    </head>
    <body>
        <jsp:include page="/views/header.jsp"/>
        <h2>403 - Forbidden</h2>
        <p class="error-description">
            An unauthorized access attempt was detected. You must be logged in with 
            the correct permissions to view this dashboard.
            <br><br>
            <strong>Error Details:</strong> <%= exception != null ? exception.getMessage() : "Session is invalid or expired."%>
        </p>
        <a href="<%= request.getContextPath()%>/views/index.jsp">
            Return to Login
        </a>
    </body>
    </html>