package controllers;

import dao.AuditLogDAO;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.http.*;
import utils.LoggerUtil;

public class LogoutServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        HttpSession session = request.getSession(false);
        if (session != null) {
            String username = (String) session.getAttribute("user");

            if (username != null) {
                String appPath = request.getServletContext().getRealPath("/");
                LoggerUtil.logUserAction(username, "User logged out successfully", "LogoutServlet", appPath);
            }
            session.invalidate(); // Destroy session AFTER logging
        }

        response.sendRedirect(request.getContextPath() + "/views/index.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }
}
