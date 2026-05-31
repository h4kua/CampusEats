<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String role = (String) session.getAttribute("userRole");
    if (role == null) {
        response.sendRedirect(request.getContextPath() + "/login");
    } else if ("ADMIN".equals(role)) {
        response.sendRedirect(request.getContextPath() + "/admin/dashboard");
    } else if ("OPERATOR".equals(role)) {
        response.sendRedirect(request.getContextPath() + "/operator/dashboard");
    } else {
        response.sendRedirect(request.getContextPath() + "/student/menu");
    }
%>
