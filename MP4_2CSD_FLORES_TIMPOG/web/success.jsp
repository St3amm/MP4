<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*"%>
<%@page import="util.AppLogger"%>
<%@page import="java.util.logging.Logger"%>
<%@page import="util.EncryptionUtil"%>
<%@page session="false"%>

<%
    HttpSession sess = request.getSession(false);

    // Logout handler
    if (request.getParameter("logout") != null) {
        if (sess != null) {
            sess.invalidate();
        }
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }

    String username = (String) sess.getAttribute("username");
    String role = (String) sess.getAttribute("role");

    String dbURL = (String) application.getAttribute("dbURL");
    String dbUser = (String) application.getAttribute("dbUser");
    String dbPassword = (String) application.getAttribute("dbPassword");

    ServletContext ctx = getServletContext();
    Logger log = AppLogger.getLogger(getServletContext().getRealPath("/"));

    String message = null;
    String messageType = null;

    String editUser = request.getParameter("editUser");
%>

<!DOCTYPE html>
<html>
<head>
    <title>Dashboard</title>
    <link rel="stylesheet" href="CSS/success-style.css">
</head>

<body>

<%= application.getAttribute("header") %>

<div class="container">

    <h3>Welcome, <%= username %>!</h3>
    <p>Your Role: <b><%= role.toUpperCase() %></b></p>

    <hr>

