package controllers;

import exceptions.AuthenticationException;
import java.io.IOException;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class CaptchaServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {

            HttpSession session = request.getSession(true);

            Integer attempts = (Integer) session.getAttribute("captchaAttempts");
            if (attempts == null) {
                attempts = 0;
            }

            String userInput = request.getParameter("userInput");
            String originalCaptcha = (String) session.getAttribute("captcha");

            if (userInput != null && originalCaptcha != null
                    && userInput.equalsIgnoreCase(originalCaptcha)) {

                session.removeAttribute("captchaAttempts");

                // IMPORTANT: forward keeps username/password alive
                RequestDispatcher rd
                        = request.getRequestDispatcher("/LoginServlet");

                rd.forward(request, response);
                return;

            } else {

                attempts++;
                session.setAttribute("captchaAttempts", attempts);

                if (attempts >= 3) {

                    session.removeAttribute("captchaAttempts");

                    throw new AuthenticationException(
                            "Too many incorrect CAPTCHA attempts. Access denied."
                    );

                } else {
                    int remaining = 3 - attempts;
                    session.setAttribute("captchaError", "CAPTCHA validation failed. You have " + remaining + " attempt(s) remaining.");
                    request.getRequestDispatcher("/views/index.jsp").forward(request, response);
                }
            }

        } catch (AuthenticationException e) {
            request.setAttribute("authError", e.getMessage());
            request.getRequestDispatcher("/error/error_auth.jsp").forward(request, response);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }
}
