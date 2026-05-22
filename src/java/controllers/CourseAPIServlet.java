package controllers;

import dao.AssignmentDAO;
import dao.EnrollmentDAO;
import dao.CourseDAO;
import dao.GradeDAO;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import models.Course;

public class CourseAPIServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        String courseCode = request.getParameter("courseCode");
        EnrollmentDAO dao = new EnrollmentDAO();
        
        // Configure response to send pure JSON text back to the browser
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        if ("fetch".equals(action)) {
            List<Map<String, String>> roster = dao.getEnrolledStudents(courseCode);
            
            // Manually build JSON array string
            StringBuilder json = new StringBuilder("[");
            for (int i = 0; i < roster.size(); i++) {
                Map<String, String> s = roster.get(i);
                json.append("{\"studentId\":\"").append(s.get("studentId")).append("\",");
                json.append("\"fullName\":\"").append(s.get("fullName")).append("\",");
                json.append("\"enrolledDate\":\"").append(s.get("enrolledDate")).append("\"}");
                if (i < roster.size() - 1) json.append(",");
            }
            json.append("]");
            out.print(json.toString());
            
        } else if ("enroll".equals(action)) {
            String studentName = request.getParameter("studentName");
            boolean success = dao.enrollStudent(studentName, courseCode);
            out.print("{\"success\":" + success + "}");
            
        } else if ("unenroll".equals(action)) {
            int studentId = Integer.parseInt(request.getParameter("studentId"));
            boolean success = dao.unenrollStudent(studentId, courseCode);
            out.print("{\"success\":" + success + "}");
        }
        else if ("fetchAssignments".equals(action)) {
            AssignmentDAO assignmentDao = new AssignmentDAO();
            List<Map<String, String>> list = assignmentDao.getAssignmentsByCourse(courseCode);

            // DEBUG: Print to server console to see if the list is empty
            System.out.println("DEBUG: Found " + list.size() + " assignments for code: " + courseCode);

            StringBuilder json = new StringBuilder("[");
            for (int i = 0; i < list.size(); i++) {
                Map<String, String> a = list.get(i);
                json.append("{\"id\":\"").append(a.get("id")).append("\",");
                json.append("\"title\":\"").append(a.get("title")).append("\",");
                json.append("\"deadline\":\"").append(a.get("deadline")).append("\",");
                json.append("\"description\":\"").append(a.get("description")).append("\"}");
                if (i < list.size() - 1) {
                    json.append(",");
                }
            }
            json.append("]");
            out.print(json.toString());
        }else if ("deleteAssignment".equals(action)) {
            int assignmentId = Integer.parseInt(request.getParameter("assignmentId"));
            AssignmentDAO assignmentDao = new AssignmentDAO();
            boolean success = assignmentDao.deleteAssignment(assignmentId);
            out.print("{\"success\":" + success + "}");
        } else if ("fetchSubmissions".equals(action)) {
            int assignmentId = Integer.parseInt(request.getParameter("assignmentId"));
            AssignmentDAO assignmentDao = new AssignmentDAO();
            List<Map<String, String>> subs = assignmentDao.getSubmissionsByAssignment(assignmentId);
            StringBuilder json = new StringBuilder("[");
            for (int i = 0; i < subs.size(); i++) {
                Map<String, String> sub = subs.get(i);
                json.append("{\"submissionId\":\"").append(sub.get("submissionId")).append("\",");
                json.append("\"studentId\":\"").append(sub.get("studentId")).append("\",");
                json.append("\"fullName\":\"").append(escapeJson(sub.get("fullName"))).append("\",");
                json.append("\"submittedAt\":\"").append(sub.get("submittedAt")).append("\",");
                json.append("\"filePath\":\"").append(escapeJson(sub.get("filePath"))).append("\",");
                json.append("\"status\":\"").append(escapeJson(sub.get("status"))).append("\",");
                json.append("\"fileName\":\"").append(escapeJson(sub.get("fileName"))).append("\",");
                json.append("\"grade\":\"").append(escapeJson(sub.get("grade"))).append("\",");      // ADD
                json.append("\"remarks\":\"").append(escapeJson(sub.get("remarks"))).append("\"}"); // ADD
                if (i < subs.size() - 1) {
                    json.append(",");
                }
            }
            json.append("]");
            out.print(json.toString());
        } else if ("gradeSubmission".equals(action)) {
            int subId = Integer.parseInt(request.getParameter("submissionId"));
            int studentId = Integer.parseInt(request.getParameter("studentId"));
            int assignmentId = Integer.parseInt(request.getParameter("assignmentId"));
            double grade = Double.parseDouble(request.getParameter("grade"));
            String remarks = request.getParameter("remarks");

            // Get professorId safely from session
            Object profIdObj = request.getSession().getAttribute("professorId");

            int profId = (profIdObj instanceof Integer)
                    ? (Integer) profIdObj
                    : Integer.parseInt(profIdObj.toString());

            if (profId == -1) {
                out.print("{\"success\":false, \"message\":\"Professor ID could not be resolved\"}");
                return;
            }
            
            AssignmentDAO assignmentDao = new AssignmentDAO();
            boolean success = assignmentDao.gradeSubmission(subId, studentId, assignmentId, grade, remarks, profId);
            out.print("{\"success\":" + success + "}");
        }else if ("fetchCourseDetails".equals(action)) {
            Course course = new CourseDAO().getCourseByCode(courseCode);
            if (course != null) {
                out.print("{\"description\":\"" + escapeJson(course.getDescription()) + "\"}");
            } else {
                out.print("{\"description\":\"\"}");
            }
        } else if ("updateCourse".equals(action)) {
            String description = request.getParameter("description");
            boolean success = new CourseDAO().updateCourseDescription(courseCode, description);
            out.print("{\"success\":" + success + "}");
        } else if ("fetchGrades".equals(action)) {
            String semester = request.getParameter("semester");
            if (semester == null || semester.isEmpty()) {
                semester = "1st";
            }
            GradeDAO gradeDao = new GradeDAO();
            List<Map<String, String>> grades = gradeDao.getGradesByCourse(courseCode, semester);
            StringBuilder json = new StringBuilder("[");
            for (int i = 0; i < grades.size(); i++) {
                Map<String, String> g = grades.get(i);
                json.append("{")
                        .append("\"studentId\":\"").append(escapeJson(g.get("studentId"))).append("\",")
                        .append("\"fullName\":\"").append(escapeJson(g.get("fullName"))).append("\",")
                        .append("\"prelim\":\"").append(escapeJson(g.get("prelim"))).append("\",")
                        .append("\"finalGrade\":\"").append(escapeJson(g.get("finalGrade"))).append("\",")
                        .append("\"remarks\":\"").append(escapeJson(g.get("remarks"))).append("\",")
                        .append("\"semester\":\"").append(escapeJson(g.get("semester"))).append("\"")
                        .append("}");
                if (i < grades.size() - 1) {
                    json.append(",");
                }
            }
            json.append("]");
            out.print(json.toString());

        } else if ("saveGrade".equals(action)) {
            int studentId = Integer.parseInt(request.getParameter("studentId"));
            String semester = request.getParameter("semester");
            String prelimStr = request.getParameter("prelim");
            String finalStr = request.getParameter("finalGrade");
            String remarks = request.getParameter("remarks");

            Double prelim = (prelimStr != null && !prelimStr.isEmpty()) ? Double.parseDouble(prelimStr) : null;
            Double finalGrade = (finalStr != null && !finalStr.isEmpty()) ? Double.parseDouble(finalStr) : null;

            Object profIdObj = request.getSession().getAttribute("professorId");
            int profId = (profIdObj instanceof Integer)
                    ? (Integer) profIdObj
                    : Integer.parseInt(profIdObj.toString());

            GradeDAO gradeDao = new GradeDAO();
            boolean success = gradeDao.saveGrade(studentId, courseCode, semester, prelim, finalGrade, remarks, profId);
            out.print("{\"success\":" + success + "}");
        }
        
        out.flush();
    }
    
    private String escapeJson(String value) {
    if (value == null) return "";
    return value.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r");
}
}