import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/review.dart';

/// Handles all review operations via REST API.
class ApiReviewService {
  // Use local IP address for mobile devices to connect to backend
  // Change this to your computer's IP address when running on physical device
  static const String _baseUrl = 'http://192.168.5.213:3000/api';

  /// Saves [review] to the database via API.
  Future<void> addReview(Review review) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/reviews'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'id': review.id,
          'restaurant_id': review.restaurantId,
          'user_name': review.userName,
          'user_email': review.userEmail,
          'rating': review.rating,
          'comment': review.comment,
          'created_at': review.createdAt.toIso8601String(),
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to add review: ${response.body}');
      }

      debugPrint('Review added successfully');
    } catch (e) {
      debugPrint('Add review error: $e');
      rethrow;
    }
  }

  /// Returns reviews for [restaurantId], newest first.
  Future<List<Review>> getRestaurantReviews(String restaurantId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/reviews/$restaurantId'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to fetch reviews: ${response.body}');
      }

      final List<dynamic> jsonList = jsonDecode(response.body);
      final reviews = jsonList.map((json) => Review(
        id: json['id'] as String,
        restaurantId: json['restaurant_id'] as String,
        userName: json['user_name'] as String,
        userEmail: json['user_email'] as String,
        rating: json['rating'] as int,
        comment: json['comment'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
      )).toList();

      debugPrint('Loaded ${reviews.length} reviews for restaurant $restaurantId');
      return reviews;
    } catch (e) {
      debugPrint('Get restaurant reviews error: $e');
      return [];
    }
  }

  /// Returns the average star rating and count for [restaurantId].
  Future<Map<String, dynamic>> getAverageRating(String restaurantId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/reviews/$restaurantId/average'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to fetch average rating: ${response.body}');
      }

      final data = jsonDecode(response.body);
      return {
        'average': (data['average'] as num).toDouble(),
        'count': data['count'] as int,
      };
    } catch (e) {
      debugPrint('Get average rating error: $e');
      return {'average': 5.0, 'count': 0};
    }
  }

  /// Returns the number of reviews for [restaurantId].
  Future<int> getReviewCount(String restaurantId) async {
    try {
      final data = await getAverageRating(restaurantId);
      return data['count'] as int;
    } catch (e) {
      debugPrint('Get review count error: $e');
      return 0;
    }
  }

  /// Deletes the review with [reviewId].
  Future<void> deleteReview(String reviewId) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/reviews/$reviewId'),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete review: ${response.body}');
      }

      debugPrint('Review deleted: $reviewId');
    } catch (e) {
      debugPrint('Delete review error: $e');
      rethrow;
    }
  }
}
