import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class BundledVoice {
  BundledVoice._();
  static final BundledVoice instance = BundledVoice._();

  Map<String, String> _map = {};
  bool _loaded = false;
  AudioPlayer? _player;
  Completer<void>? _done;

  static String norm(String t) => t.trim().replaceAll(RegExp(r'\s+'), ' ');

  int get count => _map.length;
  bool get available => _map.isNotEmpty;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final s = await rootBundle.loadString('assets/voice/manifest.json');
      final m = jsonDecode(s) as Map<String, dynamic>;
      _map = m.map((k, v) => MapEntry(norm(k), v.toString()));
    } catch (_) {
      _map = {};
    }
  }

  bool has(String text) => _map.containsKey(norm(text));

  Future<bool> tryPlay(String text, {double rate = 0.42}) async {
    await load();
    final file = _map[norm(text)];
    if (file == null) return false;
    await stop();
    _player = AudioPlayer();
    _done = Completer<void>();
    _player!.onPlayerComplete.listen((_) {
      if (_done != null && !_done!.isCompleted) _done!.complete();
    });
    try {
      await _player!.setPlaybackRate((rate / 0.42).clamp(0.5, 1.6));
      await _player!.play(AssetSource('voice/$file'));
    } catch (_) {
      if (_done != null && !_done!.isCompleted) _done!.complete();
    }
    await _done?.future;
    try {
      await _player?.dispose();
    } catch (_) {}
    _player = null;
    return true;
  }

  Future<void> stop() async {
    try {
      await _player?.stop();
    } catch (_) {}
    if (_done != null && !_done!.isCompleted) _done!.complete();
    _done = null;
    try {
      await _player?.dispose();
    } catch (_) {}
    _player = null;
  }
}
