import 'package:flutter_test/flutter_test.dart';
import 'package:yelp_recommendation_system/utils/validators.dart';

/*
This unit test verifies the functionality of the isPasswordStrong function
from the validators.dart file. The tests are grouped under 'Password Strength Validation'.

Each test case checks a specific condition to ensure the password validation logic works correctly:

1. 'Password too short' - Verifies that a password with less than 8 characters returns false.
2. 'Password missing uppercase' - Ensures a password without any uppercase letters returns false.
3. 'Password missing lowercase' - Ensures a password without any lowercase letters returns false.
4. 'Password missing number' - Ensures a password without any numeric digits returns false.
5. 'Password missing special character' - Ensures a password without any special characters returns false.
6. 'Strong password' - Verifies that a password meeting all strength criteria returns true.

These tests confirm that the isPasswordStrong function enforces the required password complexity rules.
*/

void main() {
  group('Password Strength Validation', () {
    test('Password too short', () {
      expect(isPasswordStrong('Pass1!'), false);
    });

    test('Password missing uppercase', () {
      expect(isPasswordStrong('password1!'), false);
    });

    test('Password missing lowercase', () {
      expect(isPasswordStrong('PASSWORD1!'), false);
    });

    test('Password missing number', () {
      expect(isPasswordStrong('Password!'), false);
    });

    test('Password missing special character', () {
      expect(isPasswordStrong('Password1'), false);
    });

    test('Strong password', () {
      expect(isPasswordStrong('Password1!'), true);
    });
  });
}
