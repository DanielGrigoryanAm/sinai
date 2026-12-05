import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sinai/api/media_url.dart';

/// What the shared voice player is doing right now.
@immutable
class VoicePlayback {
  const VoicePlayback({
    this.url,
    this.isPlaying = false,
    this.isLoading = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
  });

  /// Voice message currently loaded, or null when idle.
  final String? url;
  final bool isPlaying;

  /// Downloading the file before playback starts.
  final bool isLoading;
  final Duration position;
  final Duration duration;
}

/// Plays voice messages. A single shared player, so starting one message
/// stops whichever was playing before.
class VoicePlayer {
  VoicePlayer._() {
    _player.onPositionChanged.listen((position) {
      _update(position: position);
    });
    _player.onDurationChanged.listen((duration) {
      _update(duration: duration);
    });
    _player.onPlayerStateChanged.listen((state) {
      if (playback.value.isLoading) return;
      _update(isPlaying: state == PlayerState.playing);
    });
    _player.onPlayerComplete.listen((_) {
      final finished = playback.value.url;
      playback.value = const VoicePlayback();
      // The next voice message of the chat plays on, as in other
      // messengers.
      final next = finished == null ? null : nextAfter?.call(finished);
      if (next != null) unawaited(toggle(next).catchError((Object _) {}));
    });
    SharedPreferences.getInstance().then((prefs) {
      final saved = prefs.getDouble(_speedKey);
      if (saved != null && speeds.contains(saved)) speed.value = saved;
    }).catchError((Object _) {});
  }

  static const _speedKey = 'voice_speed';

  /// The speeds the speed button goes through.
  static const speeds = [1.0, 1.5, 2.0];

  /// How fast voice messages play, for all of them.
  final ValueNotifier<double> speed = ValueNotifier(1.0);

  /// The voice message to play after [url] finishes, if any; set by the
  /// open chat.
  String? Function(String url)? nextAfter;

  /// The next speed of [speeds], kept for next time.
  Future<void> cycleSpeed() async {
    final i = speeds.indexOf(speed.value);
    speed.value = speeds[(i + 1) % speeds.length];
    if (playback.value.isPlaying) {
      await _player.setPlaybackRate(speed.value);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_speedKey, speed.value);
    } catch (_) {}
  }

  /// Moves [url] to [fraction] (0–1) of its length; starts it there when
  /// another one (or none) was playing.
  Future<void> seek(String url, double fraction, {Duration? length}) async {
    final current = playback.value;
    if (current.url == url && !current.isLoading) {
      final total = current.duration > Duration.zero
          ? current.duration
          : (length ?? Duration.zero);
      final to = total * fraction.clamp(0.0, 1.0);
      _update(position: to);
      await _player.seek(to);
      if (!current.isPlaying) await _resume();
      return;
    }
    await toggle(url);
    final total = length ?? playback.value.duration;
    if (playback.value.url == url && total > Duration.zero) {
      await _player.seek(total * fraction.clamp(0.0, 1.0));
    }
  }

  Future<void> _resume() async {
    await _player.resume();
    await _player.setPlaybackRate(speed.value);
  }

  static final VoicePlayer instance = VoicePlayer._();

  final AudioPlayer _player = AudioPlayer();

  final ValueNotifier<VoicePlayback> playback =
      ValueNotifier(const VoicePlayback());

  void _update({bool? isPlaying, Duration? position, Duration? duration}) {
    final current = playback.value;
    if (current.url == null) return;
    playback.value = VoicePlayback(
      url: current.url,
      isPlaying: isPlaying ?? current.isPlaying,
      isLoading: current.isLoading,
      position: position ?? current.position,
      duration: duration ?? current.duration,
    );
  }

  /// Plays [url], or pauses/resumes it when it is already the loaded one.
  Future<void> toggle(String url) async {
    final current = playback.value;

    try {
      if (current.url == url && current.isLoading) return;
      if (current.url == url) {
        if (current.isPlaying) {
          await _player.pause();
        } else {
          await _resume();
        }
        return;
      }

      await _player.stop();
      playback.value = VoicePlayback(url: url, isLoading: true);
      // Download fully first (cached for replays) so playback starts at
      // the very beginning instead of skipping while it streams.
      // Backend files need the token; cached by their address without it.
      final source = mediaUrl(url);
      final file = await DefaultCacheManager()
          .getSingleFile(source.url, key: source.cacheKey);
      // Another message may have been tapped meanwhile.
      if (playback.value.url != url) return;
      playback.value = VoicePlayback(url: url, isPlaying: true);
      await _player.play(DeviceFileSource(file.path));
      await _player.setPlaybackRate(speed.value);
    } catch (_) {
      playback.value = const VoicePlayback();
      rethrow;
    }
  }

  /// Stops playback, e.g. when the chat screen is closed.
  Future<void> stop() async {
    playback.value = const VoicePlayback();
    await _player.stop();
  }
}
