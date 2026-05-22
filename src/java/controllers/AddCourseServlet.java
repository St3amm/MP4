/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controllers;

import dao.CourseDAO;
import dao.AuditLogDAO;
import models.Course;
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
public class AddCourseServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        System.out.println("DEBUG: AddCourseServlet has been triggered!");//tests
        
        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String code = request.getParameter("courseCode");
        String name = request.getParameter("courseName");
        String desc = request.getParameter("description");
        String profIdStr = request.getParameter("professorId");
        String adminUser = (String) session.getAttribute("user");

        if (code != null && name != null && profIdStr != null) {
            try {
                int profId = Integer.parseInt(profIdStr);

                // Null-safe trimming to prevent NullPointerExceptions
                String safeCode = code.trim();
                String safeName = name.trim();
                String safeDesc = (desc != null) ? desc.trim() : "";

                Course newCourse = new Course(0, safeCode, safeName, safeDesc, profId, false);

                CourseDAO courseDAO = new CourseDAO();
                boolean isCreated = courseDAO.addCourse(newCourse);

                if (isCreated) {
                    AuditLogDAO auditDAO = new AuditLogDAO();
                    auditDAO.logActivity(adminUser, "Created course record: " + safeCode, "AddCourseServlet");
                    System.out.println("✅ SUCCESS: Course added to database.");
                } else {
                    System.out.println("❌ FAILED: courseDAO.addCourse() returned false. Check database constraints.");
                }
            } catch (NumberFormatException e) {
                System.err.println("❌ ERROR: Invalid Professor ID provided: " + profIdStr);
            } catch (Exception e) {
                System.err.println("❌ ERROR: Unexpected failure in AddCourseServlet.");
                e.printStackTrace();
            }
        } else {
            System.out.println("❌ FAILED: One or more form parameters came back null.");
        }

        response.sendRedirect(request.getContextPath() + "/views/adminDashboard.jsp");
    }
}
