/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controllers;

import dao.UserDAO;
import dao.AuditLogDAO;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 *
 * @author bryan flores
 */
public class AddUserServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
            
        // 1. Security Check: Ensure only Admins can perform this action
        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // 2. Retrieve form data
        String newUsername = request.getParameter("username");
        String newPassword = request.getParameter("password");
        String newRole = request.getParameter("role");
        String adminUser = (String) session.getAttribute("user");

        if (newUsername != null && newPassword != null && newRole != null) {
            // 3. Call the DAO to execute the insert
            UserDAO userDAO = new UserDAO(getServletContext());
            boolean isCreated = userDAO.registerUser(newUsername.trim(), newPassword, newRole.toUpperCase());

            // 4. Log the activity if successful
            if (isCreated) {
                AuditLogDAO auditDAO = new AuditLogDAO();
                auditDAO.logActivity(adminUser, "Created new user: " + newUsername, "AddUserServlet");
            }
        }
        
        // 5. Redirect back to the dashboard (the JSP will automatically fetch the updated list)
        response.sendRedirect(request.getContextPath() + "/views/adminDashboard.jsp");
    }
}
