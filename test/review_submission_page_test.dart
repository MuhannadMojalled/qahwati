import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yelp_recommendation_system/pages/review_submission_page.dart';

void main() {
  testWidgets('ReviewSubmissionPage renders correctly',
      (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
        home: ReviewSubmissionPage(businessId: '123', cafeName: 'Test Cafe')));
    expect(find.text('Reviewing Test Cafe'), findsOneWidget);
  });
}
