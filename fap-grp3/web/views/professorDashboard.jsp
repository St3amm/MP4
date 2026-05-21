<%-- 
    Document   : professorDashboard
    Created on : 05 16, 26, 8:41:10 PM
    Author     : Arjianna Rane T. Elento
--%>

<%@page contentType="text/html" pageEncoding="UTF-8" errorPage="/error/error_session.jsp" %>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    HttpSession activeSession = request.getSession(false);
    
    if (activeSession == null || activeSession.getAttribute("role") == null || !"PROFESSOR".equals(activeSession.getAttribute("role"))) {
         if (activeSession != null) {
            activeSession.invalidate();
        }
        throw new exceptions.InvalidSessionException("Unauthorized access. Please login first.");
    }
%>
<!DOCTYPE HTML>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Professor Dashboard</title>
    </head>
    <body>
        <jsp:include page="header.jsp"/>
        <h1>Welcome, <%= activeSession.getAttribute("user") %>!</h1>
        <jsp:include page="footer.jsp"/>
    </body>
</html>
