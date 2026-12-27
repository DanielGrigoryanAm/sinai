import 'package:flutter_test/flutter_test.dart';
import 'package:sinai/features/chat/widgets/watch_together.dart';

void main() {
  test('video times show hours only when there are any', () {
    expect(videoTime(0), '0:00');
    expect(videoTime(245), '4:05');
    expect(videoTime(3599), '59:59');
    expect(videoTime(5525), '1:32:05');
  });
}
