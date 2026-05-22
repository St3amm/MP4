package controllers;

import exceptions.AuthenticationException;
import models.UserDAO;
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
        response.sendRedirect(request.getContextPath() + "/views/index.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            // FIX: Pull directly from request parameters passed along from index.jsp form
            String username = request.getParameter("username");
            String password = request.getParameter("password");

            if (username == null || username.trim().isEmpty()) {
                throw new AuthenticationException("Username cannot be left blank.");
            }

            if (password == null || password.trim().isEmpty()) {
                throw new AuthenticationException("Password cannot be left blank.");
            }

            UserDAO userDAO = new UserDAO(getServletContext());
            String userRole = userDAO.authenticateUser(username.trim(), password.trim());

            if (userRole == null) {
                throw new AuthenticationException("Incorrect username or password.");
            }

            // Invalidate old session track to clear out CAPTCHA attempt history counters safely
            HttpSession oldSession = request.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }

            HttpSession newSession = request.getSession(true);
            newSession.setAttribute("user", username.trim());
            newSession.setAttribute("role", userRole.toUpperCase());

            if (userRole.equalsIgnoreCase("ADMIN")) {
                response.sendRedirect(request.getContextPath() + "/views/adminDashboard.jsp");
            } else if (userRole.equalsIgnoreCase("PROFESSOR")) {
                response.sendRedirect(request.getContextPath() + "/views/professorDashboard.jsp");
            } else if (userRole.equalsIgnoreCase("STUDENT")) {
                response.sendRedirect(request.getContextPath() + "/views/studentDashboard.jsp");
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
