import 'package:flutter_test/flutter_test.dart';
import 'package:skladuku/data.dart';
import 'package:skladuku/night_stories_data.dart';
import 'package:skladuku/reader_data.dart';
import 'package:skladuku/stories_data.dart';
import 'package:skladuku/syllables.dart';
import 'package:skladuku/word_packs.dart';

void main() {
  group('словник', () {
    test('усі слова збираються зі складів', () {
      for (final w in [...words, ...allPackWords]) {
        expect(w.syllables.join(), isNotEmpty, reason: w.text);
        expect(w.syllables.join(), w.text, reason: w.text);
      }
    });

    test('рукописний поділ збігається з алгоритмом', () {
      for (final w in [...words, ...allPackWords]) {
        expect(syllabify(w.text), w.syllables, reason: w.text);
      }
    });

    test('складів стільки, скільки голосних', () {
      for (final w in [...words, ...allPackWords]) {
        expect(w.syllables.length, vowelCount(w.text), reason: w.text);
      }
    });

    test('емоджі та текст непорожні', () {
      for (final w in [...words, ...allPackWords]) {
        expect(w.emoji.trim(), isNotEmpty, reason: w.text);
        expect(w.text.trim(), w.text, reason: 'пробілів на краях немає');
      }
    });
  });

  group('набори слів', () {
    test('10 наборів по 16 слів', () {
      expect(wordPacks.length, 10);
      for (final p in wordPacks) {
        expect(p.words.length, 16, reason: p.title);
      }
      expect(packWordCount, 160);
    });

    test('ідентифікатори наборів унікальні', () {
      final ids = wordPacks.map((p) => p.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('набори дають нову лексику', () {
      expect(newPackWords, greaterThan(60));
    });
  });

  group('читалка', () {
    test('32 тексти, по 8 на рівень', () {
      expect(readerTextCount, 32);
      expect(readerLevels.length, 4);
      for (final level in readerLevels) {
        expect(textsOfLevel(level.id).length, 8, reason: level.name);
      }
    });

    test('ідентифікатори текстів унікальні', () {
      final ids = readerTexts.map((t) => t.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('тексти мають речення, питання й варіанти', () {
      for (final t in readerTexts) {
        expect(t.sentences.length, greaterThanOrEqualTo(3), reason: t.title);
        expect(t.title.trim(), isNotEmpty);
        expect(t.emoji.trim(), isNotEmpty);
        expect(t.question.trim(), isNotEmpty, reason: t.title);
        expect(t.answers.length, 3, reason: t.title);
        expect(t.correct, inInclusiveRange(0, t.answers.length - 1),
            reason: t.title);
        for (final a in t.answers) {
          expect(a.trim(), isNotEmpty, reason: t.title);
        }
        expect(readerLevels.any((l) => l.id == t.level), isTrue,
            reason: 'рівень ${t.level} у ${t.title}');
      }
    });

    test('слова текстів лише кирилицею й діляться на склади', () {
      for (final t in readerTexts) {
        for (final w in t.words) {
          final clean = w.replaceAll(RegExp(r"[^а-яіїєґА-ЯІЇЄҐ'’]"), '');
          if (clean.length < 2) continue;
          final parts = syllabify(clean);
          expect(parts.join(), clean, reason: '$clean у «${t.title}»');
          expect(parts.length, greaterThanOrEqualTo(1), reason: clean);
        }
      }
    });

    test('рахунки для статистики збігаються з даними', () {
      expect(readerWordTotal, readerTexts.fold(0, (n, t) => n + t.wordCount));
      expect(readerSentenceTotal,
          readerTexts.fold(0, (n, t) => n + t.sentences.length));
    });
  });

  group('казки', () {
    test('казок стало більше, ідіентифікатори унікальні', () {
      expect(stories.length, 15);
      expect(nightTaleCount, 8);
      final ids = stories.map((s) => s.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('нічні історії не дублюють ідентифікатори казок', () {
      final all = {...stories.map((s) => s.id), ...nightTales.map((t) => t.id)};
      expect(all.length, stories.length + nightTales.length);
    });

    test('усі казки мають текст', () {
      for (final s in stories) {
        expect(s.text.split(' ').length, greaterThan(8), reason: s.title);
        expect(s.emoji.trim(), isNotEmpty);
      }
      for (final t in nightTales) {
        expect(t.lines.length, greaterThan(3), reason: t.title);
      }
    });
  });
}
