package controller;

import java.awt.Color;
import java.awt.Font;
import java.awt.Graphics;
import java.awt.image.BufferedImage;
import java.io.IOException;
import java.io.OutputStream;
import java.util.Random;
import javax.imageio.ImageIO;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class CaptchaServlet extends HttpServlet {
    
    private int captchaLength = 6; //default

    @Override
    public void init() throws ServletException {
        String lengthParam = getServletContext().getInitParameter("captchaLength");
        if (lengthParam != null) {
            captchaLength = Integer.parseInt(lengthParam);
        }
    }

    private String generateCaptcha(int n) {
        String chrs = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
        StringBuilder captcha = new StringBuilder();
        Random rand = new Random();
        while (n-- > 0) {
            int index = rand.nextInt(62);
            captcha.append(chrs.charAt(index));
        }
        return captcha.toString();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("image/png");
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        String captchaStr = generateCaptcha(captchaLength);
        HttpSession session = request.getSession(true);
        session.setAttribute("captchaStr", captchaStr);

        int width = 150;
        int height = 50;
        BufferedImage image = new BufferedImage(width, height, BufferedImage.TYPE_INT_RGB);
        Graphics g = image.getGraphics();
        
        g.setColor(new Color(240, 240, 240));
        g.fillRect(0, 0, width, height);
        g.setColor(Color.BLACK);
        g.setFont(new Font("Arial", Font.BOLD, 24));
        g.drawString(captchaStr, 20, 35);
        
        Random rand = new Random();
        for (int i = 0; i < 5; i++) {
            g.drawLine(rand.nextInt(width), rand.nextInt(height), rand.nextInt(width), rand.nextInt(height));
        }
        g.dispose();

        OutputStream out = response.getOutputStream();
        ImageIO.write(image, "png", out);
        out.close();
    }
}