<%@page contentType="text/html" pageEncoding="UTF-8" isErrorPage="true"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Session Expired</title>
        <link rel="stylesheet" type="text/css" href="<%= request.getContextPath()%>/css/error.css">
    </head>
    <body>
        <jsp:include page="/views/header.jsp"/>

        <div class="error-container">
            <div class="error-glass-card">
                
                <div class="error-code-badge">403</div>
                <h2 class="error-title">Forbidden</h2>
                
                <p class="error-description">
                    An unauthorized access attempt was detected. You must be logged in with 
                    the correct permissions to view this dashboard.
                    <br><br>
                    <strong>Error Details:</strong> 
                    <%= exception != null ? exception.getMessage() : "Session is invalid or expired."%>
                </p>
                
                <a href="<%= request.getContextPath()%>/views/index.jsp" class="btn-return">
                    Return to Login
                </a>
                
            </div>
        </div>

    </body>
</html>