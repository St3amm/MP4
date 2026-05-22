package controllers;

import exceptions.AuthenticationException;
import dao.UserDAO;
import utils.LoggerUtil;
import dao.AuditLogDAO;
import models.User; // ADDED: Needed to fetch the Derby user_id
import dao.StudentDAO; // ADDED: Needed for JIT Provisioning

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/views/index.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            String rawUsername = request.getParameter("username");
            String rawPassword = request.getParameter("password");
            
            String username = (rawUsername != null) ? rawUsername.trim() : "";
            String password = (rawPassword != null) ? rawPassword.trim() : "";

            if (username.isEmpty()) {
                throw new AuthenticationException("Username cannot be left blank.");
            }

            if (password.isEmpty()) {
                throw new AuthenticationException("Password cannot be left blank.");
            }

            UserDAO userDAO = new UserDAO(getServletContext());
            String userRole = userDAO.authenticateUser(username, password);

            if (userRole == null) {
                // error
                throw new AuthenticationException("Incorrect username or password.");
            }

            // Prevent Session Fixation
            HttpSession oldSession = request.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }

            HttpSession newSession = request.getSession(true);
            newSession.setAttribute("user", username);
            newSession.setAttribute("role", userRole.toUpperCase());

            // Log the successful login to PostgreSQL AND the physical trace file
            String appPath = request.getServletContext().getRealPath("/");
            LoggerUtil.logUserAction(username, "User logged in successfully", "LoginServlet", appPath);

            // Route based on role
            if (userRole.equalsIgnoreCase("ADMIN")) {
                response.sendRedirect(request.getContextPath() + "/views/adminDashboard.jsp");
                
            } else if (userRole.equalsIgnoreCase("PROFESSOR")) {
                User currentUser = userDAO.getUserByUsername(username);
                if (currentUser != null) {
                    dao.ProfessorDAO profDAO = new dao.ProfessorDAO();
                    profDAO.provisionProfessorIfNotExists(username, currentUser.getUserId());
                }

                response.sendRedirect(request.getContextPath() + "/ProfessorDashboardServlet");
                
            } else if (userRole.equalsIgnoreCase("STUDENT")) {
                User currentUser = userDAO.getUserByUsername(username);
                if (currentUser != null) {
                    StudentDAO studentDAO = new StudentDAO();
                    studentDAO.provisionStudentIfNotExists(username, currentUser.getUserId());
                }
                
                response.sendRedirect(request.getContextPath() + "/views/studentDashboard.jsp"); // Consider changing this to a StudentDashboardServlet later!
            } else {
                newSession.invalidate();
                throw new AuthenticationException("Unauthorized role detected.");
            }

        } catch (AuthenticationException e) {
            request.setAttribute("loginError", e.getMessage());
            request.getRequestDispatcher("/views/index.jsp").forward(request, response);
        }
    }
}
