package dao;

import config.MySQLConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class AssignmentDAO {

    public boolean createAssignment(String courseCode, String title, String deadline, String description) {
        // Query matches your specific table columns: course_id, title, description, due_date
        String query = "INSERT INTO assignments (course_id, title, description, due_date) "
                + "SELECT course_id, ?, ?, ? FROM courses WHERE course_code = ?";

        try (Connection conn = MySQLConnection.getConnection();
                PreparedStatement pstmt = conn.prepareStatement(query)) {

            pstmt.setString(1, title);
            pstmt.setString(2, description);
            // Replace 'T' with space to make it compatible with SQL DATETIME/DATE formats
            pstmt.setString(3, deadline.replace("T", " "));
            pstmt.setString(4, courseCode);

            return pstmt.executeUpdate() > 0;

        } catch (Exception e) {
            System.err.println("[AssignmentDAO Create Error]: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    public List<Map<String, String>> getAssignmentsByCourse(String courseCode) {
        List<Map<String, String>> assignments = new ArrayList<>();
        // Query updated to select 'due_date' instead of 'deadline'
        String query = "SELECT a.assignment_id, a.title, a.due_date, a.description "
                + "FROM assignments a "
                + "JOIN courses c ON a.course_id = c.course_id "
                + "WHERE c.course_code = ? ORDER BY a.due_date ASC";

        try (Connection conn = MySQLConnection.getConnection();
                PreparedStatement pstmt = conn.prepareStatement(query)) {

            pstmt.setString(1, courseCode);

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Map<String, String> assignment = new HashMap<>();
                    assignment.put("id", String.valueOf(rs.getInt("assignment_id")));
                    assignment.put("title", rs.getString("title"));
                    assignment.put("deadline", rs.getString("due_date")); // Maps to due_date column
                    assignment.put("description", rs.getString("description"));
                    assignments.add(assignment);
                }
            }
        } catch (Exception e) {
            System.err.println("[AssignmentDAO Fetch Error]: " + e.getMessage());
        }
        return assignments;
    }
    
    public boolean deleteAssignment(int assignmentId) {
    String query = "DELETE FROM assignments WHERE assignment_id = ?";
    try (Connection conn = MySQLConnection.getConnection();
         PreparedStatement pstmt = conn.prepareStatement(query)) {
        pstmt.setInt(1, assignmentId);
        return pstmt.executeUpdate() > 0;
    } catch (Exception e) {
        System.err.println("[AssignmentDAO Delete Error]: " + e.getMessage());
        return false;
    }
}

    public List<Map<String, String>> getSubmissionsByAssignment(int assignmentId) {
        List<Map<String, String>> submissions = new ArrayList<>();
        String query = "SELECT s.student_id, s.full_name, sub.submitted_at, sub.file_path, "
                + "sub.submission_id, sub.status, sub.file_name, "
                + "g.grade, g.remarks "
                + "FROM submissions sub "
                + "JOIN students s ON sub.student_id = s.student_id "
                + "LEFT JOIN grades g ON g.student_id = sub.student_id " // LEFT JOIN so ungraded rows still appear
                + "AND g.assignment_id = sub.assignment_id "
                + "WHERE sub.assignment_id = ? "
                + "ORDER BY sub.submitted_at DESC";

        try (Connection conn = MySQLConnection.getConnection();
                PreparedStatement pstmt = conn.prepareStatement(query)) {
            pstmt.setInt(1, assignmentId);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Map<String, String> sub = new HashMap<>();
                    sub.put("submissionId", String.valueOf(rs.getInt("submission_id")));
                    sub.put("studentId", String.valueOf(rs.getInt("student_id")));
                    sub.put("fullName", rs.getString("full_name"));
                    sub.put("submittedAt", rs.getString("submitted_at"));
                    sub.put("filePath", rs.getString("file_path"));
                    sub.put("fileName", rs.getString("file_name"));
                    sub.put("status", rs.getString("status"));
                    // Will be null string if not yet graded — handle safely
                    sub.put("grade", rs.getString("grade") != null ? rs.getString("grade") : "");
                    sub.put("remarks", rs.getString("remarks") != null ? rs.getString("remarks") : "");
                    submissions.add(sub);
                }
            }
        } catch (Exception e) {
            System.err.println("[AssignmentDAO Submissions Fetch Error]: " + e.getMessage());
        }
        return submissions;
    }
    
    public boolean gradeSubmission(int submissionId, int studentId, int assignmentId,
            double grade, String remarks, int professorId) {

        // ON DUPLICATE KEY UPDATE handles re-grading gracefully
        String upsertGrade
                = "INSERT INTO grades (student_id, assignment_id, grade, remarks, graded_by) "
                + "VALUES (?, ?, ?, ?, ?) "
                + "ON DUPLICATE KEY UPDATE grade = VALUES(grade), remarks = VALUES(remarks), graded_by = VALUES(graded_by)";

        String updateStatus = "UPDATE submissions SET status = 'GRADED' WHERE submission_id = ?";

        try (Connection conn = MySQLConnection.getConnection()) {
            conn.setAutoCommit(false);

            try (PreparedStatement pstmt = conn.prepareStatement(upsertGrade)) {
                pstmt.setInt(1, studentId);
                pstmt.setInt(2, assignmentId);
                pstmt.setDouble(3, grade);
                pstmt.setString(4, remarks);
                pstmt.setInt(5, professorId);
                pstmt.executeUpdate();
            }

            try (PreparedStatement pstmt = conn.prepareStatement(updateStatus)) {
                pstmt.setInt(1, submissionId);
                pstmt.executeUpdate();
            }

            conn.commit();
            return true;

        } catch (Exception e) {
            System.err.println("[AssignmentDAO gradeSubmission Error]: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
}
