import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:skladuku/bundled_voice.dart';
import 'package:skladuku/night_stories_data.dart';

void main() {
  group('voiceKey — та сама нормалізація, що в генераторі', () {
    test('регістр, розділові й зайві пробіли зникають', () {
      expect(voiceKey('Привіт! Це перевірка голосу.'), 'привіт це перевірка голосу');
      expect(voiceKey('  Молодець!   ⭐ '), 'молодець');
      expect(voiceKey('МАМА'), 'мама');
    });

    test('усі види апострофа стають звичайним', () {
      expect(voiceKey('ПІСНЯ ’ВІТЕР‘'), "пісня 'вітер'");
      expect(voiceKey("зайчик`а"), "зайчик'а");
    });

    test('дефіс і літери не чіпаємо', () {
      expect(voiceKey('біло-синє'), 'біло-синє');
      expect(voiceKey('єґії'), 'єґії');
    });

    test('вже готовий ключ не змінюється', () {
      const keys = ['привіт', 'совеня', 'що зникло'];
      for (final k in keys) {
        expect(voiceKey(k), k);
      }
    });
  });

  group('герої казок мають справжні голоси', () {
    const all = [owl, moon, bee, flower, bunny, star, mom, kid, wind, leaf, narr];

    test('лише polina або ostap — їх знає генератор', () {
      for (final s in all) {
        expect(const ['polina', 'ostap'], contains(s.voice), reason: s.name);
      }
    });

    test('чоловічі голоси — Місяць, Вітер та оповідач', () {
      expect(moon.voice, 'ostap');
      expect(wind.voice, 'ostap');
      expect(narr.voice, 'ostap');
      expect(owl.voice, 'polina');
    });

    test('тембр для системного голосу лишився у межах слайдера', () {
      for (final s in all) {
        expect(s.pitch, inInclusiveRange(0.8, 1.4), reason: s.name);
      }
    });
  });

  group('записана база озвучки', () {
    final file = File('assets/voice/manifest.json');

    test('ключі вже нормалізовані, файли на місці', () {
      if (!file.existsSync()) return; // кліпи генерує workflow bundle-voice
      final map = jsonDecode(file.readAsStringSync(encoding: utf8)) as Map<String, dynamic>;
      expect(map.length, greaterThan(500));
      for (final entry in map.entries) {
        expect(voiceKey(entry.key), entry.key, reason: 'ключ не нормалізований: ${entry.key}');
        expect(entry.value.toString(), isNotEmpty);
        expect(File('assets/voice/${entry.value}').existsSync(), isTrue,
            reason: 'бракує файла ${entry.value}');
      }
    });

    test('слова й склади таблиці не губляться', () {
      if (!file.existsSync()) return;
      final map = jsonDecode(file.readAsStringSync(encoding: utf8)) as Map<String, dynamic>;
      final short = map.keys.where((k) => k.length <= 2).length;
      expect(short, greaterThan(80), reason: 'таблиця звуків лишилася без складів');
      final phrases = map.keys.where((k) => k.contains(' ')).length;
      expect(phrases, greaterThan(300), reason: 'має бути чимало цілих фраз');
    });
  });
}
