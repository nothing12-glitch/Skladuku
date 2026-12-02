import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

class Speech {
  Speech._();
  static final FlutterTts _tts = FlutterTts();
  static bool _initialized = false;

  static Future<void> _ensureInit() async {
    if (_initialized) return;
    await _tts.setLanguage('uk-UA');
    await _tts.setPitch(1.1);
    await _tts.setSpeechRate(0.45);
    _initialized = true;
  }

  static Future<void> say(String text, {double rate = 0.45}) async {
    await _ensureInit();
    await _tts.setSpeechRate(rate);
    await _tts.speak(text);
  }

  static Future<void> stop() async {
    await _tts.stop();
  }

  /// Короткий звук успіху (системний клік).
  static Future<void> playSuccess() async {
    await SystemSound.play(SystemSoundType.click);
  }

  /// Короткий звук помилки (системний клік).
  static Future<void> playError() async {
    await SystemSound.play(SystemSoundType.click);
  }
}
