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
    </head>
    <body>
        <jsp:include page="/views/header.jsp"/>
        <h2>Authentication Failed</h2>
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

        <a href="<%= request.getContextPath()%>/views/index.jsp">
            Return to Login
        </a>
    </body>
</html>