import 'package:sinai/api/api_client.dart';

/// A video found on YouTube that plays in the app.
class YoutubeResult {
  const YoutubeResult({
    required this.videoId,
    required this.title,
    required this.channel,
    required this.duration,
    required this.live,
  });

  factory YoutubeResult.fromJson(Map<String, dynamic> json) => YoutubeResult(
        videoId: json['videoId'] as String,
        title: json['title'] as String,
        channel: json['channel'] as String,
        duration: Duration(seconds: (json['duration'] as num).toInt()),
        live: json['live'] == true,
      );

  final String videoId;
  final String title;
  final String channel;
  final Duration duration;

  /// On air now, so it has no length.
  final bool live;

  String get thumbnail => 'https://i.ytimg.com/vi/$videoId/mqdefault.jpg';
}

/// Searching YouTube through the backend, which has 100 searches a day for
/// everyone together.
abstract final class YoutubeApi {
  /// Videos for [query], best first. Null when the backend can't search
  /// (none left today): YouTube's own site still can. [country] leaves
  /// out what doesn't play there.
  static Future<List<YoutubeResult>?> search(
    String query, {
    String? country,
  }) async {
    final json = await ApiClient.instance.get('/v1/youtube/search', {
      'q': query,
      if (country != null) 'country': country,
    }) as Map<String, dynamic>;
    if (json['site'] == true) return null;
    return [
      for (final v in json['videos'] as List)
        YoutubeResult.fromJson(v as Map<String, dynamic>),
    ];
  }

  /// Whether a video plays outside YouTube: its owner may forbid it.
  static Future<bool> playable(String videoId) async {
    final json = await ApiClient.instance.get('/v1/youtube/videos/$videoId')
        as Map<String, dynamic>;
    return json['playable'] != false;
  }
}
