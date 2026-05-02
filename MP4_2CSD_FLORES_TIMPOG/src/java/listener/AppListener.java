package listener;

import javax.servlet.ServletContext;
import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;

public class AppListener implements ServletContextListener {
    @Override
    public void contextInitialized(ServletContextEvent sce) {
        ServletContext context = sce.getServletContext();

        // HEADER HTML
        String headerHTML =
            "<header style='width:100%;background:#d5bca2;padding:15px 0;"
            + "text-align:center;position:fixed;top:0;left:0;z-index:1000;'>"
            + "<h2 style='color:#0b0b0e;margin:0;'>ICS 2609 | 2-CSD | FLORES, Bryan - TIMPOG, Rjon</h2>"
            + "</header>";

        // FOOTER HTML 
        String footerHTML =
            "<footer style='width:100%;background:#d5bca2;color:#0b0b0e !important;"
            + "padding:10px 0;text-align:center;position:fixed;bottom:0;left:0;'>"
            + "<p style='margin:0;font-weight:bold;'>{{date}} | MP4</p>"
            + "</footer>";

        context.setAttribute("header", headerHTML);
        context.setAttribute("footer", footerHTML);
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        System.out.println("=== APPLICATION SHUTTING DOWN ===");
    }
}