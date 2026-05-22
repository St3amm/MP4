package dao;

import config.MySQLConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class EnrollmentDAO {

    // 1. Fetch the roster for a specific course
    public List<Map<String, String>> getEnrolledStudents(String courseCode) {
        List<Map<String, String>> roster = new ArrayList<>();

        String query = "SELECT s.student_id, s.full_name, e.enrolled_date "
                + "FROM students s "
                + "JOIN enrollments e ON s.student_id = e.student_id "
                + "JOIN courses c ON e.course_id = c.course_id "
                + "WHERE c.course_code = ?";

        try (Connection conn = MySQLConnection.getConnection();
                PreparedStatement pstmt = conn.prepareStatement(query)) {

            pstmt.setString(1, courseCode);

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Map<String, String> student = new HashMap<>();
                    student.put("studentId", String.valueOf(rs.getInt("student_id")));
                    student.put("fullName", rs.getString("full_name")); // This holds their username right now!
                    student.put("enrolledDate", rs.getString("enrolled_date"));
                    roster.add(student);
                }
            }
        } catch (Exception e) {
            System.err.println("[EnrollmentDAO Fetch Error]: " + e.getMessage());
            e.printStackTrace();
        }
        return roster;
    }

    // 2. Enroll a student using their username/full_name
    public boolean enrollStudent(String searchName, String courseCode) {
        String query = "INSERT INTO enrollments (student_id, course_id) "
                + "SELECT s.student_id, c.course_id FROM students s, courses c "
                + "WHERE (s.full_name = ? OR CAST(s.student_id AS CHAR) = ?) "
                + "AND c.course_code = ? "
                + "AND NOT EXISTS ("
                + "  SELECT 1 FROM enrollments e2 "
                + "  WHERE e2.student_id = s.student_id AND e2.course_id = c.course_id"
                + ")";
        try (Connection conn = MySQLConnection.getConnection();
                PreparedStatement pstmt = conn.prepareStatement(query)) {
            pstmt.setString(1, searchName);
            pstmt.setString(2, searchName);
            pstmt.setString(3, courseCode);
            return pstmt.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("[EnrollmentDAO Enroll Error]: " + e.getMessage());
            return false;
        }
    }

    // 3. Remove a student from the course matrix
    public boolean unenrollStudent(int studentId, String courseCode) {
        // Requires a subquery format for MySQL DELETE with JOINs
        String query = "DELETE FROM enrollments WHERE student_id = ? AND course_id = (SELECT course_id FROM courses WHERE course_code = ?)";

        try (Connection conn = MySQLConnection.getConnection();
                PreparedStatement pstmt = conn.prepareStatement(query)) {

            pstmt.setInt(1, studentId);
            pstmt.setString(2, courseCode);

            return pstmt.executeUpdate() > 0;

        } catch (Exception e) {
            System.err.println("[EnrollmentDAO Unenroll Error]: " + e.getMessage());
            return false;
        }
    }
}
