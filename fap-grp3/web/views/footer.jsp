<%@page contentType="text/html" pageEncoding="UTF-8"%>
<link rel="stylesheet" type="text/css" href="<%= request.getContextPath()%>/css/border.css">

<div id="appFooter">
    <div class="footer-text">
        Ripple by Active Learning Inc.
    </div>

    <%
        HttpSession currentSession = request.getSession(false);
        if (currentSession != null && currentSession.getAttribute("role") != null) {
    %>
        <div class="footer-action-toolbar">
            
            <form action="${pageContext.request.contextPath}/LogoutServlet" method="POST" style="margin: 0; padding: 0; display: inline-block;">
                <button type="submit" class="logout-action-btn">Logout</button>
            </form>
            
        </div>
    <% 
        } 
    %>
</div>