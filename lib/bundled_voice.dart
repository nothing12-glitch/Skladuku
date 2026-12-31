import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

final _apostrophes = RegExp("[’‘`´]");
final _otherChars = RegExp("[^а-яіїєґa-z' -]");
final _spaces = RegExp(r'\s+');

/// Ключ маніфесту озвучки. Повторює нормалізацію генератора
/// .github/workflows/bundle-voice.yml — інакше фрази тихо переносяться
/// на системний TTS замість нейронного голосу.
String voiceKey(String t) => t
    .toLowerCase()
    .replaceAll(_apostrophes, "'")
    .replaceAll(_otherChars, ' ')
    .replaceAll(_spaces, ' ')
    .trim();

class BundledVoice {
  BundledVoice._();
  static final BundledVoice instance = BundledVoice._();

  /// Темп, у якому згенеровано кліпи. Просьби повільніше майже не
  /// розтягуються: нижче 0.8 нейромовна дикція перетворюється на кашу.
  static const double bakedRate = 0.42;

  Map<String, String> _map = {};
  bool _loaded = false;
  AudioPlayer? _player;
  Completer<void>? _done;
  int _turn = 0;

  int get count => _map.length;
  bool get available => _map.isNotEmpty;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final s = await rootBundle.loadString('assets/voice/manifest.json');
      final m = jsonDecode(s) as Map<String, dynamic>;
      _map = m.map((k, v) => MapEntry(voiceKey(k), v.toString()));
    } catch (_) {
      _map = {};
    }
  }

  bool has(String text) => _map.containsKey(voiceKey(text));

  Future<bool> tryPlay(String text, {double rate = bakedRate}) async {
    await load();
    if (_map.isEmpty) return false;
    final file = _map[voiceKey(text)];
    if (file == null) return false;
    return _play(file, rate);
  }

  /// Речення цілком у базі немає — збираємо його з відомих нейронних слів.
  /// Працює лише коли кожне повнозначне слово має свій кліп; інакше
  /// повертаємо false і фразу бере системний голос.
  Future<bool> tryPlayWords(String text, {double rate = bakedRate}) async {
    await load();
    if (_map.isEmpty) return false;
    final files = <String>[];
    for (final w in voiceKey(text).split(' ')) {
      if (w.length < 2) continue;
      final file = _map[w];
      if (file == null) return false;
      files.add(file);
    }
    if (files.isEmpty || files.length > 9) return false;
    final turn = ++_turn;
    for (var i = 0; i < files.length; i++) {
      if (turn != _turn) return true;
      // Перший кліп не зайшов — нехай цілу фразу каже системний голос;
      // якщо зірвалося десь посередині, повторно говорити вже пізно.
      if (!await _play(files[i], rate)) return i > 0;
      await Future<void>.delayed(const Duration(milliseconds: 70));
    }
    return true;
  }

  Future<bool> _play(String file, double rate) async {
    final player = await _ensurePlayer();
    final done = _done = Completer<void>();
    final factor = (rate / bakedRate).clamp(0.82, 1.45).toDouble();
    try {
      // Підписка створюється до play(): подія завершення не губиться, а
      // timeout() страховий — раптом браузер чи пристрій її не надішле.
      final finished = player.onPlayerComplete.first;
      await player.setPlaybackRate(factor);
      await player.play(AssetSource('voice/$file'));
      await Future.any<void>([done.future, finished.timeout(const Duration(seconds: 20))]);
      return true;
    } catch (_) {
      return false;
    } finally {
      if (identical(_done, done)) _done = null;
      if (!done.isCompleted) done.complete();
    }
  }

  /// Один плеєр на весь застосунок: створювати новий на кожну фразу —
  /// це плюс двісті мілісекунд тиші перед кожним словом.
  Future<AudioPlayer> _ensurePlayer() async {
    final current = _player;
    if (current != null) return current;
    final player = AudioPlayer();
    try {
      await player.setReleaseMode(ReleaseMode.stop);
    } catch (_) {}
    _player = player;
    return player;
  }

  void _finish() {
    final done = _done;
    _done = null;
    if (done != null && !done.isCompleted) done.complete();
  }

  Future<void> stop() async {
    _turn++;
    _finish();
    try {
      await _player?.stop();
    } catch (_) {}
  }
}
