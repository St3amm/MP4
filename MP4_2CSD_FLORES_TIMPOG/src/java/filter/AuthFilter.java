package filter;

import java.io.IOException;
import javax.servlet.*;
import javax.servlet.http.*;

/**
 * AuthFilter – MP3
 *
 * Intercepts every request to protected pages (success.jsp and any future
 * protected resources) BEFORE the page loads.
 *
 * This is the correct fix for session fixation / back-button bypass.
 * HTTP cache headers alone cannot stop the browser bfcache from replaying
 * a page. A Filter runs on the SERVER side on every single request,
 * so even a back/forward navigation must pass through it.
 *
 * Mapped in web.xml to /success.jsp (and any other protected URLs).
 */
public class AuthFilter implements Filter {

    @Override
    public void init(FilterConfig config) throws ServletException { }

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest  request  = (HttpServletRequest)  req;
        HttpServletResponse response = (HttpServletResponse) res;

        // Force no caching on every filtered response
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate, private");
        response.setHeader("Pragma",        "no-cache");
        response.setDateHeader("Expires",   0);

        // getSession(false) — never create a session, only check if one exists
        HttpSession session = request.getSession(false);

        boolean loggedIn = session != null
                && session.getAttribute("username") != null
                && session.getAttribute("role")     != null;

        if (!loggedIn) {
            // No valid session — reject and redirect regardless of how the
            // request arrived (direct URL, back button, forward button, etc.)
            response.sendRedirect(request.getContextPath() + "/error/error_session.jsp");
            return;
        }

        // Valid session — let the request through
        chain.doFilter(req, res);
    }

    @Override
    public void destroy() { }
}