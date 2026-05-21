<%-- 
    Document   : errorGeneric
    Created on : 05 16, 26, 9:38:42 PM
    Author     : Arjianna Rane T. Elento
--%>

<%@page contentType="text/html" pageEncoding="UTF-8" isErrorPage="true"%>
<!DOCTYPE html>
<html>
    <head>
        <title>Internal Error</title>
    </head>
    <body>
        <jsp:include page="/views/header.jsp"/>
        <h2>Error Occurred</h2>
        <p>
            An internal error has occurred while processing your request. 
            Please try again later.
            <br><br>
            <strong>Error Details:</strong> <%= exception != null ? exception.toString() : "Internal Server Error (500)"%>
        </p>
        <form action="<%= request.getContextPath()%>/views/index.jsp" method="GET">
            <button type="submit">Return to Login</button>
        </form>
    </body>
</html>