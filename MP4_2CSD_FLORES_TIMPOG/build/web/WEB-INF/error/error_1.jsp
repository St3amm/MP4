<%-- 
    Document   : error_1
    Created on : 02 22, 26, 6:29:31 PM
    Author     : bryan flores
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Error 1</title>
        <link rel="stylesheet" href="<%=request.getContextPath()%>/CSS/index-style.css">
    </head>
    <body>
        <%= application.getAttribute("header")%>

            <div class="container">
                <h3 style="text-align:center;">Username not found / Password blank or incorrect.</h3>
                <a href="javascript:history.back()">Go Back</a>
            </div>

        <%
            String footer = (String) application.getAttribute("footer");
            footer = footer.replace("{{date}}", new java.util.Date().toString());
            out.print(footer);
        %>
    </body>
</html>
