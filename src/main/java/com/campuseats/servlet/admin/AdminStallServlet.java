package com.campuseats.servlet.admin;

import com.campuseats.dao.StallDAO;
import com.campuseats.model.Stall;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/admin/stall")
public class AdminStallServlet extends HttpServlet {

    private final StallDAO stallDAO = new StallDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = req.getParameter("action");
        try {
            switch (action == null ? "" : action) {
                case "toggle" -> {
                    int     stallId = Integer.parseInt(req.getParameter("stallId"));
                    boolean active  = "true".equals(req.getParameter("active"));
                    stallDAO.setActive(stallId, active);
                    req.getSession().setAttribute("flashMsg",
                        "Stall #" + stallId + " is now " + (active ? "active" : "inactive") + ".");
                }
                case "create" -> {
                    String name        = req.getParameter("name");
                    String description = req.getParameter("description");
                    int    operatorId  = Integer.parseInt(req.getParameter("operatorId"));

                    if (name == null || name.isBlank()) {
                        req.getSession().setAttribute("flashError", "Stall name is required.");
                        break;
                    }
                    Stall stall = new Stall();
                    stall.setOperatorId(operatorId);
                    stall.setName(name.trim());
                    stall.setDescription(description == null ? "" : description.trim());
                    stallDAO.insert(stall);
                    req.getSession().setAttribute("flashMsg", "Stall '" + name.trim() + "' created.");
                }
                case "update" -> {
                    int    stallId     = Integer.parseInt(req.getParameter("stallId"));
                    String name        = req.getParameter("name");
                    String description = req.getParameter("description");
                    int    operatorId  = Integer.parseInt(req.getParameter("operatorId"));
                    if (name == null || name.isBlank()) {
                        req.getSession().setAttribute("flashError", "Stall name is required.");
                        break;
                    }
                    stallDAO.update(stallId, name.trim(),
                            description == null ? "" : description.trim(), operatorId);
                    req.getSession().setAttribute("flashMsg", "Stall updated.");
                }
                case "delete" -> {
                    int stallId = Integer.parseInt(req.getParameter("stallId"));
                    stallDAO.delete(stallId);
                    req.getSession().setAttribute("flashMsg", "Stall deleted.");
                }
            }
        } catch (SQLException | NumberFormatException e) {
            req.getSession().setAttribute("flashError", "Operation failed: " + e.getMessage());
        }
        resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
    }
}
