import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'bundled_voice.dart';
import 'theme.dart';

class TtsVoice {
  const TtsVoice(this.name, this.locale, this.score);
  final String name;
  final String locale;
  final int score;

  bool get isUk =>
      locale.toLowerCase().startsWith('uk') ||
      name.toLowerCase().contains('ukrain') ||
      name.toLowerCase().contains('uk-ua') ||
      name.toLowerCase().contains('uk_');

  Map<String, String> get map => {'name': name, 'locale': locale};

  String get qualityTag {
    final n = name.toLowerCase();
    if (n.contains('neural') || n.contains('natural') || n.contains('premium')) return 'природний';
    if (n.contains('google') || n.contains('online') || n.contains('microsoft')) return 'якісний';
    if (n.contains('rhvoice')) return 'добрий';
    if (n.contains('espeak')) return 'базовий';
    return 'системний';
  }
}

class Speech {
  Speech._();

  static final FlutterTts _tts = FlutterTts();
  static SharedPreferences? _prefs;
  static Future<void>? _initFuture;
  static Completer<void>? _done;
  static Timer? _guard;
  static bool _ready = false;

  static final ValueNotifier<bool> muted = ValueNotifier<bool>(false);
  static final ValueNotifier<String> status = ValueNotifier<String>('Ініціалізація…');
  static final ValueNotifier<List<TtsVoice>> voices = ValueNotifier<List<TtsVoice>>(const []);
  static final ValueNotifier<TtsVoice?> selected = ValueNotifier<TtsVoice?>(null);
  static final ValueNotifier<double> rate = ValueNotifier<double>(0.42);
  static final ValueNotifier<double> pitch = ValueNotifier<double>(1.0);
  static final ValueNotifier<bool> bundled = ValueNotifier<bool>(false);
  static final ValueNotifier<int> bundledClips = ValueNotifier<int>(0);

  static bool get ready => _ready;
  static bool get ukAvailable => bundled.value || voices.value.any((v) => v.isUk);

  static String get platformName {
    if (kIsWeb) return 'web';
    if (Platform.isLinux) return 'linux';
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    if (Platform.isWindows) return 'windows';
    if (Platform.isMacOS) return 'macos';
    return 'unknown';
  }

  static String get platformHelp {
    if (bundled.value) {
      return 'Вбудований український голос активний — однакове природне звучання на Linux, '
          'Windows, Android, iOS та у браузері, без системних голосів.';
    }
    switch (platformName) {
      case 'linux':
        return 'Linux / Bazzite: озвучку дає speech-dispatcher. Встановіть espeak-ng та '
            'speech-dispatcher (rpm-ostree install espeak-ng speech-dispatcher) і оберіть '
            'український голос у системних налаштуваннях мовлення. Для природного звучання '
            'відкрийте веб-версію у Chrome або Edge.';
      case 'android':
        return 'Android: встановіть «Google Text-to-Speech» і у його налаштуваннях завантажте '
            'український голос (Мова → Українська). Потім натисніть «Оновити голоси».';
      case 'web':
        return 'Браузер: природний український голос є у Chrome та Edge (онлайн). Якщо поточний '
            'браузер не має uk-голосу, відкрийте застосунок у Chrome.';
      case 'windows':
        return 'Windows: додайте український голос у Параметри → Час і мова → Мовлення, '
            'або відкрийте веб-версію у Chrome/Edge.';
      case 'ios':
      case 'macos':
        return 'Apple: додайте український голос у Параметри → Доступність → Усний вміст → Голоси.';
      default:
        return 'Встановіть український голос у системних налаштуваннях мовлення.';
    }
  }

  static Future<void> init() => _initFuture ??= _doInit();

  static Future<void> _doInit() async {
    _prefs = await SharedPreferences.getInstance();
    muted.value = _prefs?.getBool('ttsMuted') ?? false;
    rate.value = _prefs?.getDouble('ttsRate') ?? _defaultRate();
    pitch.value = _prefs?.getDouble('ttsPitch') ?? 1.0;

    await BundledVoice.instance.load();
    bundled.value = BundledVoice.instance.available;
    bundledClips.value = BundledVoice.instance.count;

    await _tts.awaitSpeakCompletion(true);
    _tts.setCompletionHandler(() => _finish());
    _tts.setErrorHandler((dynamic _) => _finish());
    await _tts.setVolume(1.0);

    await refreshVoices();
    _ready = true;
    status.value = bundled.value
        ? 'Вбудований український голос активний'
        : (ukAvailable ? 'Український голос активний' : 'Український голос не знайдено');
  }

  static double _defaultRate() {
    switch (platformName) {
      case 'linux':
        return 0.35;
      case 'web':
        return 0.45;
      default:
        return 0.42;
    }
  }

  static int _score(String name, String locale) {
    final n = name.toLowerCase();
    final l = locale.toLowerCase();
    var s = 0;
    if (l.startsWith('uk') || n.contains('ukrain')) s += 100;
    if (n.contains('neural') || n.contains('natural') || n.contains('premium')) s += 40;
    if (n.contains('google') || n.contains('online')) s += 30;
    if (n.contains('microsoft')) s += 20;
    if (n.contains('rhvoice')) s += 15;
    if (n.contains('espeak')) s -= 10;
    return s;
  }

