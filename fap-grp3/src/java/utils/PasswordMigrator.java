package utils;

import config.DerbyConnection; // Uses your clean connection config
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;

/**
 * Utility to migrate plain-text passwords in the database to AES encrypted strings.
 * This must be run once before testing the LoginServlet.
 */
public class PasswordMigrator {

    public static void main(String[] args) {
        // Pulling the parameters exactly from your web.xml settings
        String aesKey = "OypQ1FoS2PpTV51/kyymAz1Q/bMV5x/7wibcR1R8wcw=";
        String algorithm = "AES/CBC/PKCS5Padding";

        // Updated SQL strings to look for 'username' instead of 'Email'
        String selectSQL = "SELECT username, password FROM users";
        String updateSQL = "UPDATE users SET password = ? WHERE username = ?";

        System.out.println("Starting password encryption migration tool...");

        // Using try-with-resources to automatically close connections, avoiding memory leaks
        try (Connection conn = DerbyConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(selectSQL);
             PreparedStatement pstmt = conn.prepareStatement(updateSQL)) {

            System.out.println("Connected to loginDB successfully. Processing records...");
            int count = 0;

            while (rs.next()) {
                String username = rs.getString("username"); // Matches schema
                String plainPassword = rs.getString("password");

                // Skip migrating if it already looks encrypted (prevents double encryption)
                if (plainPassword != null && plainPassword.endsWith("==")) {
                    System.out.println("Skipping already encrypted account: " + username);
                    continue;
                }

                // Encrypt the plain text string using your EncryptionUtil logic
                String encryptedPassword = EncryptionUtil.encrypt(plainPassword, aesKey, algorithm);

                // Bind and execute the database update statement
                pstmt.setString(1, encryptedPassword);
                pstmt.setString(2, username);
                pstmt.executeUpdate();

                System.out.println("Migrated record securely for: " + username);
                count++;
            }

            System.out.println("--------------------------------------------------");
            System.out.println("SUCCESS: " + count + " user account passwords encrypted to " + algorithm);
            System.out.println("--------------------------------------------------");

        } catch (Exception e) {
            System.err.println("❌ Migration Failed: " + e.getMessage());
            e.printStackTrace();
        }
    }
}