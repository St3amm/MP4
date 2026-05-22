package controllers;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.Random;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class CaptchaGeneratorServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(true);

        String captchaChars = getServletContext().getInitParameter("captchaAlphabet");
        String lengthParam = getServletContext().getInitParameter("captchaLength");

        int length = 5;
        try {
            length = Integer.parseInt(lengthParam);
        } catch (Exception ignored) {
        }

        if (captchaChars == null || captchaChars.isEmpty()) {
            captchaChars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
        }

        StringBuilder captcha = new StringBuilder();
        Random rand = new Random();
        for (int i = 0; i < length; i++) {
            captcha.append(captchaChars.charAt(rand.nextInt(captchaChars.length())));
        }

        // Cache securely inside state profile context maps
        session.setAttribute("captcha", captcha.toString());

        // FIX: Write text directly out to the response body for JavaScript to pick up cleanly
        response.setContentType("text/plain");
        response.setCharacterEncoding("UTF-8");
        try (PrintWriter out = response.getWriter()) {
            out.print(captcha.toString());
        }
    }
}
