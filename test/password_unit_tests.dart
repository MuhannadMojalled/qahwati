import 'package:flutter_test/flutter_test.dart';
import 'package:qahwati/pages/Login_Pages/register_page.dart';

void main() {
  group('Password Strength Tests', () {
    late RegisterPageState registerPageState;

    setUp(() {
      registerPageState = RegisterPageState();
    });

    test('Password is too short', () {
      registerPageState.evaluatePasswordStrength('short');
      expect(
          registerPageState._passwordStrengthMessage, 'Password is too short');
    });

    test('Password needs uppercase letter', () {
      registerPageState.evaluatePasswordStrength('longenoughbutlowercase123!');
      expect(registerPageState._passwordStrengthMessage,
          'Add at least one uppercase letter');
    });

    test('Password needs lowercase letter', () {
      registerPageState.evaluatePasswordStrength('LONGENOUGHBUTUPPERCASE123!');
      expect(registerPageState._passwordStrengthMessage,
          'Add at least one lowercase letter');
    });

    test('Password needs number', () {
      registerPageState.evaluatePasswordStrength('LongEnoughButNoNumber!');
      expect(registerPageState._passwordStrengthMessage,
          'Add at least one number');
    });

    test('Password needs special character', () {
      registerPageState.evaluatePasswordStrength('LongEnoughButNoSpecial123');
      expect(registerPageState._passwordStrengthMessage,
          'Add at least one special character');
    });

    test('Password is strong', () {
      registerPageState.evaluatePasswordStrength('StrongPassword123!');
      expect(registerPageState._passwordStrengthMessage, 'Password is strong');
    });
  });
}
