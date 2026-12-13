import 'package:flutter_test/flutter_test.dart';
import 'package:open_air/src/format.dart';

void main() {
  test('formats clocks and file sizes', () {
    expect(formatClock(const Duration(minutes: 3, seconds: 5)), '3:05');
    expect(formatClock(const Duration(hours: 1, minutes: 2, seconds: 3)), '1:02:03');
    expect(formatBytes(5 * 1024 * 1024), '5.0 MB');
    expect(formatTrackMeta(const Duration(minutes: 3, seconds: 5), 5 * 1024 * 1024), '3:05 · 5.0 MB');
  });
}
