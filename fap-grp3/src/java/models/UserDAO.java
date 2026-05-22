package models;

import config.DerbyConnection;
import utils.EncryptionUtil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.ServletContext;

public class UserDAO {

    private final String algorithm;
    private final String base64Key;

    public UserDAO(ServletContext context) {
        this.algorithm = context.getInitParameter("cipherAlgorithm");
        this.base64Key = context.getInitParameter("encryptionSecretKey");
    }

    public String authenticateUser(String username, String plainTextPassword) {
        String query = "SELECT role FROM users WHERE username = ? AND password = ?";
        
        try {
            // 1. Encrypt the incoming user password input to match what is inside the DB
            String encryptedPassword = EncryptionUtil.encrypt(plainTextPassword, this.base64Key, this.algorithm);
            
            // 2. Query your local Apache Derby database
            try (Connection conn = DerbyConnection.getConnection();
                 PreparedStatement pstmt = conn.prepareStatement(query)) {
                
                pstmt.setString(1, username);
                pstmt.setString(2, encryptedPassword);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        return rs.getString("role"); // Returns the group permission level
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("❌ [UserDAO Security Error]: " + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }
}