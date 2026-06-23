import 'package:flutter_test/flutter_test.dart';
import 'package:mankas_music/core/utils/format_utils.dart';

void main() {
  group('formatDuration', () {
    test('formats zero duration', () {
      expect(formatDuration(Duration.zero), '00:00');
    });

    test('formats seconds only', () {
      expect(formatDuration(const Duration(seconds: 45)), '00:45');
    });

    test('formats minutes and seconds', () {
      expect(formatDuration(const Duration(minutes: 3, seconds: 15)), '03:15');
    });

    test('formats hours, minutes and seconds', () {
      expect(formatDuration(const Duration(hours: 1, minutes: 23, seconds: 45)), '1:23:45');
    });

    test('formats exact minutes', () {
      expect(formatDuration(const Duration(minutes: 5)), '05:00');
    });

    test('formats exact hour', () {
      expect(formatDuration(const Duration(hours: 2)), '2:00:00');
    });

    test('pads single digits', () {
      expect(formatDuration(const Duration(minutes: 1, seconds: 5)), '01:05');
    });
  });

  group('formatDurationFromMillis', () {
    test('formats milliseconds', () {
      expect(formatDurationFromMillis(90000), '01:30');
    });

    test('formats zero milliseconds', () {
      expect(formatDurationFromMillis(0), '00:00');
    });

    test('formats large duration', () {
      expect(formatDurationFromMillis(5400000), '1:30:00');
    });
  });
}
