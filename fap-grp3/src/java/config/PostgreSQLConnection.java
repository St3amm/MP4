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
public class PostgreSQLConnection {
    private static final String URL = "jdbc:postgresql://localhost:5432/logdb";
    private static final String USER = "postgres";
    private static final String PASS = "password";

    public static Connection getConnection() throws Exception {
        Class.forName("org.postgresql.Driver");
        return DriverManager.getConnection(URL, USER, PASS);
    }
}
