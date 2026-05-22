<%-- 
    Document   : error_auth
    Created on : 05 17, 26, 12:54:17 AM
    Author     : Arjianna Rane T. Elento
--%>

<%@page contentType="text/html" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Authentication Error</title>
        <link rel="stylesheet" type="text/css" href="<%= request.getContextPath()%>/css/error.css">
    </head>
    <body>
        <jsp:include page="/views/header.jsp"/>

        <div class="error-container">
            <div class="error-glass-card">
                
                <div class="error-code-badge">401</div>
                <h2 class="error-title">Authentication Failed</h2>
                
                <p class="error-description">
                    Unable to verify your account credentials. Please try logging in again.
                    <br><br>
                    <strong>Error Details:</strong> 
                    <%
                        String authError = (String) request.getAttribute("authError");

                        if (authError != null) {
                            out.print(authError);
                        } else {
                            out.print("Authentication failed.");
                        }
                    %>
                </p>

                <a href="<%= request.getContextPath()%>/views/index.jsp" class="btn-return">
                    Return to Login
                </a>
                
            </div>
        </div>

    </body>
</html>