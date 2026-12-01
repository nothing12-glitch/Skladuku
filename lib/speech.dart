import 'package:flutter_tts/flutter_tts.dart';

class Speech {
  Speech._();
  static final FlutterTts _tts = FlutterTts();

  static Future<void> init() async {
    await _tts.awaitSpeakCompletion(true);
    final ok = await _tts.setLanguage('uk-UA');
    if (ok != 1) await _tts.setLanguage('uk');
    await _tts.setPitch(1.05);
  }

  static Future<void> say(String text, {double rate = 0.45}) async {
    await _tts.stop();
    await _tts.setSpeechRate(rate);
    await _tts.speak(text.toLowerCase());
  }

  static Future<void> stop() => _tts.stop();
}
