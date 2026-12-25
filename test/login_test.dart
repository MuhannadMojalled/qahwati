import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:qahwati/main.dart' as app;
import 'package:qahwati/pages/Login_Pages/login_page.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/mockito.dart';

class MockClient extends Mock implements http.Client {}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Login Integration Test', () {
    late MockClient mockClient;

    setUp(() {
      mockClient = MockClient();
    });

    testWidgets('Login success scenario', (WidgetTester tester) async {
      when(mockClient.post(any,
              headers: anyNamed('headers'), body: anyNamed('body')))
          .thenAnswer((_) async =>
              http.Response('{"access_token": "fake_token"}', 200));

      app.main();
      await tester.pumpAndSettle();

      // Navigate to login page
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      // Fill in login form
      await tester.enterText(
          find.byType(TextFormField).at(0), 'test@example.com');
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      // Verify navigation to home page
      expect(find.byType(LoginPage), findsNothing);
      expect(find.text('Select State and City'), findsOneWidget);
    });

    testWidgets('Login failure scenario', (WidgetTester tester) async {
      when(mockClient.post(any,
              headers: anyNamed('headers'), body: anyNamed('body')))
          .thenAnswer((_) async =>
              http.Response('{"error": "Invalid credentials"}', 401));

      app.main();
      await tester.pumpAndSettle();

      // Navigate to login page
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      // Fill in login form with incorrect credentials
      await tester.enterText(
          find.byType(TextFormField).at(0), 'wrong@example.com');
      await tester.enterText(find.byType(TextFormField).at(1), 'wrongpassword');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      // Verify error message
      expect(find.text('Login failed'), findsOneWidget);
    });
  });
}
