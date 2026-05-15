import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database_service.dart';

/// Handles user registration, login, and session management.
///
/// • Accounts are persisted in the `users` SQLite table.
/// • The active session (logged-in user's email) is kept in
///   SharedPreferences — a single lightweight string, which is
///   exactly what SharedPreferences is designed for.
class AuthService {
  static const _sessionKey = 'session_user_email';

  // ────────────────────────────────────────────────────────────
  // Public API
  // ────────────────────────────────────────────────────────────

  /// Register a new user.
  /// Returns `false` if the email is already taken.
  Future<bool> register(String email, String password, String name) async {
    try {
      final db = await DatabaseService.instance.db;
      final normalizedEmail = email.trim().toLowerCase();

      debugPrint('=== REGISTRATION ATTEMPT ===');
      debugPrint('Input email: $email');
      debugPrint('Normalized email: $normalizedEmail');

      // Check for duplicate email (since we store emails in lowercase, direct comparison works)
      final existing = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [normalizedEmail],
        limit: 1,
      );
      
      debugPrint('Existing users with this email: ${existing.length}');
      
      if (existing.isNotEmpty) {
        debugPrint('Registration failed: Email already exists - $normalizedEmail');
        debugPrint('Existing user: ${existing.first}');
        return false;
      }

      // Check all users in database
      final allUsers = await db.query('users');
      debugPrint('Total users in database: ${allUsers.length}');
      for (var user in allUsers) {
        debugPrint('  - ${user['email']}');
      }

      await db.insert('users', {
        'email': normalizedEmail,
        'password': password,
        'name': name,
        'registered_at': DateTime.now().toIso8601String(),
      });

      debugPrint('Registration successful: $normalizedEmail');
      return true;
    } catch (e) {
      debugPrint('Registration error: $e');
      return false;
    }
  }

  /// Login with [email] and [password].
  /// Returns the user map on success, `null` on invalid credentials.
  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final db = await DatabaseService.instance.db;
      final normalizedEmail = email.trim().toLowerCase();

      final rows = await db.query(
        'users',
        where: 'email = ? AND password = ?',
        whereArgs: [normalizedEmail, password],
        limit: 1,
      );

      if (rows.isEmpty) {
        debugPrint('Login failed: Invalid credentials for $normalizedEmail');
        return null;
      }

      final user = Map<String, dynamic>.from(rows.first);

      // Persist session
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_sessionKey, normalizedEmail);

      debugPrint('Login successful: $normalizedEmail');
      return user;
    } catch (e) {
      debugPrint('Login error: $e');
      return null;
    }
  }

  /// Returns `true` when a user session is active.
  Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString(_sessionKey);
      return email != null && email.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Returns the currently logged-in user, or `null` if not logged in.
  Future<Map<String, dynamic>?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString(_sessionKey);
      if (email == null || email.isEmpty) return null;

      final db = await DatabaseService.instance.db;
      final rows = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
        limit: 1,
      );

      return rows.isEmpty ? null : Map<String, dynamic>.from(rows.first);
    } catch (e) {
      debugPrint('Get current user error: $e');
      return null;
    }
  }

  /// Logs out the current user by clearing the session.
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_sessionKey);
    } catch (e) {
      debugPrint('Logout error: $e');
    }
  }

  /// Returns all registered users (useful for admin/debug).
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final db = await DatabaseService.instance.db;
      return await db.query('users', orderBy: 'registered_at DESC');
    } catch (e) {
      debugPrint('Get all users error: $e');
      return [];
    }
  }

  /// Clear all users (for testing/debugging only)
  Future<void> clearAllUsers() async {
    try {
      final db = await DatabaseService.instance.db;
      await db.delete('users');
      debugPrint('All users cleared');
    } catch (e) {
      debugPrint('Clear users error: $e');
    }
  }
}
