/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controllers;

import dao.CourseDAO;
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
public class ToggleCourseVisibilityServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String courseIdStr = request.getParameter("courseId");
        String currentStatusStr = request.getParameter("currentStatus");
        String adminUser = (String) session.getAttribute("user");

        if (courseIdStr != null && currentStatusStr != null) {
            try {
                int courseId = Integer.parseInt(courseIdStr);
                boolean currentHiddenStatus = Boolean.parseBoolean(currentStatusStr);

                CourseDAO courseDAO = new CourseDAO();
                boolean isUpdated = courseDAO.toggleCourseVisibility(courseId, currentHiddenStatus);

                if (isUpdated) {
                    String actionText = currentHiddenStatus ? "Restored/Unhid" : "Archived/Hid";
                    AuditLogDAO auditDAO = new AuditLogDAO();
                    auditDAO.logActivity(adminUser, actionText + " course instance ID: " + courseId, "ToggleCourseVisibilityServlet");
                }
            } catch (NumberFormatException e) {
                System.err.println("❌ Form formatting mismatch caught.");
            }
        }
        response.sendRedirect(request.getContextPath() + "/views/adminDashboard.jsp");
    }
}
