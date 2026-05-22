package utils;

import config.DerbyConnection;
import config.MySQLConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class DatabaseMigrator {

    /**
     * Capitalizes the first letter of a string and adds a space before numbers 
     * to make user system logins look like proper full name placeholders.
     * Example: "student01" -> "Student 01" | "prof_bryan" -> "Prof Bryan"
     */
    private static String convertUsernameToNamePlaceholder(String username) {
        if (username == null || username.trim().isEmpty()) {
            return "Unknown User";
        }
        
        // Replace underscores or periods with spaces
        String cleanName = username.replaceAll("[._-]", " ");
        
        // Add a space between text letters and numeric digits if missing
        cleanName = cleanName.replaceAll("(?<=\\D)(?=\\d)", " ");
        
        // Capitalize words
        String[] words = cleanName.split("\\s+");
        StringBuilder sb = new StringBuilder();
        for (String word : words) {
            if (!word.isEmpty()) {
                sb.append(Character.toUpperCase(word.charAt(0)))
                  .append(word.substring(1))
                  .append(" ");
            }
        }
        return sb.toString().trim();
    }

    public static void migrateUsers() {
        Connection derbyConn = null;
        Connection mysqlConn = null;
        
        PreparedStatement selectDerby = null;
        PreparedStatement insertMySQL = null;
        ResultSet rs = null;

        try {
            // Establish connections via your factory utility classes
            derbyConn = DerbyConnection.getConnection();
            mysqlConn = MySQLConnection.getConnection();
            
            // Turn off autocommit for efficient high-speed batch transfers
            mysqlConn.setAutoCommit(false);
            System.out.println("🔄 [Migration]: Connections to Derby and MySQL verified.");

            // ==========================================
            // 1. MIGRATE PROFESSORS
            // ==========================================
            System.out.println("⚙️ [Migration]: Syncing Professor Profiles...");
            String selectProfs = "SELECT user_id, username FROM users WHERE role = 'PROFESSOR'";
            String insertProf = "INSERT INTO professors (full_name, user_id) VALUES (?, ?) "
                              + "ON DUPLICATE KEY UPDATE full_name = VALUES(full_name)";

            selectDerby = derbyConn.prepareStatement(selectProfs);
            insertMySQL = mysqlConn.prepareStatement(insertProf);
            rs = selectDerby.executeQuery();

            int profCount = 0;
            while (rs.next()) {
                int userId = rs.getInt("user_id");
                String username = rs.getString("username");
                String fullNamePlaceholder = convertUsernameToNamePlaceholder(username);

                insertMySQL.setString(1, fullNamePlaceholder);
                insertMySQL.setInt(2, userId);
                insertMySQL.addBatch();
                profCount++;
            }
            insertMySQL.executeBatch();
            mysqlConn.commit();
            System.out.println("✅ [Migration]: Successfully synced " + profCount + " professor profiles.");

            // Clear statement states to reuse
            rs.close();
            selectDerby.close();
            insertMySQL.close();

            // ==========================================
            // 2. MIGRATE STUDENTS
            // ==========================================
            System.out.println("⚙️ [Migration]: Syncing Student Profiles...");
            String selectStudents = "SELECT user_id, username FROM users WHERE role = 'STUDENT'";
            String insertStudent = "INSERT INTO students (full_name, user_id) VALUES (?, ?) "
                                 + "ON DUPLICATE KEY UPDATE full_name = VALUES(full_name)";

            selectDerby = derbyConn.prepareStatement(selectStudents);
            insertMySQL = mysqlConn.prepareStatement(insertStudent);
            rs = selectDerby.executeQuery();

            int studentCount = 0;
            while (rs.next()) {
                int userId = rs.getInt("user_id");
                String username = rs.getString("username");
                String fullNamePlaceholder = convertUsernameToNamePlaceholder(username);

                insertMySQL.setString(1, fullNamePlaceholder);
                insertMySQL.setInt(2, userId);
                insertMySQL.addBatch();
                studentCount++;
            }
            insertMySQL.executeBatch();
            mysqlConn.commit();
            System.out.println("✅ [Migration]: Successfully synced " + studentCount + " student profiles.");

            // Clear statement states to reuse
            rs.close();
            selectDerby.close();
            insertMySQL.close();

            // ==========================================
            // 3. MIGRATE ADMINS
            // ==========================================
            System.out.println("⚙️ [Migration]: Syncing Admin Profiles...");
            String selectAdmins = "SELECT user_id, username FROM users WHERE role = 'ADMIN'";
            String insertAdmin = "INSERT INTO admins (full_name, user_id) VALUES (?, ?) "
                               + "ON DUPLICATE KEY UPDATE full_name = VALUES(full_name)";

            selectDerby = derbyConn.prepareStatement(selectAdmins);
            insertMySQL = mysqlConn.prepareStatement(insertAdmin);
            rs = selectDerby.executeQuery();

            int adminCount = 0;
            while (rs.next()) {
                int userId = rs.getInt("user_id");
                String username = rs.getString("username");
                String fullNamePlaceholder = convertUsernameToNamePlaceholder(username);

                insertMySQL.setString(1, fullNamePlaceholder);
                insertMySQL.setInt(2, userId);
                insertMySQL.addBatch();
                adminCount++;
            }
            insertMySQL.executeBatch();
            mysqlConn.commit();
            System.out.println("✅ [Migration]: Successfully synced " + adminCount + " admin profiles.");

        } catch (Exception e) {
            System.err.println("❌ [Migration Error]: Sync sequence failed!");
            e.printStackTrace();
            if (mysqlConn != null) {
                try {
                    System.out.println("🔄 [Migration]: Rolling back open transactional batches...");
                    mysqlConn.rollback();
                } catch (SQLException se) {
                    se.printStackTrace();
                }
            }
        } finally {
            // Standard leak mitigation closeout
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (selectDerby != null) selectDerby.close(); } catch (Exception e) {}
            try { if (insertMySQL != null) insertMySQL.close(); } catch (Exception e) {}
            try { if (derbyConn != null) derbyConn.close(); } catch (Exception e) {}
            try { if (mysqlConn != null) mysqlConn.close(); } catch (Exception e) {}
        }
    }
}