import 'package:flutter_driver/flutter_driver.dart';
import 'package:test/test.dart';

void main() {
  group('UI Responsiveness Test', () {
    late FlutterDriver driver;

    setUpAll(() async {
      driver = await FlutterDriver.connect();
    });

    tearDownAll(() async {
      if (driver != null) {
        driver.close();
      }
    });

    test('measure scrolling performance', () async {
      // Navigate to the cafe list page
      await driver.tap(find.text('Select State and City'));
      await driver.tap(find.text('Arizona'));
      await driver.tap(find.text('Tucson'));
      await driver.tap(find.text('Next'));

      // Find the list view
      final listFinder = find.byType('ListView');

      // Measure scrolling performance
      final scrollingTimeline = await driver.traceAction(() async {
        await driver.scroll(listFinder, 0, -300, Duration(milliseconds: 500));
        await Future.delayed(Duration(milliseconds: 500));
        await driver.scroll(listFinder, 0, 300, Duration(milliseconds: 500));
      });

      final scrollingSummary = TimelineSummary.summarize(scrollingTimeline);
      scrollingSummary.writeSummaryToFile('scrolling_performance',
          pretty: true);

      final avgFrameBuildTime =
          scrollingSummary.computeAverageFrameBuildTimeMillis();
      print('Average frame build time during scrolling: $avgFrameBuildTime ms');

      expect(avgFrameBuildTime, lessThan(16));
    });

    test('measure navigation performance', () async {
      // Measure navigation performance
      final navigationTimeline = await driver.traceAction(() async {
        await driver.tap(find.text('Cafes in Tucson'));
        await driver.waitFor(find.text('Cafe Details'));
        await driver.tap(find.byType('BackButton'));
        await driver.waitFor(find.text('Cafes in Tucson'));
      });

      final navigationSummary = TimelineSummary.summarize(navigationTimeline);
      navigationSummary.writeSummaryToFile('navigation_performance',
          pretty: true);

      final avgFrameBuildTime =
          navigationSummary.computeAverageFrameBuildTimeMillis();
      print(
          'Average frame build time during navigation: $avgFrameBuildTime ms');

      expect(avgFrameBuildTime, lessThan(100));
    });
  });
}
