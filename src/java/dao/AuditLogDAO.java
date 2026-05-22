 /*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package dao;

import config.PostgreSQLConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

/**
 *
 * @author bryan flores
 */
public class AuditLogDAO {

    // Log a new user activity
    public boolean logActivity(String username, String activity, String sourceModule) {
        String query = "INSERT INTO audit_logs (username, activity, source_module) VALUES (?, ?, ?)";
        
        try (Connection conn = PostgreSQLConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
             
            pstmt.setString(1, username);
            pstmt.setString(2, activity);
            pstmt.setString(3, sourceModule);
            
            int rowsAffected = pstmt.executeUpdate();
            return rowsAffected > 0;
            
        } catch (Exception e) {
            System.err.println("❌ [AuditLogDAO Insert Error]: " + e.getMessage());
            e.printStackTrace();
        }
        return false;
    }
    
    public boolean logReport(String generatedBy, String reportType, String filePath) {
        String query = "INSERT INTO report_history (generated_by, report_type, file_path) VALUES (?, ?, ?)";
        
        try (Connection conn = PostgreSQLConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
             
            pstmt.setString(1, generatedBy);
            pstmt.setString(2, reportType);
            pstmt.setString(3, filePath);
            
            int rowsAffected = pstmt.executeUpdate();
            return rowsAffected > 0;
            
        } catch (Exception e) {
            System.err.println("❌ [AuditLogDAO Report Insert Error]: " + e.getMessage());
        }
        return false;
    }

    // NEW: Fetch logs within a specific date range for the Time-Bound PDF
    public List<String[]> getLogsByDateRange(String startDate, String endDate) {
        List<String[]> logs = new ArrayList<>();
        
        // We cast to ::DATE to ensure it perfectly matches the HTML date input format (YYYY-MM-DD)
        String query = "SELECT log_id, username, activity, activity_timestamp " +
                       "FROM audit_logs " +
                       "WHERE activity_timestamp::DATE >= ?::DATE " +
                       "AND activity_timestamp::DATE <= ?::DATE " +
                       "ORDER BY activity_timestamp DESC";
        
        try (Connection conn = PostgreSQLConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
             
            pstmt.setString(1, startDate);
            pstmt.setString(2, endDate);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    String[] row = new String[4];
                    row[0] = String.valueOf(rs.getInt("log_id"));
                    row[1] = rs.getString("username");
                    row[2] = rs.getString("activity");
                    row[3] = rs.getString("activity_timestamp"); // Keeps the exact timestamp of the event
                    logs.add(row);
                }
            }
        } catch (Exception e) {
            System.err.println("❌ [AuditLogDAO Date Fetch Error]: " + e.getMessage());
        }
        return logs;
    }
}