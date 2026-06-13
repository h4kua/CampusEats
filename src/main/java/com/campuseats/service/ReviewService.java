package com.campuseats.service;

import com.campuseats.dao.ReviewDAO;
import com.campuseats.model.Review;

import java.sql.SQLException;
import java.util.List;

public class ReviewService {

    private final ReviewDAO reviewDAO = new ReviewDAO();

    public boolean hasPurchased(int userId, int itemId) throws SQLException {
        return reviewDAO.hasPurchased(userId, itemId);
    }

    public boolean hasReviewed(int userId, int itemId) throws SQLException {
        return reviewDAO.hasReviewed(userId, itemId);
    }

    /** True only when the student bought the item AND hasn't reviewed it yet. */
    public boolean canReview(int userId, int itemId) throws SQLException {
        return reviewDAO.hasPurchased(userId, itemId)
                && !reviewDAO.hasReviewed(userId, itemId);
    }

    /**
     * Validate eligibility, persist the review, then refresh avg_rating.
     * Throws IllegalStateException / IllegalArgumentException on business rule violations.
     */
    public void submitReview(int userId, int itemId, int rating, String comment)
            throws SQLException {
        if (!reviewDAO.hasPurchased(userId, itemId)) {
            throw new IllegalStateException(
                "Reviews can only be submitted after your order status is COLLECTED.");
        }
        if (reviewDAO.hasReviewed(userId, itemId)) {
            throw new IllegalStateException("You have already reviewed this item.");
        }
        if (rating < 1 || rating > 5) {
            throw new IllegalArgumentException("Rating harus antara 1 sampai 5 bintang.");
        }

        Review review = new Review();
        review.setUserId(userId);
        review.setItemId(itemId);
        review.setRating(rating);
        review.setComment(comment != null ? comment.trim() : "");

        reviewDAO.insert(review);
        reviewDAO.updateAvgRating(itemId);
    }

    public List<Review> getReviewsForItem(int itemId) throws SQLException {
        return reviewDAO.findByItem(itemId);
    }
}
