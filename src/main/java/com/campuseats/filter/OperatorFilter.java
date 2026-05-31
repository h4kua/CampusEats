package com.campuseats.filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebFilter("/operator/*")
public class OperatorFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        HttpSession session = req.getSession(false);
        String role = (session != null) ? (String) session.getAttribute("userRole") : null;

        if (!"OPERATOR".equals(role)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Akses ditolak.");
            return;
        }

        chain.doFilter(request, response);
    }
}
