import '../models/user.dart';
import '../../services/database_service.dart';
import '../../core/constants/app_constants.dart';

class UserRepository {
  final DatabaseService _databaseService = DatabaseService();

  /// Create a new user
  Future<int?> createUser(User user, String passwordHash) async {
    try {
      final db = await _databaseService.database;
      final userMap = user.toMap();
      userMap['password_hash'] = passwordHash;
      userMap.remove('id'); // Remove id for auto increment

      final id = await db.insert(AppConstants.usersTable, userMap);
      return id;
    } catch (e) {
      print('Error creating user: $e');
      return null;
    }
  }

  /// Get user by ID
  Future<User?> getUserById(int id) async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query(
        AppConstants.usersTable,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (maps.isNotEmpty) {
        return User.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('Error getting user by ID: $e');
      return null;
    }
  }

  /// Get user by username or email
  Future<User?> getUserByUsernameOrEmail(String username, String email) async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query(
        AppConstants.usersTable,
        where: 'username = ? OR email = ?',
        whereArgs: [username, email],
        limit: 1,
      );

      if (maps.isNotEmpty) {
        return User.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('Error getting user by username/email: $e');
      return null;
    }
  }

  /// Update user information
  Future<bool> updateUser(User user) async {
    try {
      final db = await _databaseService.database;
      final userMap = user.toMap();
      userMap.remove(
        'password_hash',
      ); // Don't update password through this method

      final count = await db.update(
        AppConstants.usersTable,
        userMap,
        where: 'id = ?',
        whereArgs: [user.id],
      );

      return count > 0;
    } catch (e) {
      print('Error updating user: $e');
      return false;
    }
  }

  /// Update user password
  Future<bool> updatePassword(int userId, String passwordHash) async {
    try {
      final db = await _databaseService.database;
      final count = await db.update(
        AppConstants.usersTable,
        {
          'password_hash': passwordHash,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [userId],
      );

      return count > 0;
    } catch (e) {
      print('Error updating password: $e');
      return false;
    }
  }

  /// Verify user password
  Future<bool> verifyPassword(int userId, String password) async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query(
        AppConstants.usersTable,
        columns: ['password_hash'],
        where: 'id = ?',
        whereArgs: [userId],
        limit: 1,
      );

      if (maps.isNotEmpty) {
        final storedHash = maps.first['password_hash'] as String;
        // In a real app, you'd use proper password hashing like bcrypt
        // For this demo, we'll use simple SHA-256 comparison
        final inputHash = _hashPassword(password);
        return storedHash == inputHash;
      }
      return false;
    } catch (e) {
      print('Error verifying password: $e');
      return false;
    }
  }

  /// Delete user
  Future<bool> deleteUser(int userId) async {
    try {
      final db = await _databaseService.database;
      final count = await db.delete(
        AppConstants.usersTable,
        where: 'id = ?',
        whereArgs: [userId],
      );

      return count > 0;
    } catch (e) {
      print('Error deleting user: $e');
      return false;
    }
  }

  /// Get all users (admin function)
  Future<List<User>> getAllUsers() async {
    try {
      final db = await _databaseService.database;
      final maps = await db.query(AppConstants.usersTable);

      return maps.map((map) => User.fromMap(map)).toList();
    } catch (e) {
      print('Error getting all users: $e');
      return [];
    }
  }

  /// Simple password hashing (same as in AuthService)
  String _hashPassword(String password) {
    // This should match the implementation in AuthService
    // For demo purposes, we'll return the password as-is
    // In production, use proper password hashing like bcrypt
    return password;
  }
}
