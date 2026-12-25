import 'package:flutter_driver/flutter_driver.dart';
import 'package:test/test.dart';

void main() {
  group('App Launch Performance Test', () {
    late FlutterDriver driver;

    setUpAll(() async {
      driver = await FlutterDriver.connect();
    });

    tearDownAll(() async {
      if (driver != null) {
        driver.close();
      }
    });

    test('measure app launch time', () async {
      // The initial route of your app
      final timeline = await driver.traceAction(() async {
        await driver.waitFor(find.text('Select State and City'));
      });

      // Convert the Timeline into a TimelineSummary
      final summary = TimelineSummary.summarize(timeline);

      // Save the summary to disk
      summary.writeSummaryToFile('app_launch_timeline', pretty: true);

      // Measure the average frame build time in milliseconds
      final avgFrameBuildTime = summary.computeAverageFrameBuildTimeMillis();
      print('Average frame build time: $avgFrameBuildTime ms');

      // Measure the worst frame build time in milliseconds
      final worstFrameBuildTime = summary.computeWorstFrameBuildTimeMillis();
      print('Worst frame build time: $worstFrameBuildTime ms');

      // Measure the number of frames that missed the 16ms frame budget
      final missedFrames = summary.countFrames(
        excludeFirstFrame: true,
        frameInterval: Duration(milliseconds: 16),
      );
      print('Number of frames that missed 16ms frame budget: $missedFrames');

      // Assert that the averageFrameBuildTime is within acceptable limits
      expect(avgFrameBuildTime, lessThan(100));

      // Assert that the worstFrameBuildTime is within acceptable limits
      expect(worstFrameBuildTime, lessThan(500));

      // Assert that the number of missed frames is within acceptable limits
      expect(missedFrames, lessThan(5));
    });
  });
}
