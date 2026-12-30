/// Складовий розбір українського слова.
///
/// Складів у слові стільки, скільки голосних. Між двома голосними збіг
/// приголосних ріжеть за правилом максимального начала: у наступний склад
/// переходить найдовший хвіст збігу, який може починати українське слово
/// (ті-тка, ма-сло), а решта закриває попередній (книж-ка, вед-мідь).
library;

const _vowels = {'а', 'о', 'у', 'и', 'і', 'е', 'є', 'ї', 'я', 'ю'};

/// Збіги приголосних, які можуть починати склад.
const _onsets = {
  'др', 'тр', 'кр', 'бр', 'гр', 'пр', 'фр', 'хр', 'зр', 'мр',
  'пл', 'кл', 'гл', 'мл', 'сл', 'зл', 'хл', 'фл',
  'ск', 'ст', 'сп', 'сн', 'см', 'кн', 'гн', 'зн', 'дз', 'дж', 'зд',
  'дв', 'кв', 'гв', 'зв', 'хв', 'шв', 'шт', 'шм', 'тк',
};

bool _isVowel(String ch) => _vowels.contains(ch);
bool _isSign(String ch) => ch == 'ь' || ch == "'" || ch == '’' || ch == '‘';

bool _isLetter(String ch) {
  if (_isVowel(ch) || _isSign(ch)) return true;
  final c = ch.codeUnitAt(0);
  if (c >= 0x0410 && c <= 0x044F) return true;
  return ch == 'і' || ch == 'І' || ch == 'ї' || ch == 'Ї' ||
      ch == 'є' || ch == 'Є' || ch == 'ґ' || ch == 'Ґ';
}

int vowelCount(String word) => word.split('').where(_isVowel).length;

/// Скільки приголосних з кінця збігу можуть почати склад.
int _onsetLen(String cluster) {
  if (cluster.isEmpty) return 0;
  // апостроф іде за наступною голосною: сім-'я
  if (cluster.endsWith("'") || cluster.endsWith('’')) return 1;
  for (var n = cluster.length; n >= 2; n--) {
    if (_onsets.contains(cluster.substring(cluster.length - n))) return n;
  }
  return 1;
}

/// Розкладає слово на склади. Невідомі символи (цифри, латинка) — слово цілком.
List<String> syllabify(String raw) {
  final word = raw.trim();
  if (word.isEmpty) return const [];
  final chars = word.toLowerCase().split('');
  if (!chars.every(_isLetter)) return [word];
  if (vowelCount(word) < 2) return [word];

  final out = <String>[];
  var start = 0;
  var i = 0;
  while (i < chars.length && !_isVowel(chars[i])) {
    i++;
  }
  if (i >= chars.length) return [word];
  i++; // голосна першого складу

  while (true) {
    var j = i;
    while (j < chars.length && !_isVowel(chars[j])) {
      j++;
    }
    if (j >= chars.length) {
      if (start < word.length) out.add(word.substring(start));
      break;
    }
    final cut = j - _onsetLen(chars.sublist(i, j).join());
    if (cut <= start) {
      i = j + 1;
      continue;
    }
    out.add(word.substring(start, cut));
    start = cut;
    i = j + 1;
  }
  return out;
}

/// Слово через дефіс; односкладове повертається без змін.
String hyphenated(String word) => syllabify(word).join('-');
