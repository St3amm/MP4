package controller;

import util.AppLogger;
import util.EncryptionUtil;

import java.io.IOException;
import java.sql.*;
import java.util.logging.Logger;
import javax.servlet.*;
import javax.servlet.http.*;

public class LoginServlet extends HttpServlet {

    // DB config 
    private String dbURL;
    private String dbUser;
    private String dbPassword;
    private String dbDriver;

    // Security config 
    private String secretKey;
    private String cipherAlgorithm;

    @Override
    public void init(ServletConfig config) throws ServletException {
        super.init(config);

        // DB credentials
        dbURL = config.getInitParameter("dbURL");
        dbUser = config.getInitParameter("dbUser");
        dbPassword = config.getInitParameter("dbPassword");
        dbDriver = config.getInitParameter("dbDriver");

        // Encryption settings 
        ServletContext ctx = getServletContext();
        secretKey = ctx.getInitParameter("secretKey");
        cipherAlgorithm = ctx.getInitParameter("cipherAlgorithm");

        ctx.setAttribute("dbURL",      dbURL);
        ctx.setAttribute("dbUser",     dbUser);
        ctx.setAttribute("dbPassword", dbPassword);
        ctx.setAttribute("dbDriver",   dbDriver);

        try {
            Class.forName(dbDriver);
        } catch (ClassNotFoundException e) {
            throw new ServletException("Database driver not found: " + dbDriver);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Initialise logger 
        Logger log = AppLogger.getLogger(getServletContext().getRealPath("/"));

        AppLogger.info(log, "LOGIN_START", "Login attempt received.");

        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String captchaInput = request.getParameter("captchaInput");

        // input validation 
        if (username == null || username.trim().isEmpty() ||
            password == null || password.trim().isEmpty()) {

            AppLogger.warn(log, "INPUT_VALIDATION", "Empty username or password.");
            response.sendRedirect("error/noLoginCredentials.jsp");
            return;
        }

        // Session for Captcha tracking
        HttpSession session = request.getSession(false);
        if (session == null) {
            AppLogger.warn(log, "CAPTCHA_CHECK", "No session found — CAPTCHA not generated.");
            response.sendRedirect("index.jsp");
            return;
        }

        // Captcha attempt counter 
        Integer attempts = (Integer) session.getAttribute("captchaAttempts");
        if (attempts == null) attempts = 0;

        String storedCaptcha = (String) session.getAttribute("captchaStr");

        if (attempts >= 3) {
            AppLogger.warn(log, "CAPTCHA_EXHAUSTED", "User exceeded 3 CAPTCHA attempts.");
            session.invalidate();
            response.sendRedirect("error/error_captcha.jsp");
            return;
        }

        // Validate Captcha
        boolean captchaOk = storedCaptcha != null &&
                            captchaInput  != null &&
                            storedCaptcha.equals(captchaInput.trim());

        if (!captchaOk) {
            attempts++;
            session.setAttribute("captchaAttempts", attempts);

            if (attempts >= 3) {
                AppLogger.warn(log, "CAPTCHA_FAILED",
                        "CAPTCHA failed. Attempt " + attempts + "/3. Locking out.");
                session.invalidate();
                response.sendRedirect("error/error_captcha.jsp");
            } else {
                AppLogger.warn(log, "CAPTCHA_FAILED",
                        "CAPTCHA failed. Attempt " + attempts + "/3. Retrying.");
                response.sendRedirect("index.jsp?captchaError=true&attempts=" + attempts);
            }
            return;
        }

        AppLogger.info(log, "CAPTCHA_PASSED", "CAPTCHA validated successfully.");

        // Query database
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = DriverManager.getConnection(dbURL, dbUser, dbPassword);
            ps  = con.prepareStatement(
                    "SELECT password, role FROM USER_INFO WHERE username = ?");
            ps.setString(1, username);
            rs = ps.executeQuery();

            AppLogger.info(log, "DB_LOOKUP", "Querying DB for username: " + username);

            if (!rs.next()) {
                AppLogger.warn(log, "AUTH_FAILED", "Username not found: " + username);
                response.sendRedirect("error/error_3.jsp");
                return;
            }

            String encryptedDbPass = rs.getString("password");
            String role            = rs.getString("role");

            // Decrypt stored password 
            String decryptedDbPass;
            try {
                decryptedDbPass = EncryptionUtil.decrypt(encryptedDbPass, secretKey, cipherAlgorithm);
                AppLogger.info(log, "DECRYPT_SUCCESS", "Password decrypted successfully.");
            } catch (Exception e) {
                AppLogger.severe(log, "DECRYPT_ERROR", "Failed to decrypt password: " + e.getMessage());
                response.sendRedirect("error/error_4.jsp");
                return;
            }

            // Compare passwords 
            if (!decryptedDbPass.equals(password)) {
                AppLogger.warn(log, "AUTH_FAILED", "Incorrect password for user: " + username);
                response.sendRedirect("error/error_2.jsp");
                return;
            }

            // Session fixation prevention 
            session.invalidate();
            HttpSession newSession = request.getSession(true);
            newSession.setAttribute("username", username);
            newSession.setAttribute("role",     role);
            newSession.setMaxInactiveInterval(5 * 60); // 5-minute timeout

            AppLogger.info(log, "LOGIN_SUCCESS",
                    "User '" + username + "' authenticated successfully. Role: " + role);
            AppLogger.info(log, "LOGIN_END", "Login process complete.");

            response.sendRedirect("success.jsp");

        } catch (SQLException e) {
            AppLogger.severe(log, "DB_ERROR", "SQLException during login: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("error/error_4.jsp");

        } finally {
            try {
                if (rs  != null) rs.close();
                if (ps  != null) ps.close();
                if (con != null) con.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
}