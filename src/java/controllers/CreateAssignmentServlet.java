package controllers;

import dao.AssignmentDAO;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class CreateAssignmentServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String courseCode = request.getParameter("courseCode");
        String title = request.getParameter("assignmentTitle");
        String deadline = request.getParameter("deadline");
        String description = request.getParameter("description");

        AssignmentDAO dao = new AssignmentDAO();
        boolean success = dao.createAssignment(courseCode, title, deadline, description);

        // Respond with JSON instead of redirect so AJAX can handle it
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().print("{\"success\":" + success + "}");
        response.getWriter().flush();
    }
}