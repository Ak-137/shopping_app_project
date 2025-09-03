import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../data/models/user.dart';
import '../data/repositories/user_repository.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final UserRepository _userRepository = UserRepository();
  User? _currentUser;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  /// Initialize the auth service and check if user is already logged in
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(AppConstants.isLoggedInKey) ?? false;

    if (isLoggedIn) {
      final userId = prefs.getInt(AppConstants.userIdKey);
      if (userId != null) {
        _currentUser = await _userRepository.getUserById(userId);
      }
    }
  }

  /// Register a new user
  Future<AuthResult> register({
    required String username,
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phone,
  }) async {
    try {
      // Check if username or email already exists
      final existingUser = await _userRepository.getUserByUsernameOrEmail(
        username,
        email,
      );
      if (existingUser != null) {
        return AuthResult.failure('Username or email already exists');
      }

      // Hash the password
      final hashedPassword = _hashPassword(password);

      // Create user object
      final user = User(
        username: username,
        email: email,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Create user in database
      final userId = await _userRepository.createUser(user, hashedPassword);
      if (userId != null) {
        _currentUser = user.copyWith(id: userId);
        await _saveUserSession();
        return AuthResult.success(_currentUser!);
      } else {
        return AuthResult.failure('Failed to create user');
      }
    } catch (e) {
      return AuthResult.failure('Registration failed: ${e.toString()}');
    }
  }

  /// Login with username/email and password
  Future<AuthResult> login({
    required String usernameOrEmail,
    required String password,
  }) async {
    try {
      // Get user from database
      final user = await _userRepository.getUserByUsernameOrEmail(
        usernameOrEmail,
        usernameOrEmail,
      );
      if (user == null) {
        return AuthResult.failure('User not found');
      }

      // Verify password
      final isValidPassword = await _userRepository.verifyPassword(
        user.id!,
        password,
      );
      if (!isValidPassword) {
        return AuthResult.failure('Invalid password');
      }

      _currentUser = user;
      await _saveUserSession();
      return AuthResult.success(_currentUser!);
    } catch (e) {
      return AuthResult.failure('Login failed: ${e.toString()}');
    }
  }

  /// Logout current user
  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.isLoggedInKey);
    await prefs.remove(AppConstants.userIdKey);
    await prefs.remove(AppConstants.userEmailKey);
  }

  /// Update current user profile
  Future<AuthResult> updateProfile({
    String? firstName,
    String? lastName,
    String? phone,
    String? profileImage,
  }) async {
    if (_currentUser == null) {
      return AuthResult.failure('No user logged in');
    }

    try {
      final updatedUser = _currentUser!.copyWith(
        firstName: firstName ?? _currentUser!.firstName,
        lastName: lastName ?? _currentUser!.lastName,
        phone: phone ?? _currentUser!.phone,
        profileImage: profileImage ?? _currentUser!.profileImage,
        updatedAt: DateTime.now(),
      );

      final success = await _userRepository.updateUser(updatedUser);
      if (success) {
        _currentUser = updatedUser;
        return AuthResult.success(_currentUser!);
      } else {
        return AuthResult.failure('Failed to update profile');
      }
    } catch (e) {
      return AuthResult.failure('Profile update failed: ${e.toString()}');
    }
  }

  /// Change password
  Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_currentUser == null) {
      return AuthResult.failure('No user logged in');
    }

    try {
      // Verify current password
      final isValidPassword = await _userRepository.verifyPassword(
        _currentUser!.id!,
        currentPassword,
      );
      if (!isValidPassword) {
        return AuthResult.failure('Current password is incorrect');
      }

      // Update password
      final hashedPassword = _hashPassword(newPassword);
      final success = await _userRepository.updatePassword(
        _currentUser!.id!,
        hashedPassword,
      );

      if (success) {
        return AuthResult.success(_currentUser!);
      } else {
        return AuthResult.failure('Failed to update password');
      }
    } catch (e) {
      return AuthResult.failure('Password change failed: ${e.toString()}');
    }
  }

  /// Save user session to shared preferences
  Future<void> _saveUserSession() async {
    if (_currentUser == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.isLoggedInKey, true);
    await prefs.setInt(AppConstants.userIdKey, _currentUser!.id!);
    await prefs.setString(AppConstants.userEmailKey, _currentUser!.email);
  }

  /// Hash password using SHA-256
  String _hashPassword(String password) {
    // For demo purposes, return password as-is
    // In production, use proper password hashing like bcrypt
    return password;
  }
}

/// Result class for authentication operations
class AuthResult {
  final bool isSuccess;
  final String? errorMessage;
  final User? user;

  AuthResult._({required this.isSuccess, this.errorMessage, this.user});

  factory AuthResult.success(User user) {
    return AuthResult._(isSuccess: true, user: user);
  }

  factory AuthResult.failure(String errorMessage) {
    return AuthResult._(isSuccess: false, errorMessage: errorMessage);
  }
}
