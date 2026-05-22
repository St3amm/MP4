/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controllers;

import dao.CourseDAO;
import models.Course;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 *
 * @author bryan flores
 */
public class UpdateCourseServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        
        if (idStr == null || idStr.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/views/adminDashboard.jsp");
            return;
        }
        
        try {
            CourseDAO dao = new CourseDAO();
            Course course = dao.getCourseById(Integer.parseInt(idStr));
            
            request.setAttribute("course", course);
            request.getRequestDispatcher("/views/editCourse.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/views/adminDashboard.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 1. Extract values as safe Strings first
        String courseIdStr = request.getParameter("courseId");
        String code = request.getParameter("courseCode");
        String name = request.getParameter("courseName");
        String desc = request.getParameter("description");
        String profIdStr = request.getParameter("professorId");
        String isHiddenStr = request.getParameter("isHidden");

        // 2. Defensive Validation Guard Rails
        if (courseIdStr == null || courseIdStr.trim().isEmpty() || 
            profIdStr == null || profIdStr.trim().isEmpty()) {
            
            System.out.println("❌ [UpdateCourseServlet Critical Error]: Received a null or missing numeric field!");
            System.out.println("-> courseId value string: " + courseIdStr);
            System.out.println("-> professorId value string: " + profIdStr);
            
            response.sendRedirect(request.getContextPath() + "/views/adminDashboard.jsp?error=missingFields");
            return;
        }

        try {
            // 3. Safe Parsing
            int id = Integer.parseInt(courseIdStr.trim());
            int profId = Integer.parseInt(profIdStr.trim());
            boolean isHidden = Boolean.parseBoolean(isHiddenStr);

            // 4. Update the Database records
            Course updatedCourse = new Course(id, code, name, desc, profId, isHidden);
            CourseDAO dao = new CourseDAO();
            dao.updateCourse(updatedCourse); 

        } catch (NumberFormatException e) {
            System.out.println("❌ [UpdateCourseServlet Crash]: String parsing failed inside the numbers wrapper.");
            e.printStackTrace();
        }

        // 5. Route seamlessly back to dashboard
        response.sendRedirect(request.getContextPath() + "/views/adminDashboard.jsp");
    }
}