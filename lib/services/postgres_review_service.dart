import 'package:flutter/foundation.dart';
import 'package:postgres/postgres.dart';
import '../models/review.dart';

/// Handles all review persistence using PostgreSQL database.
///
/// Reviews are stored in a shared database accessible to all users.
class PostgresReviewService {
  static PostgresReviewService? _instance;
  Connection? _connection;

  // Database configuration
  static const String _host = 'localhost';
  static const int _port = 5432;
  static const String _database = 'sali_resto';
  static const String _username = 'postgres';
  static const String _password = '1234';

  PostgresReviewService._();

  static PostgresReviewService get instance {
    _instance ??= PostgresReviewService._();
    return _instance!;
  }

  /// Initialize database connection and create table if needed
  Future<Connection> _getConnection() async {
    if (_connection != null) {
      return _connection!;
    }

    try {
      _connection = await Connection.open(
        Endpoint(
          host: _host,
          port: _port,
          database: _database,
          username: _username,
          password: _password,
        ),
        settings: ConnectionSettings(
          sslMode: SslMode.disable,
        ),
      );

      // Create reviews table if it doesn't exist
      await _connection!.execute('''
        CREATE TABLE IF NOT EXISTS reviews (
          id TEXT PRIMARY KEY,
          restaurant_id TEXT NOT NULL,
          user_name TEXT NOT NULL,
          user_email TEXT NOT NULL,
          rating INTEGER NOT NULL,
          comment TEXT NOT NULL,
          created_at TIMESTAMP NOT NULL
        )
      ''');

      // Create index for faster restaurant queries
      await _connection!.execute('''
        CREATE INDEX IF NOT EXISTS idx_reviews_restaurant 
        ON reviews(restaurant_id)
      ''');

      debugPrint('PostgreSQL connection established');
      return _connection!;
    } catch (e) {
      debugPrint('PostgreSQL connection error: $e');
      rethrow;
    }
  }

  /// Saves [review] to the database.
  Future<void> addReview(Review review) async {
    try {
      final conn = await _getConnection();
      
      await conn.execute(
        '''
        INSERT INTO reviews (id, restaurant_id, user_name, user_email, rating, comment, created_at)
        VALUES (\$1, \$2, \$3, \$4, \$5, \$6, \$7)
        ''',
        parameters: [
          review.id,
          review.restaurantId,
          review.userName,
          review.userEmail,
          review.rating,
          review.comment,
          review.createdAt,
        ],
      );

      debugPrint('Review added to PostgreSQL: ${review.id}');
    } catch (e) {
      debugPrint('Add review error: $e');
      rethrow;
    }
  }

  /// Returns reviews for [restaurantId], newest first.
  Future<List<Review>> getRestaurantReviews(String restaurantId) async {
    try {
      final conn = await _getConnection();
      
      final result = await conn.execute(
        '''
        SELECT id, restaurant_id, user_name, user_email, rating, comment, created_at
        FROM reviews
        WHERE restaurant_id = \$1
        ORDER BY created_at DESC
        ''',
        parameters: [restaurantId],
      );

      final reviews = result.map((row) {
        return Review(
          id: row[0] as String,
          restaurantId: row[1] as String,
          userName: row[2] as String,
          userEmail: row[3] as String,
          rating: row[4] as int,
          comment: row[5] as String,
          createdAt: row[6] as DateTime,
        );
      }).toList();

      debugPrint('Loaded ${reviews.length} reviews for restaurant $restaurantId');
      return reviews;
    } catch (e) {
      debugPrint('Get restaurant reviews error: $e');
      return [];
    }
  }

  /// Returns the average star rating for [restaurantId].
  Future<double> getAverageRating(String restaurantId) async {
    try {
      final conn = await _getConnection();
      
      final result = await conn.execute(
        '''
        SELECT AVG(rating) as avg_rating
        FROM reviews
        WHERE restaurant_id = \$1
        ''',
        parameters: [restaurantId],
      );

      if (result.isEmpty || result.first[0] == null) {
        return 5.0; // Default rating when no reviews
      }

      return (result.first[0] as num).toDouble();
    } catch (e) {
      debugPrint('Get average rating error: $e');
      return 5.0;
    }
  }

  /// Returns the number of reviews for [restaurantId].
  Future<int> getReviewCount(String restaurantId) async {
    try {
      final conn = await _getConnection();
      
      final result = await conn.execute(
        '''
        SELECT COUNT(*) as count
        FROM reviews
        WHERE restaurant_id = \$1
        ''',
        parameters: [restaurantId],
      );

      return result.first[0] as int;
    } catch (e) {
      debugPrint('Get review count error: $e');
      return 0;
    }
  }

  /// Returns all reviews in the database.
  Future<List<Review>> getAllReviews() async {
    try {
      final conn = await _getConnection();
      
      final result = await conn.execute(
        '''
        SELECT id, restaurant_id, user_name, user_email, rating, comment, created_at
        FROM reviews
        ORDER BY created_at DESC
        ''',
      );

      return result.map((row) {
        return Review(
          id: row[0] as String,
          restaurantId: row[1] as String,
          userName: row[2] as String,
          userEmail: row[3] as String,
          rating: row[4] as int,
          comment: row[5] as String,
          createdAt: row[6] as DateTime,
        );
      }).toList();
    } catch (e) {
      debugPrint('Get all reviews error: $e');
      return [];
    }
  }

  /// Deletes the review with [reviewId].
  Future<void> deleteReview(String reviewId) async {
    try {
      final conn = await _getConnection();
      
      await conn.execute(
        'DELETE FROM reviews WHERE id = \$1',
        parameters: [reviewId],
      );

      debugPrint('Review deleted: $reviewId');
    } catch (e) {
      debugPrint('Delete review error: $e');
      rethrow;
    }
  }

  /// Close the database connection
  Future<void> close() async {
    await _connection?.close();
    _connection = null;
    debugPrint('PostgreSQL connection closed');
  }
}
