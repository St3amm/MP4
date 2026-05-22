<%@page contentType="text/html" pageEncoding="UTF-8" isErrorPage="true"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>404 - Not Found</title>
        <link rel="stylesheet" type="text/css" href="<%= request.getContextPath()%>/css/error.css">
    </head>
    <body>
        <jsp:include page="/views/header.jsp"/>

        <div class="error-container">
            <div class="error-glass-card">
                
                <div class="error-code-badge">404</div>
                <h2 class="error-title">Signal Lost in the Depths</h2>
                
                <p class="error-description">
                    The page you are looking for might have been removed, had its name changed, 
                    or is temporarily unavailable.
                    <br><br>
                    <strong>Error Details:</strong> The requested resource was not found on this server.
                </p>
                
                <a href="<%= request.getContextPath()%>/views/index.jsp" class="btn-return">
                    Return to Login
                </a>
                
            </div>
        </div>

    </body>
</html>