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
public class DeleteUserServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
            
        // 1. Security Check
        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // 2. Retrieve target username
        String targetUsername = request.getParameter("username");
        String adminUser = (String) session.getAttribute("user");

        // Prevent admin from accidentally deleting themselves
        if (targetUsername != null && targetUsername.equals(adminUser)) {
            // Optional: You could set an error message here
            response.sendRedirect(request.getContextPath() + "/views/adminDashboard.jsp");
            return;
        }

        if (targetUsername != null && !targetUsername.isEmpty()) {
            // 3. Call the DAO to execute the delete
            UserDAO userDAO = new UserDAO(getServletContext());
            boolean isDeleted = userDAO.deleteUser(targetUsername);

            // 4. Log the activity
            if (isDeleted) {
                AuditLogDAO auditDAO = new AuditLogDAO();
                auditDAO.logActivity(adminUser, "Deleted user account: " + targetUsername, "DeleteUserServlet");
            }
        }
        
        // 5. Redirect back to the dashboard
        response.sendRedirect(request.getContextPath() + "/views/adminDashboard.jsp");
    }
}