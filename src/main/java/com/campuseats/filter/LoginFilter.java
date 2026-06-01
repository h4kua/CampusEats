package com.campuseats.filter;

import com.campuseats.dao.UserDAO;
import com.campuseats.model.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.Optional;

@WebFilter("/*")
public class LoginFilter implements Filter {

    private static final String[] PUBLIC_PATHS = {"/login", "/register", "/css/", "/js/", "/img/"};
    private static final String   COOKIE_NAME  = "rememberMeId";

    private final UserDAO userDAO = new UserDAO();

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest  req  = (HttpServletRequest)  request;
        HttpServletResponse resp = (HttpServletResponse) response;

        String path = req.getServletPath();
        if (isPublicPath(path)) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("userId") != null) {
            chain.doFilter(request, response);
            return;
        }

        // Try Remember Me cookie auto-login
        String cookieVal = getCookie(req, COOKIE_NAME);
        if (cookieVal != null) {
            try {
                int userId = Integer.parseInt(cookieVal);
                Optional<User> opt = userDAO.findById(userId);
                if (opt.isPresent()) {
                    User user = opt.get();
                    HttpSession newSession = req.getSession(true);
                    newSession.setAttribute("userId",   user.getUserId());
                    newSession.setAttribute("userRole", user.getRole());
                    newSession.setAttribute("userName", user.getFullName());
                    chain.doFilter(request, response);
                    return;
                }
            } catch (Exception ignored) {}
            // invalid cookie — clear it
            clearCookie(resp, COOKIE_NAME, req.getContextPath());
        }

        resp.sendRedirect(req.getContextPath() + "/login");
    }

    private boolean isPublicPath(String path) {
        for (String pub : PUBLIC_PATHS) {
            if (path.startsWith(pub)) return true;
        }
        return false;
    }

    private String getCookie(HttpServletRequest req, String name) {
        if (req.getCookies() == null) return null;
        for (Cookie c : req.getCookies()) {
            if (name.equals(c.getName())) return c.getValue();
        }
        return null;
    }

    private void clearCookie(HttpServletResponse resp, String name, String path) {
        Cookie c = new Cookie(name, "");
        c.setMaxAge(0);
        c.setPath(path.isEmpty() ? "/" : path);
        resp.addCookie(c);
    }
}
