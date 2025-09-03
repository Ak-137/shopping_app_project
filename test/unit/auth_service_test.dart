import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/services/auth_service.dart';
import 'package:shopping_app/data/models/user.dart';

void main() {
  group('AuthService Tests', () {
    late AuthService authService;

    setUp(() {
      authService = AuthService();
    });

    test('should not be logged in initially', () {
      expect(authService.isLoggedIn, false);
      expect(authService.currentUser, null);
    });

    test('should validate user registration data', () {
      // Test data validation
      final validUser = User(
        username: 'testuser',
        email: 'test@example.com',
        firstName: 'Test',
        lastName: 'User',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(validUser.username, 'testuser');
      expect(validUser.email, 'test@example.com');
      expect(validUser.fullName, 'Test User');
    });

    test('should create AuthResult objects correctly', () {
      final user = User(
        id: 1,
        username: 'testuser',
        email: 'test@example.com',
        firstName: 'Test',
        lastName: 'User',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final successResult = AuthResult.success(user);
      expect(successResult.isSuccess, true);
      expect(successResult.user, user);
      expect(successResult.errorMessage, null);

      final failureResult = AuthResult.failure('Test error');
      expect(failureResult.isSuccess, false);
      expect(failureResult.user, null);
      expect(failureResult.errorMessage, 'Test error');
    });
  });
}
