package com.campuseats.servlet.student;

import com.campuseats.dao.MenuItemDAO;
import com.campuseats.model.MenuItem;
import com.campuseats.model.Review;
import com.campuseats.service.ReviewService;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Optional;

@WebServlet("/student/review")
public class ReviewServlet extends HttpServlet {

    private final ReviewService reviewService = new ReviewService();
    private final MenuItemDAO   menuItemDAO   = new MenuItemDAO();

    /** Show the review page: item summary + existing reviews + form if eligible. */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int userId = (int) req.getSession().getAttribute("userId");

        String itemIdParam = req.getParameter("itemId");
        if (itemIdParam == null || itemIdParam.isBlank()) {
            resp.sendRedirect(req.getContextPath() + "/student/menu");
            return;
        }

        // Consume flash error forwarded via session
        String flashError = (String) req.getSession().getAttribute("flashError");
        if (flashError != null) {
            req.setAttribute("error", flashError);
            req.getSession().removeAttribute("flashError");
        }

        try {
            int itemId = Integer.parseInt(itemIdParam);

            Optional<MenuItem> itemOpt = menuItemDAO.findById(itemId);
            if (itemOpt.isEmpty()) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Item not found.");
                return;
            }

            List<Review> reviews = reviewService.getReviewsForItem(itemId);
            boolean canReview    = reviewService.canReview(userId, itemId);
            boolean hasReviewed  = reviewService.hasReviewed(userId, itemId);
            boolean hasPurchased = reviewService.hasPurchased(userId, itemId);

            req.setAttribute("item",         itemOpt.get());
            req.setAttribute("reviews",      reviews);
            req.setAttribute("canReview",    canReview);
            req.setAttribute("hasReviewed",  hasReviewed);
            req.setAttribute("hasPurchased", hasPurchased);

            if ("1".equals(req.getParameter("reviewed"))) {
                req.setAttribute("success", "Review submitted successfully. Thank you!");
            }

        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/student/menu");
            return;
        } catch (SQLException e) {
            req.setAttribute("error", "Failed to load reviews. Please try again later.");
        }

        req.getRequestDispatcher("/WEB-INF/views/student/review.jsp").forward(req, resp);
    }

    /** Validate and submit the review, then redirect back with ?reviewed=1. */
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        int userId = (int) req.getSession().getAttribute("userId");

        String itemIdParam = req.getParameter("itemId");
        String ratingParam = req.getParameter("rating");
        String comment     = req.getParameter("comment");

        if (itemIdParam == null || ratingParam == null) {
            resp.sendRedirect(req.getContextPath() + "/student/menu");
            return;
        }

        try {
            int itemId = Integer.parseInt(itemIdParam);
            int rating = Integer.parseInt(ratingParam);
            reviewService.submitReview(userId, itemId, rating, comment);
            resp.sendRedirect(req.getContextPath()
                    + "/student/review?itemId=" + itemId + "&reviewed=1");

        } catch (NumberFormatException e) {
            req.getSession().setAttribute("flashError", "Invalid rating input.");
            resp.sendRedirect(req.getContextPath() + "/student/review?itemId=" + itemIdParam);

        } catch (IllegalStateException | IllegalArgumentException e) {
            req.getSession().setAttribute("flashError", e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/student/review?itemId=" + itemIdParam);

        } catch (SQLException e) {
            req.getSession().setAttribute("flashError", "Failed to save review. Please try again.");
            resp.sendRedirect(req.getContextPath() + "/student/review?itemId=" + itemIdParam);
        }
    }
}
