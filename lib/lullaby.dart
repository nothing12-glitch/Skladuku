import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class Lullaby {
  Lullaby._();
  static final Lullaby instance = Lullaby._();

  static final ValueNotifier<bool> playing = ValueNotifier<bool>(false);
  static final ValueNotifier<double> volume = ValueNotifier<double>(0.25);

  AudioPlayer? _player;

  Future<void> start() async {
    if (playing.value) return;
    try {
      _player = AudioPlayer();
      await _player!.setReleaseMode(ReleaseMode.loop);
      await _player!.setVolume(volume.value);
      await _player!.play(AssetSource('voice/lullaby.wav'));
      playing.value = true;
    } catch (_) {
      playing.value = false;
    }
  }

  Future<void> stop() async {
    playing.value = false;
    try {
      await _player?.stop();
      await _player?.dispose();
    } catch (_) {}
    _player = null;
  }

  Future<void> toggle() => playing.value ? stop() : start();

  Future<void> setVolume(double v) async {
    volume.value = v;
    try {
      await _player?.setVolume(v);
    } catch (_) {}
  }
}
