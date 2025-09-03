import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_app/core/utils/validators.dart';

void main() {
  group('Validators Tests', () {
    group('Email Validation', () {
      test('should return null for valid emails', () {
        expect(Validators.validateEmail('test@example.com'), null);
        expect(Validators.validateEmail('user.name@domain.co.uk'), null);
        expect(Validators.validateEmail('test123@test-domain.com'), null);
      });

      test('should return error for invalid emails', () {
        expect(Validators.validateEmail(''), 'Email is required');
        expect(Validators.validateEmail(null), 'Email is required');
        expect(
          Validators.validateEmail('invalid-email'),
          'Please enter a valid email address',
        );
        expect(
          Validators.validateEmail('test@'),
          'Please enter a valid email address',
        );
        expect(
          Validators.validateEmail('@domain.com'),
          'Please enter a valid email address',
        );
      });
    });

    group('Password Validation', () {
      test('should return null for valid passwords', () {
        expect(Validators.validatePassword('123456'), null);
        expect(Validators.validatePassword('password123'), null);
        expect(Validators.validatePassword('VeryLongPassword123!'), null);
      });

      test('should return error for invalid passwords', () {
        expect(Validators.validatePassword(''), 'Password is required');
        expect(Validators.validatePassword(null), 'Password is required');
        expect(
          Validators.validatePassword('12345'),
          'Password must be at least 6 characters',
        );
      });
    });

    group('Username Validation', () {
      test('should return null for valid usernames', () {
        expect(Validators.validateUsername('user123'), null);
        expect(Validators.validateUsername('test_user'), null);
        expect(Validators.validateUsername('ValidUsername'), null);
      });

      test('should return error for invalid usernames', () {
        expect(Validators.validateUsername(''), 'Username is required');
        expect(Validators.validateUsername(null), 'Username is required');
        expect(
          Validators.validateUsername('ab'),
          'Username must be at least 3 characters',
        );
        expect(
          Validators.validateUsername('verylongusernamethatexceedslimit'),
          'Username must be less than 20 characters',
        );
        expect(
          Validators.validateUsername('user name'),
          'Username can only contain letters, numbers, and underscores',
        );
        expect(
          Validators.validateUsername('user-name'),
          'Username can only contain letters, numbers, and underscores',
        );
      });
    });

    group('Name Validation', () {
      test('should return null for valid names', () {
        expect(Validators.validateName('John'), null);
        expect(Validators.validateName('John Doe'), null);
        expect(Validators.validateName('Mary Jane'), null);
      });

      test('should return error for invalid names', () {
        expect(Validators.validateName(''), 'Name is required');
        expect(Validators.validateName(null), 'Name is required');
        expect(
          Validators.validateName('A'),
          'Name must be at least 2 characters',
        );
        expect(
          Validators.validateName('John123'),
          'Name can only contain letters and spaces',
        );
        expect(
          Validators.validateName('John-Doe'),
          'Name can only contain letters and spaces',
        );
      });
    });

    group('Phone Validation', () {
      test('should return null for valid phone numbers', () {
        expect(Validators.validatePhone('1234567890'), null);
        expect(Validators.validatePhone('+1234567890'), null);
        expect(Validators.validatePhone('+123456789012345'), null);
      });

      test('should return error for invalid phone numbers', () {
        expect(Validators.validatePhone(''), 'Phone number is required');
        expect(Validators.validatePhone(null), 'Phone number is required');
        expect(
          Validators.validatePhone('abc'),
          'Please enter a valid phone number',
        );
        expect(
          Validators.validatePhone('123'),
          'Please enter a valid phone number',
        );
      });
    });

    group('Price Validation', () {
      test('should return null for valid prices', () {
        expect(Validators.validatePrice('10.99'), null);
        expect(Validators.validatePrice('100'), null);
        expect(Validators.validatePrice('0.01'), null);
      });

      test('should return error for invalid prices', () {
        expect(Validators.validatePrice(''), 'Price is required');
        expect(Validators.validatePrice(null), 'Price is required');
        expect(Validators.validatePrice('abc'), 'Please enter a valid price');
        expect(Validators.validatePrice('0'), 'Please enter a valid price');
        expect(Validators.validatePrice('-10'), 'Please enter a valid price');
      });
    });

    group('Required Field Validation', () {
      test('should return null for non-empty values', () {
        expect(Validators.validateRequired('test', 'Field'), null);
        expect(Validators.validateRequired('123', 'Number'), null);
      });

      test('should return error for empty values', () {
        expect(Validators.validateRequired('', 'Field'), 'Field is required');
        expect(Validators.validateRequired(null, 'Field'), 'Field is required');
      });
    });
  });
}
