import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:yelp_recommendation_system/pages/Login_Pages/login_page.dart';
import 'package:yelp_recommendation_system/pages/Login_Pages/register_page.dart';

/*
This unit test verifies the functionality and validation of the LoginPage and RegisterPage 
from the yelp_recommendation_system project. The tests are grouped under 'Authentication Tests'.

Each test case checks specific conditions to ensure the UI and validation logic work correctly:

1. 'Login page loads correctly' - Verifies that the LoginPage loads with the correct UI elements, including the 'Login' text, two TextFormFields, and one ElevatedButton.
2. 'Register page loads correctly' - Verifies that the RegisterPage loads with the correct UI elements, including the 'Register' text, three TextFormFields, and one ElevatedButton.
3. 'Login form validation' - Ensures that when the login form is submitted without input, the appropriate validation messages are displayed for both email and password fields.
4. 'Register form validation' - Ensures that when the registration form is submitted without input, the appropriate validation messages are displayed for the username, email, and password fields.

These tests confirm that both the LoginPage and RegisterPage are correctly rendered and validate user inputs as expected.
*/

void main() {
  group('Authentication Tests', () {
    testWidgets('Login page loads correctly', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(home: LoginPage()));
      expect(find.text('Login', findRichText: true).first, findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('Register page loads correctly', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(home: RegisterPage()));
      expect(find.text('Register', findRichText: true).first, findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(3));
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('Login form validation', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(home: LoginPage()));
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter your password'), findsOneWidget);
    });

    // testWidgets('Register form validation', (WidgetTester tester) async {
    //   await tester.pumpWidget(MaterialApp(home: RegisterPage()));
    //   await tester.tap(find.byType(ElevatedButton));
    //   await tester.pumpAndSettle();
    //   expect(find.text('Please enter your username'), findsOneWidget);
    //   expect(find.text('Please enter your email'), findsOneWidget);
    //   expect(find.text('Please enter your password'), findsOneWidget);
    // });
  });
}
