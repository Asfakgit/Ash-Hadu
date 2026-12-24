import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/alert_sounds.dart';
import 'web_sound_player_stub.dart'
    if (dart.library.js_interop) 'web_sound_player.dart';

/// Set in `main`; null where there are no recordings.
final soundPlayerProvider = Provider<SoundPlayer?>((ref) => null);

abstract interface class SoundPlayer {
  /// Plays a recording once, instead of any other still playing.
  Future<void> play(AlertSound sound);

  Future<void> stop();
}

class AndroidSoundPlayer implements SoundPlayer {
  static const _channel = MethodChannel('ashhadu/alerts');

  @override
  Future<void> play(AlertSound sound) =>
      _channel.invokeMethod<void>('play', sound.id);

  @override
  Future<void> stop() => _channel.invokeMethod<void>('stopPlaying');
}

/// The iPhone app does not have the recordings yet.
SoundPlayer? createSoundPlayer() => switch (defaultTargetPlatform) {
  _ when kIsWeb => createWebSoundPlayer(),
  TargetPlatform.android => AndroidSoundPlayer(),
  _ => null,
};
