import 'dart:convert';

/// Інтервальні повторення: слово повертається у чергу тоді, коли його
/// вже майже встигли забути. Рівень 0 — «вчимо щодня», 6 — «пам'ятаємо місяцями».
library;

/// Пауза в днях після успішної відповіді на кожному рівні.
const reviewGapsDays = [0, 1, 2, 4, 8, 16, 30];

/// Скільки слів сова дає на один сеанс повторення.
const reviewSessionSize = 8;

class ReviewState {
  const ReviewState(this.level, this.dueMs);
  final int level;
  final int dueMs;

  bool isDue(int nowMs) => dueMs <= nowMs;
}

/// Новий рівень після відповіді. Промах відкидає слово на два кроки назад,
/// але не нижче нуля — щоб не псувати серію малим недорозумінням.
int nextLevel(int level, {required bool known}) {
  final clamped = level.clamp(0, reviewGapsDays.length - 1);
  if (known) return (clamped + 1).clamp(1, reviewGapsDays.length - 1);
  return clamped <= 2 ? 0 : clamped - 2;
}

/// Коли слово знову стане черговим.
int nextDueMs(int level, int nowMs) {
  final days = reviewGapsDays[level.clamp(0, reviewGapsDays.length - 1)];
  return nowMs + days * 24 * 60 * 60 * 1000;
}

String encodeReview(Map<String, ReviewState> map) => jsonEncode(
      map.map((word, st) => MapEntry(word, [st.level, st.dueMs])),
    );

Map<String, ReviewState> decodeReview(String? raw) {
  if (raw == null || raw.isEmpty) return {};
  try {
    final json = jsonDecode(raw);
    if (json is! Map) return {};
    final out = <String, ReviewState>{};
    json.forEach((word, value) {
      if (value is! List || value.length < 2) return;
      final level = (value[0] as num).toInt().clamp(0, reviewGapsDays.length - 1);
      final due = (value[1] as num).toInt();
      out['$word'] = ReviewState(level, due);
    });
    return out;
  } catch (_) {
    return {};
  }
}

/// Черга на сьогодні: спершу незнані слова, потім ті, у кого час настав.
List<String> pickDue(
  Map<String, ReviewState> state,
  Iterable<String> pool,
  int nowMs, {
  int limit = reviewSessionSize,
}) {
  final fresh = <String>[];
  final late = <String>[];
  for (final word in pool) {
    final st = state[word];
    if (st == null) {
      fresh.add(word);
    } else if (st.isDue(nowMs)) {
      late.add(word);
    }
  }
  late.sort((a, b) => state[a]!.dueMs.compareTo(state[b]!.dueMs));
  final queue = [...fresh, ...late];
  return queue.length <= limit ? queue : queue.sublist(0, limit);
}

int countDue(Map<String, ReviewState> state, Iterable<String> pool, int nowMs) {
  var n = 0;
  for (final word in pool) {
    final st = state[word];
    if (st == null || st.isDue(nowMs)) n++;
  }
  return n;
}

/// Слова, які вже перестрибнули на далекий інтервал — справжня база читача.
int countMature(Map<String, ReviewState> state, int minLevel) =>
    state.values.where((st) => st.level >= minLevel).length;
