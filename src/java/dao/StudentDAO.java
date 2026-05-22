package dao;

import config.MySQLConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class StudentDAO {

    // Just-In-Time (JIT) Provisioning Method
    public void provisionStudentIfNotExists(String username, int derbyUserId) {
        String checkQuery = "SELECT student_id FROM students WHERE user_id = ?";
        String insertQuery = "INSERT INTO students (full_name, user_id) VALUES (?, ?)";

        try (Connection conn = MySQLConnection.getConnection()) {

            // 1. Check if the student already exists in MySQL
            try (PreparedStatement checkStmt = conn.prepareStatement(checkQuery)) {
                checkStmt.setInt(1, derbyUserId);

                try (ResultSet rs = checkStmt.executeQuery()) {
                    if (!rs.next()) {

                        // 2. If they DO NOT exist, create their profile instantly
                        try (PreparedStatement insertStmt = conn.prepareStatement(insertQuery)) {
                            // We use their Derby username as a placeholder for their full_name 
                            // until they update it in their profile settings later!
                            insertStmt.setString(1, username);
                            insertStmt.setInt(2, derbyUserId);
                            insertStmt.executeUpdate();

                            System.out.println("✅ SYSTEM LOG: Auto-provisioned MySQL profile for new student: " + username);
                        }
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("❌ [StudentDAO Provisioning Error]: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