<%
    Connection con = null;
    Statement stmt = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        con = DriverManager.getConnection(dbURL, dbUser, dbPassword);

        // GUEST VIEW
        if (role.equalsIgnoreCase("guest")) {

            ps = con.prepareStatement(
                "SELECT username, role, password FROM USER_INFO WHERE username = ?"
            );

            ps.setString(1, username);
            rs = ps.executeQuery();

            if (rs.next()) {

                String encryptedDbPass = rs.getString("password");
                String secretKey = ctx.getInitParameter("secretKey");
                String cipherAlgorithm = ctx.getInitParameter("cipherAlgorithm");

                String decryptedPass = EncryptionUtil.decrypt(
                    encryptedDbPass,
                    secretKey,
                    cipherAlgorithm
                );
%>

                <p><b>Username:</b> <%= rs.getString("username") %></p>
                <p><b>Password:</b> <%= decryptedPass %></p>
                <p><b>Role:</b> <%= rs.getString("role") %></p>

                <br>

                <div style="display:flex; justify-content:space-between; width:100%;">
                    <form action="<%= request.getContextPath()%>/report" method="post">
                        <input type="submit" value="Download Report" style="background-color:#28a745;">
                    </form>

                    <form method="post">
                        <input type="hidden" name="logout" value="true">
                        <input type="submit" value="Logout">
                    </form>
                </div>

<%
            }
        }

        // =====================
        // ADMIN VIEW
        // =====================
        else if (role.equalsIgnoreCase("admin")) {

            String action = request.getParameter("action");

            // INSERT
            if ("insert".equals(action)) {

                String newUser = request.getParameter("newUser");
                String newPass = request.getParameter("newPass");
                String newRole = request.getParameter("newRole");

                if (newUser != null && newPass != null && newRole != null &&
                    !newUser.trim().isEmpty() &&
                    !newPass.trim().isEmpty() &&
                    (newRole.equals("admin") || newRole.equals("guest"))) {

                    String secretKey = application.getInitParameter("secretKey");
                    String cipherAlgorithm = application.getInitParameter("cipherAlgorithm");

                    String encryptedPass =
                        EncryptionUtil.encrypt(newPass, secretKey, cipherAlgorithm);

                    ps = con.prepareStatement(
                        "INSERT INTO USER_INFO (username, password, role) VALUES (?, ?, ?)"
                    );

                    ps.setString(1, newUser);
                    ps.setString(2, encryptedPass);
                    ps.setString(3, newRole);
                    ps.executeUpdate();

                    message = "User inserted successfully!";
                    messageType = "success";
                } else {
                    message = "Invalid input data!";
                    messageType = "error";
                }
            }

            // DELETE
            if (request.getParameter("delete") != null) {

                String deleteUser = request.getParameter("delete");

                if (!deleteUser.equals(username)) {

                    ps = con.prepareStatement(
                        "DELETE FROM USER_INFO WHERE username = ?"
                    );

                    ps.setString(1, deleteUser);
                    ps.executeUpdate();

                    message = "User deleted successfully!";
                    messageType = "success";

                } else {
                    message = "You cannot delete your own account!";
                    messageType = "error";
                }
            }

            // UPDATE
            if (request.getParameter("update") != null) {

                String updateUser = request.getParameter("update");
                String updatedRole = request.getParameter("updatedRole");

                ps = con.prepareStatement(
                    "UPDATE USER_INFO SET role = ? WHERE username = ?"
                );

                ps.setString(1, updatedRole);
                ps.setString(2, updateUser);
                ps.executeUpdate();

                message = "User role updated successfully!";
                messageType = "success";

                if (updateUser.equals(username)) {
                    sess.setAttribute("role", updatedRole);
                    response.sendRedirect("success.jsp");
                    return;
                }
            }
%>

            <!-- MESSAGE -->
            <%
                if (message != null) {
            %>
                <p style="color:<%= messageType.equals("success") ? "green" : "red" %>;">
                    <%= message %>
                </p>
            <%
                }
            %>

            <!-- ACTION BUTTONS -->
            <div style="display:flex; justify-content:space-between; width:100%;">
                <form action="<%= request.getContextPath()%>/report" method="post">
                    <input type="submit" value="Download Report" style="background-color:#28a745;">
                </form>

                <form method="post">
                    <input type="hidden" name="logout" value="true">
                    <input type="submit" value="Logout">
                </form>
            </div>

            <h3>Admin CRUD Panel</h3>

            <form method="post">
                Username: <input type="text" name="newUser" required>
                Password: <input type="password" name="newPass" required>

                Role:
                <select name="newRole">
                    <option value="guest">guest</option>
                    <option value="admin">admin</option>
                </select>

                <input type="hidden" name="action" value="insert">
                <input type="submit" value="Insert User">
            </form>

            <hr>

            <table border="1" width="100%" cellpadding="5">
                <tr>
                    <th>Username</th>
                    <th>Password</th>
                    <th>Role</th>
                    <th>Actions</th>
                </tr>

<%
            stmt = con.createStatement();
            rs = stmt.executeQuery(
                "SELECT username, role, password FROM USER_INFO ORDER BY username"
            );

            while (rs.next()) {

                String encryptedDbPass = rs.getString("password");
                String secretKey = ctx.getInitParameter("secretKey");
                String cipherAlgorithm = ctx.getInitParameter("cipherAlgorithm");

                String decryptedPass = EncryptionUtil.decrypt(
                    encryptedDbPass,
                    secretKey,
                    cipherAlgorithm
                );
%>

                <tr>
                    <td><%= rs.getString("username") %></td>
                    <td><%= decryptedPass %></td>
                    <td><%= rs.getString("role") %></td>

                    <td>
                        <!-- DELETE -->
                        <form method="post" style="display:inline;">
                            <input type="hidden" name="delete" value="<%= rs.getString("username") %>">
                            <input type="submit" value="Delete">
                        </form>

                        <!-- EDIT BUTTON -->
                        <form method="post" style="display:inline;">
                            <input type="hidden" name="editUser" value="<%= rs.getString("username") %>">
                            <input type="submit" value="Edit Role">
                        </form>

                        <!-- SHOW EDIT MODE ONLY WHEN CLICKED -->
                        <%
                            if (rs.getString("username").equals(editUser)) {
                        %>

                        <form method="post" style="margin-top:5px;">

                            <input type="hidden" name="update" value="<%= rs.getString("username") %>">

                            <p>Current Role: <b><%= rs.getString("role") %></b></p>

                            <label>
                                <input type="radio" name="updatedRole" value="guest" required>
                                Guest
                            </label>

                            <label>
                                <input type="radio" name="updatedRole" value="admin" required>
                                Admin
                            </label>

                            <br><br>

                            <input type="submit" value="Save Changes">
                        </form>

                        <%
                            }
                        %>

                    </td>
                </tr>

<%
            }
%>

            </table>

<%
        }

    } catch (Exception e) {
%>

        <p style="color:red;">Database Error: <%= e.getMessage() %></p>

<%
    } finally {
        try {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (stmt != null) stmt.close();
            if (con != null) con.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
%>

</div>

<%
    String footer = (String) application.getAttribute("footer");
    footer = footer.replace("{{date}}", new java.util.Date().toString());
    out.print(footer);
%>

</body>
</html>