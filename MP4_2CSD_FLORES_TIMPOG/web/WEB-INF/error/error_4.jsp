<%-- 
    Document   : error_4
    Created on : 02 28, 26, 3:37:59 PM
    Author     : MAHPREND
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Error 4</title>
        <link rel="stylesheet" href="<%=request.getContextPath()%>/CSS/index-style.css">
    </head>
    <body>
        <%= application.getAttribute("header")%>

            <div class="container">
                <h3 style="text-align:center;">Error 404: URL not found.</h3>
                <a href="javascript:history.back()">Go Back</a>
            </div>

        <%
            String footer = (String) application.getAttribute("footer");
            footer = footer.replace("{{date}}", new java.util.Date().toString());
            out.print(footer);
        %>
    </body>
</html>
