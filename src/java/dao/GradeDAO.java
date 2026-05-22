package dao;

import config.MySQLConnection;
import java.sql.*;
import java.util.*;

public class GradeDAO {

    public List<Map<String, String>> getGradesByCourse(String courseCode, String semester) {
        List<Map<String, String>> list = new ArrayList<>();
        String query
                = "SELECT s.student_id, s.full_name, "
                + "       cg.prelim, cg.final_grade, cg.remarks, cg.semester "
                + "FROM students s "
                + "JOIN enrollments e        ON s.student_id = e.student_id "
                + "JOIN courses c            ON e.course_id  = c.course_id "
                + "LEFT JOIN course_grades cg ON s.student_id = cg.student_id "
                + "                          AND cg.course_id  = c.course_id "
                + "                          AND cg.semester   = ? "
                + "WHERE c.course_code = ?";

        try (Connection conn = MySQLConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setString(1, semester);
            ps.setString(2, courseCode);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, String> row = new HashMap<>();
                    row.put("studentId", String.valueOf(rs.getInt("student_id")));
                    row.put("fullName", rs.getString("full_name"));
                    row.put("prelim", rs.getString("prelim"));
                    row.put("finalGrade", rs.getString("final_grade"));
                    row.put("remarks", rs.getString("remarks"));
                    row.put("semester", rs.getString("semester"));
                    list.add(row);
                }
            }
        } catch (Exception e) {
            System.err.println("[GradeDAO fetchByCourse Error]: " + e.getMessage());
        }
        return list;
    }

    public boolean saveGrade(int studentId, String courseCode, String semester,
            Double prelim, Double finalGrade,
            String remarks, int professorId) {
        String query
                = "INSERT INTO course_grades (student_id, course_id, semester, professor_id, prelim, final_grade, remarks) "
                + "SELECT ?, c.course_id, ?, ?, ?, ?, ? FROM courses c WHERE c.course_code = ? "
                + "ON DUPLICATE KEY UPDATE "
                + "    prelim       = VALUES(prelim),      "
                + "    final_grade  = VALUES(final_grade), "
                + "    remarks      = VALUES(remarks),     "
                + "    professor_id = VALUES(professor_id)";

        try (Connection conn = MySQLConnection.getConnection();
                PreparedStatement ps = conn.prepareStatement(query)) {
            ps.setInt(1, studentId);
            ps.setString(2, semester);
            ps.setInt(3, professorId);
            if (prelim != null) {
                ps.setDouble(4, prelim);
            } else {
                ps.setNull(4, Types.DECIMAL);
            }
            if (finalGrade != null) {
                ps.setDouble(5, finalGrade);
            } else {
                ps.setNull(5, Types.DECIMAL);
            }
            ps.setString(6, remarks);
            ps.setString(7, courseCode);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            System.err.println("[GradeDAO saveGrade Error]: " + e.getMessage());
            return false;
        }
    }
}
