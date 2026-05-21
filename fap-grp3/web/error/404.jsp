<%@page contentType="text/html" pageEncoding="UTF-8" isErrorPage="true"%>
<!DOCTYPE html>
<html>
    <head>
        <title>Page Not Found</title>
    </head>
    <body>
        <jsp:include page="/views/header.jsp"/>
        <h2>404 - Not Found</h2>
        <p class="error-description">
            The page you are looking for might have been removed, had its name changed, 
            or is temporarily unavailable.
            <br><br>
            <strong>Error Details:</strong> The requested resource was not found on this server.
        </p>
        <a href="<%= request.getContextPath()%>/views/index.jsp">
            Return to Login
        </a>
    </body>
</html>