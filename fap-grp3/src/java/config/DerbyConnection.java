/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package config;
import java.sql.Connection;
import java.sql.DriverManager;
/**
 *
 * @author Arjianna Rane T. Elento
 */
public class DerbyConnection {
    private static final String URL = "jdbc:derby://localhost:1527/loginDB";
    private static final String USER = "app";
    private static final String PASS = "app";

    public static Connection getConnection() throws Exception {
        Class.forName("org.apache.derby.jdbc.ClientDriver");
        return DriverManager.getConnection(URL, USER, PASS);
    }
}
