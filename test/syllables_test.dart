import 'package:flutter_test/flutter_test.dart';
import 'package:skladuku/syllables.dart';

void main() {
  test('ділить за правилом максимального начала', () {
    expect(syllabify('книжка'), ['книж', 'ка']);
    expect(syllabify('сонце'), ['сон', 'це']);
    expect(syllabify('тітка'), ['ті', 'тка']);
    expect(syllabify('ведмідь'), ['вед', 'мідь']);
  });

  test('односкладові залишаються цілими', () {
    expect(syllabify('я'), ['я']);
    expect(syllabify('дім'), ['дім']);
    expect(syllabify('шарф'), ['шарф']);
  });

  test('ї, є, і не ламають розбір', () {
    expect(syllabify('їжак'), ['ї', 'жак']);
    expect(syllabify('заєць'), ['за', 'єць']);
    expect(syllabify('поїзд'), ['по', 'їзд']);
  });

  test('апостроф іде з наступною голосною', () {
    expect(syllabify('сім’я'), ['сім', '’я']);
  });

  test('чужі символи повертають слово цілком', () {
    expect(syllabify('12345'), ['12345']);
    expect(syllabify('hello'), ['hello']);
    expect(syllabify(''), isEmpty);
  });

  test('складів стільки, скільки голосних', () {
    for (final word in ['малина', 'ведмідь', 'підсніжник', 'листочок', 'вітер']) {
      expect(syllabify(word).length, vowelCount(word), reason: word);
    }
  });

  test('склади збираються назад у слово', () {
    for (final word in ['веселка', 'школа', 'вогонь', 'яблуко', 'сорочка']) {
      expect(syllabify(word).join(), word);
    }
  });

  test('hyphenated', () {
    expect(hyphenated('сонце'), 'сон-це');
    expect(hyphenated('кіт'), 'кіт');
  });
}
