import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mockito/mockito.dart';
import 'package:yelp_recommendation_system/main.dart' as app;
import 'package:yelp_recommendation_system/pages/review_submission_page.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/*
    Integration Test for Review Submission Flow

 This test simulates the process of submitting a review in the app.
 The test includes:
 - Mocking the FlutterSecureStorage to avoid MissingPluginException during tests.
 - Initializing the app and navigating to the ReviewSubmissionPage.
 - Simulating user actions such as setting a rating, entering review text, and submitting the review.
 - Verifying that the correct UI elements and dialogs are displayed at each step.
*/

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final mockStorage = MockFlutterSecureStorage();

  setUpAll(() {
    // Mock the read method to return a token
    when(mockStorage.read(key: 'token')).thenAnswer((_) async => 'mock_token');
  });

  testWidgets('Submit a review', (WidgetTester tester) async {
    // Start the app
    app.main();
    await tester.pumpAndSettle();

    // Navigate to the ReviewSubmissionPage
    await tester.pumpWidget(MaterialApp(
      home: ReviewSubmissionPage(businessId: '123', cafeName: 'Test Cafe'),
    ));
    await tester.pumpAndSettle();

    // Verify that we're on the ReviewSubmissionPage
    expect(find.text('Reviewing Test Cafe'), findsOneWidget);

    // Set the rating
    await tester.tap(find.byType(Icon).at(3)); // 4-star rating
    await tester.pumpAndSettle();

    // Enter review text
    await tester.enterText(
        find.byType(TextFormField), 'This is a test review.');
    await tester.pumpAndSettle();

    // Submit the review
    await tester.tap(find.text('Submit Review'));
    await tester.pumpAndSettle();

    // Verify that a success dialog is shown
    expect(find.text('Review submitted successfully'), findsOneWidget);

    // Close the dialog
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Verify that we're back on the previous page
    expect(find.byType(ReviewSubmissionPage), findsNothing);
  });
}
