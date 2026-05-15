import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/review.dart';

/// Handles all review persistence using SharedPreferences.
///
/// Reviews are stored as JSON and visible to all users.
/// Default rating: 5.0 stars when no reviews exist.
class ReviewService {
  static const String _reviewsKey = 'reviews_data';

  // ────────────────────────────────────────────────────────────
  // Public API
  // ────────────────────────────────────────────────────────────

  /// Saves [review] to storage.
  Future<void> addReview(Review review) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final reviews = await getAllReviews();
      
      debugPrint('=== ADDING REVIEW ===');
      debugPrint('Current reviews count: ${reviews.length}');
      
      reviews.add(review);
      
      final jsonList = reviews.map((r) => {
        'id': r.id,
        'restaurant_id': r.restaurantId,
        'user_name': r.userName,
        'user_email': r.userEmail,
        'rating': r.rating,
        'comment': r.comment,
        'created_at': r.createdAt.toIso8601String(),
      }).toList();
      
      final jsonString = jsonEncode(jsonList);
      debugPrint('Saving ${reviews.length} reviews');
      debugPrint('JSON length: ${jsonString.length} characters');
      
      final success = await prefs.setString(_reviewsKey, jsonString);
      debugPrint('Save successful: $success');
      
      // Verify it was saved
      final savedString = prefs.getString(_reviewsKey);
      debugPrint('Verification - Saved data exists: ${savedString != null}');
      debugPrint('Verification - Saved data length: ${savedString?.length ?? 0}');
    } catch (e) {
      debugPrint('Add review error: $e');
      rethrow;
    }
  }

  /// Returns every review in storage.
  Future<List<Review>> getAllReviews() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_reviewsKey);
      
      debugPrint('=== LOADING ALL REVIEWS ===');
      debugPrint('Stored data exists: ${jsonString != null}');
      debugPrint('Stored data length: ${jsonString?.length ?? 0}');
      
      if (jsonString == null || jsonString.isEmpty) {
        debugPrint('No reviews found in storage');
        return [];
      }
      
      final List<dynamic> jsonList = jsonDecode(jsonString);
      final reviews = jsonList.map((json) => _jsonToReview(json)).toList();
      debugPrint('Loaded ${reviews.length} reviews');
      
      return reviews;
    } catch (e) {
      debugPrint('Get all reviews error: $e');
      return [];
    }
  }

  /// Returns reviews for [restaurantId], newest first.
  Future<List<Review>> getRestaurantReviews(String restaurantId) async {
    try {
      final allReviews = await getAllReviews();
      final filtered = allReviews
          .where((r) => r.restaurantId == restaurantId)
          .toList();
      
      // Sort by date, newest first
      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      return filtered;
    } catch (e) {
      debugPrint('Get restaurant reviews error: $e');
      return [];
    }
  }

  /// Returns the average star rating for [restaurantId].
  ///
  /// Defaults to **5.0** when there are no reviews.
  Future<double> getAverageRating(String restaurantId) async {
    try {
      final reviews = await getRestaurantReviews(restaurantId);
      
      if (reviews.isEmpty) {
        return 5.0; // Default rating
      }
      
      final sum = reviews.fold<int>(0, (sum, review) => sum + review.rating);
      return sum / reviews.length;
    } catch (e) {
      debugPrint('Get average rating error: $e');
      return 5.0;
    }
  }

  /// Returns the number of reviews for [restaurantId].
  Future<int> getReviewCount(String restaurantId) async {
    try {
      final reviews = await getRestaurantReviews(restaurantId);
      return reviews.length;
    } catch (e) {
      debugPrint('Get review count error: $e');
      return 0;
    }
  }

  /// Returns `true` if [userEmail] has already reviewed [restaurantId].
  Future<bool> hasUserReviewed(String restaurantId, String userEmail) async {
    try {
      final reviews = await getRestaurantReviews(restaurantId);
      return reviews.any((r) => r.userEmail == userEmail);
    } catch (e) {
      debugPrint('Has user reviewed error: $e');
      return false;
    }
  }

  /// Deletes the review with [reviewId].
  Future<void> deleteReview(String reviewId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final reviews = await getAllReviews();
      reviews.removeWhere((r) => r.id == reviewId);
      
      final jsonList = reviews.map((r) => {
        'id': r.id,
        'restaurant_id': r.restaurantId,
        'user_name': r.userName,
        'user_email': r.userEmail,
        'rating': r.rating,
        'comment': r.comment,
        'created_at': r.createdAt.toIso8601String(),
      }).toList();
      
      await prefs.setString(_reviewsKey, jsonEncode(jsonList));
    } catch (e) {
      debugPrint('Delete review error: $e');
      rethrow;
    }
  }

  // ────────────────────────────────────────────────────────────
  // Private helpers
  // ────────────────────────────────────────────────────────────

  Review _jsonToReview(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as String,
      restaurantId: json['restaurant_id'] as String,
      userName: json['user_name'] as String,
      userEmail: json['user_email'] as String,
      rating: json['rating'] as int,
      comment: json['comment'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
