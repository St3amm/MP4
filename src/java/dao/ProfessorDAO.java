package dao;

import config.MySQLConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class ProfessorDAO {
    
    // 1. ✨ The JIT Provisioning Method for New Logins ✨
    public void provisionProfessorIfNotExists(String username, int derbyUserId) {
        String checkQuery = "SELECT professor_id FROM professors WHERE user_id = ?";
        String insertQuery = "INSERT INTO professors (full_name, user_id) VALUES (?, ?)";

        try (Connection conn = MySQLConnection.getConnection()) {
            
            try (PreparedStatement checkStmt = conn.prepareStatement(checkQuery)) {
                checkStmt.setInt(1, derbyUserId);
                
                try (ResultSet rs = checkStmt.executeQuery()) {
                    if (!rs.next()) {
                        // If they DO NOT exist, create their profile instantly
                        try (PreparedStatement insertStmt = conn.prepareStatement(insertQuery)) {
                            insertStmt.setString(1, username); 
                            insertStmt.setInt(2, derbyUserId);
                            insertStmt.executeUpdate();
                            
                            System.out.println("✅ SYSTEM LOG: Auto-provisioned MySQL profile for new faculty: " + username);
                        }
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("❌ [ProfessorDAO Provisioning Error]: " + e.getMessage());
            e.printStackTrace();
        }
    }

    // This translates the Derby user_id into the MySQL professor_id
    public int getProfessorIdByUserId(int userId) {
        String query = "SELECT professor_id FROM professors WHERE user_id = ?";
        try (Connection conn = MySQLConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            pstmt.setInt(1, userId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("professor_id"); // Found the professor
                }
            }
        } catch (Exception e) {
            System.err.println("❌ [ProfessorDAO Fetch Error]: " + e.getMessage());
            e.printStackTrace();
        }
        return -1; // Return -1 if no matching profile is found
    }
}