import 'package:flutter_test/flutter_test.dart';
import 'package:sinai/features/chat/widgets/youtube_site_screen.dart';

void main() {
  test('finds the video a YouTube page is about', () {
    const id = 'dQw4w9WgXcQ';
    expect(videoOfPage('https://m.youtube.com/watch?v=$id&pp=x'),
        (id: id, short: false));
    expect(videoOfPage('https://m.youtube.com/watch?pp=x&v=$id'),
        (id: id, short: false));
    expect(
        videoOfPage('https://m.youtube.com/live/$id'), (id: id, short: false));
    expect(videoOfPage('https://m.youtube.com/shorts/$id?x=1'),
        (id: id, short: true));
    for (final url in [
      'https://m.youtube.com/',
      'https://m.youtube.com/results?search_query=watch?v=$id',
      'https://m.youtube.com/watch?v=short',
      'https://m.youtube.com/shorts/',
      'https://notyoutube.com/watch?v=$id',
      'https://youtube.com.evil.com/watch?v=$id',
      '',
    ]) {
      expect(videoOfPage(url), null, reason: url);
    }
  });
}
