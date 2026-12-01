import 'package:flutter_tts/flutter_tts.dart';

class Speech {
  Speech._();
  static FlutterTts? _tts;
  static bool _broken = false;

  static Future<void> init() async {
    try {
      final tts = FlutterTts();
      await tts.awaitSpeakCompletion(true);
      final ok = await tts.setLanguage('uk-UA');
      if (ok != 1) await tts.setLanguage('uk');
      await tts.setPitch(1.05);
      _tts = tts;
    } catch (_) {
      _broken = true;
    }
  }

  static Future<void> say(String text, {double rate = 0.45}) async {
    if (_broken) return;
    final tts = _tts;
    if (tts == null) return;
    try {
      await tts.stop();
      await tts.setSpeechRate(rate);
      await tts.speak(text.toLowerCase());
    } catch (_) {
      _broken = true;
    }
  }

  static Future<void> stop() async {
    if (_broken) return;
    try {
      await _tts?.stop();
    } catch (_) {
      _broken = true;
    }
  }
}
