import 'dart:js_interop';

import 'package:web/web.dart';

import '../domain/alert_sounds.dart';
import 'sound_player.dart';

SoundPlayer? createWebSoundPlayer() => WebSoundPlayer();

/// Plays the MP3 copies in `web/sounds/`, since not every browser plays Ogg.
class WebSoundPlayer implements SoundPlayer {
  final _audio = HTMLAudioElement();

  @override
  Future<void> play(AlertSound sound) async {
    _audio.src = 'sounds/${sound.id}.mp3';
    try {
      await _audio.play().toDart;
    } catch (e) {
      // Stopped, or another one chosen, before it had loaded.
      if (!'$e'.contains('AbortError')) rethrow;
    }
  }

  @override
  Future<void> stop() async => _audio.pause();
}
