import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yelp_recommendation_system/pages/cafe_list_page.dart';

void main() {
  testWidgets('CafeListPage renders correctly', (WidgetTester tester) async {
    await tester
        .pumpWidget(const MaterialApp(home: CafeListPage(city: 'New Orleans')));
    expect(find.text('Cafes in New Orleans'), findsOneWidget);
  });
}
