package dao;

import config.DerbyConnection;
import models.User;
import utils.EncryptionUtil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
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
    
    // Method to register a new user in Derby
    public boolean registerUser(String username, String plainTextPassword, String role) {
        String query = "INSERT INTO users (username, password, role) VALUES (?, ?, ?)";
        
        try {
            // Encrypt password before saving
            String encryptedPassword = EncryptionUtil.encrypt(plainTextPassword, this.base64Key, this.algorithm);
            
            try (Connection conn = DerbyConnection.getConnection();
                 PreparedStatement pstmt = conn.prepareStatement(query)) {
                
                pstmt.setString(1, username);
                pstmt.setString(2, encryptedPassword);
                pstmt.setString(3, role);
                
                int rowsAffected = pstmt.executeUpdate();
                return rowsAffected > 0;
            }
        } catch (Exception e) {
            System.err.println("[UserDAO Registration Error]: " + e.getMessage());
            e.printStackTrace();
        }
        return false;
    }
    
    // Read: Get a user by their unique User ID
    public User getUserById(int userId) {
        String query = "SELECT username, password, role FROM users WHERE user_id = ?";
        
        try (Connection conn = DerbyConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
             
            pstmt.setInt(1, userId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    // Note: If you add userId to User.java, update this constructor!
                    return new User(
                        rs.getString("username"),
                        rs.getString("password"),
                        rs.getString("role"),
                        rs.getInt("user_id")
                    );
                }
            }
        } catch (Exception e) {
            System.err.println("[UserDAO Read Error]: " + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }

    // Read: Get a user by their Username
    public User getUserByUsername(String username) {
        String query = "SELECT user_id, username, password, role FROM users WHERE username = ?";
        
        try (Connection conn = DerbyConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
             
            pstmt.setString(1, username);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return new User(
                        rs.getString("username"),
                        rs.getString("password"),
                        rs.getString("role"),
                        rs.getInt("user_id")
                    );
                }
            }
        } catch (Exception e) {
            System.err.println("[UserDAO Read Error]: " + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }
    
    public List<User> getAllUsers() {
        List<User> userList = new ArrayList<>();
        String query = "SELECT username, role FROM users ORDER BY role, username";
        
        try (Connection conn = DerbyConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                User user = new User();
                user.setUsername(rs.getString("username"));
                user.setUserRole(rs.getString("role"));
                // We omit the password for security reasons when sending to the view
                userList.add(user);
            }
        } catch (Exception e) {
            System.err.println("❌ [UserDAO Fetch Error]: " + e.getMessage());
            e.printStackTrace();
        }
        return userList;
    }
    
    // Update: Change a user's role (e.g., Admin promotes a Student to Professor)
    public boolean updateUserRole(String username, String newRole) {
        String query = "UPDATE users SET role = ? WHERE username = ?";
        
        try (Connection conn = DerbyConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
             
            pstmt.setString(1, newRole.toUpperCase());
            pstmt.setString(2, username);
            
            int rowsAffected = pstmt.executeUpdate();
            return rowsAffected > 0;
            
        } catch (Exception e) {
            System.err.println("[UserDAO Update Role Error]: " + e.getMessage());
            e.printStackTrace();
        }
        return false;
    }

    // Update: Change a user's password (requires encryption)
    public boolean updatePassword(String username, String newPlainTextPassword) {
        String query = "UPDATE users SET password = ? WHERE username = ?";
        
        try {
            // Encrypt the new password before storing it
            String encryptedPassword = EncryptionUtil.encrypt(newPlainTextPassword, this.base64Key, this.algorithm);
            
            try (Connection conn = DerbyConnection.getConnection();
                 PreparedStatement pstmt = conn.prepareStatement(query)) {
                 
                pstmt.setString(1, encryptedPassword);
                pstmt.setString(2, username);
                
                int rowsAffected = pstmt.executeUpdate();
                return rowsAffected > 0;
            }
        } catch (Exception e) {
            System.err.println("[UserDAO Update Password Error]: " + e.getMessage());
            e.printStackTrace();
        }
        return false;
    }
    
    // Delete: Permanently remove a user by their username
    public boolean deleteUser(String username) {
        String query = "DELETE FROM users WHERE username = ?";
        
        try (Connection conn = DerbyConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
             
            pstmt.setString(1, username);
            
            int rowsAffected = pstmt.executeUpdate();
            return rowsAffected > 0;
            
        } catch (Exception e) {
            System.err.println("[UserDAO Delete Error]: " + e.getMessage());
            e.printStackTrace();
        }
        return false;
    }
    
    public List<User> getAllUsersForReport() {
        List<User> userList = new ArrayList<>();
        String query = "SELECT username, role FROM users"; 
        
        try (Connection conn = DerbyConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                User user = new User();
                user.setUsername(rs.getString("username"));
                user.setUserRole(rs.getString("role"));
                userList.add(user);
            }
        } catch (Exception e) {
            System.err.println("❌ [UserDAO Report Error]: " + e.getMessage());
        }
        return userList;
    }
}
