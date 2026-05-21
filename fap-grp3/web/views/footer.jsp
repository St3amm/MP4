<%@page contentType="text/html" pageEncoding="UTF-8"%>
<link rel="stylesheet" type="text/css" href="<%= request.getContextPath()%>/css/styles.css">
<hr>
<div id="appFooter">
    <%
        HttpSession currentSession = request.getSession(false);
        if (currentSession != null && currentSession.getAttribute("role") != null) {
    %>
        <!-- Logout Button (Only visible to authenticated dashboard users) -->
        <form action="<%= request.getContextPath() %>/LogoutServlet" method="POST" style="margin: 0;">
            <button type="submit">
                Logout
            </button>
        </form>
    <% 
        } 
    %>
</div>