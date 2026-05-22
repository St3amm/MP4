package controllers;

import dao.CourseDAO;
import models.Course;
import exceptions.InvalidSessionException;

import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class ProfessorDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        HttpSession activeSession = request.getSession(false);

        if (activeSession == null || activeSession.getAttribute("role") == null || !"PROFESSOR".equals(activeSession.getAttribute("role"))) {
            if (activeSession != null) {
                activeSession.invalidate();
            }
            throw new exceptions.InvalidSessionException("Unauthorized access. Please login first.");
        }


        try {
            // 1. Get the username and user_id from the session
            String username = (String) activeSession.getAttribute("user");
            dao.UserDAO userDAO = new dao.UserDAO(getServletContext());
            models.User currentUser = userDAO.getUserByUsername(username);

            // 2. Fetch the MySQL professor_id dynamically!
            int currentProfessorId = -1;
            if (currentUser != null) {
                dao.ProfessorDAO profDAO = new dao.ProfessorDAO();
                currentProfessorId = profDAO.getProfessorIdByUserId(currentUser.getUserId());
                activeSession.setAttribute("professorId", currentProfessorId);
            }

            // 3. Fetch their courses
            CourseDAO courseDAO = new CourseDAO();
            List<Course> managedCourses = courseDAO.getCoursesByProfessorId(currentProfessorId);
            
            for (Course course : managedCourses) {
                int count = courseDAO.getEnrollmentCount(course.getCourseId());
                course.setStudentCount(count);
            }
            
            System.out.println("DEBUG: Servlet fetched " + managedCourses.size() + " courses for Professor ID: " + currentProfessorId);

            // Bind the data to the request object
            request.setAttribute("managedCourses", managedCourses);

            // Forward to your JSP
            request.getRequestDispatcher("/views/professorDashboard.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/error/errorGeneric.jsp");
        }
    }
}