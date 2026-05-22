<%-- 
    Document   : errorGeneric
    Created on : 05 16, 26, 9:38:42 PM
    Author     : Arjianna Rane T. Elento
--%>

<%@page contentType="text/html" pageEncoding="UTF-8" isErrorPage="true"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Internal Error - System Malfunction</title>
        <link rel="stylesheet" type="text/css" href="<%= request.getContextPath()%>/css/error.css">
    </head>
    <body>
        <jsp:include page="/views/header.jsp"/>

        <div class="error-container">
            <div class="error-glass-card">
                
                <div class="error-code-badge">500</div>
                <h2 class="error-title">System Malfunction</h2>
                
                <p class="error-description">
                    An internal error has occurred while processing your request. 
                    Please try again later.
                    <br><br>
                    <strong>Error Details:</strong> 
                    <%= exception != null ? exception.toString() : "Internal Server Error (500)"%>
                </p>
                
                <form action="<%= request.getContextPath()%>/views/index.jsp" method="GET">
                    <button type="submit" class="btn-return" style="border: none; cursor: pointer; font-family: inherit;">
                        Return to Login
                    </button>
                </form>
                
            </div>
        </div>

    </body>
</html>