  static String _guessLocale(String name) {
    final n = name.toLowerCase();
    if (n.contains('uk')) return 'uk-UA';
    if (n.contains('ru')) return 'ru-RU';
    if (n.contains('en')) return 'en-US';
    return '';
  }

  static Future<void> refreshVoices() async {
    final list = <TtsVoice>[];
    try {
      final raw = await _tts.getVoices;
      if (raw is List) {
        for (final e in raw) {
          if (e is Map) {
            final name = (e['name'] ?? e['voiceName'] ?? '').toString();
            final loc = (e['locale'] ?? e['language'] ?? '').toString();
            if (name.isEmpty) continue;
            list.add(TtsVoice(name, loc, _score(name, loc)));
          } else if (e is String && e.isNotEmpty) {
            final loc = _guessLocale(e);
            list.add(TtsVoice(e, loc, _score(e, loc)));
          }
        }
      }
    } catch (_) {}
    list.sort((a, b) {
      final uk = (b.isUk ? 1 : 0) - (a.isUk ? 1 : 0);
      if (uk != 0) return uk;
      return b.score.compareTo(a.score);
    });
    voices.value = list;
    await _applyVoice();
  }

  static Future<void> _applyVoice() async {
    final saved = _prefs?.getString('ttsVoiceName');
    TtsVoice? pick;
    if (saved != null) {
      for (final v in voices.value) {
        if (v.name == saved && v.isUk) {
          pick = v;
          break;
        }
      }
    }
    pick ??= voices.value.where((v) => v.isUk).firstOrNull;
    selected.value = pick;
    try {
      if (pick != null) {
        await _tts.setVoice(pick.map);
        await _tts.setLanguage(pick.locale.isNotEmpty ? pick.locale : 'uk-UA');
      } else {
        await _tts.setLanguage('uk-UA');
      }
      await _tts.setSpeechRate(rate.value);
      await _tts.setPitch(pitch.value);
    } catch (_) {}
    status.value = bundled.value
        ? 'Вбудований український голос активний'
        : (ukAvailable ? 'Український голос активний' : 'Український голос не знайдено');
  }

  static Future<void> chooseVoice(TtsVoice v) async {
    await _prefs?.setString('ttsVoiceName', v.name);
    selected.value = v;
    try {
      await _tts.setVoice(v.map);
      await _tts.setLanguage(v.locale.isNotEmpty ? v.locale : 'uk-UA');
      await _tts.setSpeechRate(rate.value);
      await _tts.setPitch(pitch.value);
    } catch (_) {}
    status.value = v.isUk ? 'Український голос активний' : 'Обрано неукраїнський голос';
  }

  static Future<void> setRate(double v) async {
    rate.value = v;
    await _prefs?.setDouble('ttsRate', v);
    try {
      await _tts.setSpeechRate(v);
    } catch (_) {}
  }

  static Future<void> setPitch(double v) async {
    pitch.value = v;
    await _prefs?.setDouble('ttsPitch', v);
    try {
      await _tts.setPitch(v);
    } catch (_) {}
  }

  static Future<void> setMuted(bool v) async {
    muted.value = v;
    await _prefs?.setBool('ttsMuted', v);
    if (v) await stop();
  }

  static int estimateMs(String text, double r) {
    final factor = (0.5 / r).clamp(0.6, 2.4);
    return ((text.length * 95 + 260) * factor).round();
  }

  static void _finish() {
    _guard?.cancel();
    _guard = null;
    if (_done != null && !_done!.isCompleted) _done!.complete();
    _done = null;
  }

  static Future<void> say(String text, {double? rate, double? pitch}) async {
    await init();
    final r = rate ?? Speech.rate.value;
    final p = pitch ?? Speech.pitch.value;
    final ms = estimateMs(text, r);
    if (muted.value) {
      await Future<void>.delayed(Duration(milliseconds: ms));
      return;
    }
    if (await BundledVoice.instance.tryPlay(text, rate: r)) return;
    if (await BundledVoice.instance.tryPlayWords(text, rate: r)) return;
    await stop();
    try {
      await _tts.setSpeechRate(r);
      await _tts.setPitch(p);
    } catch (_) {}
    _done = Completer<void>();
    _guard?.cancel();
    _guard = Timer(Duration(milliseconds: ms + 3000), _finish);
    try {
      await _tts.speak(text);
    } catch (_) {
      _finish();
    }
    await _done?.future;
  }

  static Future<void> stop() async {
    await BundledVoice.instance.stop();
    try {
      await _tts.stop();
    } catch (_) {}
    _finish();
  }

  static Future<void> playSuccess() async {
    if (muted.value || calmEffects.value) return;
    await SystemSound.play(SystemSoundType.click);
  }

  static Future<void> playError() async {
    if (muted.value || calmEffects.value) return;
    await SystemSound.play(SystemSoundType.click);
  }
}
