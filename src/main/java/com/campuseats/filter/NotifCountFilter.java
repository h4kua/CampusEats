package com.campuseats.filter;

import com.campuseats.service.NotificationService;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebFilter("/student/*")
public class NotifCountFilter implements Filter {

    private final NotificationService notifSvc = new NotificationService();

    @Override
    public void doFilter(ServletRequest req, ServletResponse resp, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest hReq = (HttpServletRequest) req;
        HttpSession session = hReq.getSession(false);
        if (session != null) {
            Object uid = session.getAttribute("userId");
            if (uid instanceof Integer userId) {
                try {
                    hReq.setAttribute("notifCount", notifSvc.countUnread(userId));
                } catch (Exception ignored) {
                    hReq.setAttribute("notifCount", 0);
                }
            }
        }
        chain.doFilter(req, resp);
    }
}
