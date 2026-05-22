<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // 1. Grab the current session safely without creating a new one
    HttpSession currentSession = request.getSession(false);
    String roleStr = "GUEST"; // Default value

    // 2. Check if the session exists AND if the attribute has actually been set
    if (currentSession != null && currentSession.getAttribute("role") != null) {
        roleStr = (String) currentSession.getAttribute("role");
    }

    // Dynamically retrieve the application title parameter from your web.xml
    String appTitle = config.getServletContext().getInitParameter("appTitle");
%>
<link rel="stylesheet" type="text/css" href="<%= request.getContextPath()%>/css/border.css">
<header>
    <!-- app title -->
    <div>
        <h3><%= appTitle %></h3>
    </div>
    
    <!-- role greeting -->
    <div>
        <p>
            Welcome: <%= roleStr %>
        </p>
    </div>
        
    <hr>
</header>