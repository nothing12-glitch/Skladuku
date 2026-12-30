import 'package:flutter_test/flutter_test.dart';
import 'package:skladuku/custom_packs.dart';

void main() {
  group('розбір рядка слова', () {
    test('слово з емоджі в будь-якому порядку', () {
      expect(parseWordEntry('Рикі \u{1F415}').text, 'рикі');
      expect(parseWordEntry('Рикі \u{1F415}').emoji, '\u{1F415}');
      expect(parseWordEntry('\u{1F415} Рикі').text, 'рикі');
      expect(parseWordEntry('\u{1F415} Рикі').emoji, '\u{1F415}');
    });

    test('лише слово — без емоджі', () {
      final w = parseWordEntry('  яблУко  ');
      expect(w.text, 'яблуко');
      expect(w.emoji, isEmpty);
    });

    test('друге емоджі не перебиває перше', () {
      final w = parseWordEntry('\u{1F431} Мурзик \u{1F388}');
      expect(w.text, 'мурзик');
      expect(w.emoji, '\u{1F431}');
    });

    test('з зайвого складається дефіс', () {
      expect(normalizeWord(' Сонечко   Ким! '), 'сонечко-ким');
      expect(normalizeWord('Oksana'), isEmpty);
    });

    test('у базі лишаються лише придатні слова', () {
      expect(isUsableWord('кіт'), isTrue);
      expect(isUsableWord('весна'), isTrue);
      expect(isUsableWord('к'), isFalse);
      expect(isUsableWord(normalizeWord('Cat')), isFalse);
      expect(isUsableWord('а' * 31), isFalse);
    });
  });

  group('свій набір', () {
    test('слово стає складеним словом застосунку', () {
      final w = const CustomWord('весна', '').asWord;
      expect(w.text, 'весна');
      expect(w.syllables, ['ве', 'сна']);
      expect(w.emoji, '\u{1F524}');
    });

    test('код і розкод зберігають усе', () {
      const packs = [
        CustomPack(
          id: 'p1',
          emoji: '\u{1F3E1}',
          title: 'Дім',
          words: [CustomWord('бабуся', '\u{1F475}'), CustomWord('диван', '')],
        ),
      ];
      final back = decodeCustomPacks(encodeCustomPacks(packs));
      expect(back.length, 1);
      expect(back.first.title, 'Дім');
      expect(back.first.emoji, '\u{1F3E1}');
      expect(back.first.words.map((w) => w.text), ['бабуся', 'диван']);
      expect(allCustomWords(back).length, 2);
    });

    test('порожнє й биті дані не кидають', () {
      expect(decodeCustomPacks(null), isEmpty);
      expect(decodeCustomPacks(''), isEmpty);
      expect(decodeCustomPacks('не json'), isEmpty);
      expect(decodeCustomPacks('{"ні": "не список"}'), isEmpty);
      final mixed = decodeCustomPacks(
          '[{"id":"p1","emoji":"\u{1F388}","title":"Без слів","words":['
          '{"e":"\u{1F41F}"},{"w":"кіт","e":"\u{1F431}"}]},'
          '{"id":"p2","title":"","words":[]}]');
      expect(mixed.length, 1, reason: 'набір без назви відкидається');
      expect(mixed.first.words.map((w) => w.text), ['кіт']);
    });

    test('ліміти наборів слів', () {
      expect(maxCustomPacks, 12);
      expect(maxPackWords, 40);
      expect(customPackEmojis.length, maxCustomPacks);
      expect(customPackEmojis, contains('\u{1F49B}'));
    });
  });
}
