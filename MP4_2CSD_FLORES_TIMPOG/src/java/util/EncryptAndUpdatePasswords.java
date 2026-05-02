package util;

import java.sql.*;

public class EncryptAndUpdatePasswords {

    private static final String dbURL = "jdbc:derby://localhost:1527/UserDB";
    private static final String dbUser = "app";
    private static final String dbPassword = "app";
    private static final String dbDriver = "org.apache.derby.jdbc.ClientDriver";

    public static void main(String[] args) {

        Connection con = null;
        Statement stmt = null;
        PreparedStatement psUpdate = null;
        ResultSet rs = null;

        try {
            Class.forName(dbDriver);
            con = DriverManager.getConnection(dbURL, dbUser, dbPassword);

            stmt = con.createStatement();
            rs = stmt.executeQuery("SELECT username, password FROM USER_INFO");

            psUpdate = con.prepareStatement(
                "UPDATE USER_INFO SET password=? WHERE username=?"
            );

            String key = "ICS2609SecretKey";

            while (rs.next()) {
                String username = rs.getString("username");
                String plainPassword = rs.getString("password");

                // Encrypt password
                String encryptedPassword = EncryptionUtil.encrypt(plainPassword, key, "AES");

                // Update DB
                psUpdate.setString(1, encryptedPassword);
                psUpdate.setString(2, username);
                psUpdate.executeUpdate();

                System.out.println("Updated: " + username);
            }

            System.out.println("All passwords encrypted successfully.");

        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try {
                if (rs != null) rs.close();
                if (stmt != null) stmt.close();
                if (psUpdate != null) psUpdate.close();
                if (con != null) con.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}