import 'dart:convert';

import 'data.dart';
import 'syllables.dart';

/// Пам'ятні набори — слова, які додали самі батьки: імена дому, улюблені
/// ласкаві слова, лексика бабусі. Зберігаються для всієї родини.
class CustomWord {
  const CustomWord(this.text, this.emoji);
  final String text;
  final String emoji;

  Word get asWord => Word(syllabify(text), emoji.isEmpty ? '🔤' : emoji);

  Map<String, dynamic> toMap() => {'w': text, 'e': emoji};

  static CustomWord fromMap(Map<String, dynamic> m) =>
      CustomWord('${m['w'] ?? ''}', '${m['e'] ?? ''}');
}

class CustomPack {
  const CustomPack({
    required this.id,
    required this.emoji,
    required this.title,
    required this.words,
  });

  final String id;
  final String emoji;
  final String title;
  final List<CustomWord> words;

  Map<String, dynamic> toMap() => {
        'id': id,
        'emoji': emoji,
        'title': title,
        'words': words.map((w) => w.toMap()).toList(),
      };

  static CustomPack fromMap(Map<String, dynamic> m) => CustomPack(
        id: '${m['id'] ?? ''}',
        emoji: '${m['emoji'] ?? '💛'}',
        title: '${m['title'] ?? 'Мій набір'}',
        words: (m['words'] as List? ?? const [])
            .whereType<Map>()
            .map((e) => CustomWord.fromMap(e.cast<String, dynamic>()))
            .where((w) => w.text.isNotEmpty)
            .toList(growable: false),
      );
}

const maxCustomPacks = 12;
const maxPackWords = 40;

const customPackEmojis = [
  '💛', '🏡', '🧸', '🐶', '🌻', '🎂', '👨‍👩‍👧', '🚲', '🍲', '🌊', '🎈', '🧭'
];

final _letters = RegExp(r"[а-яіїєґА-ЯІЇЄҐ'’]");

/// «яблуко 🍎» і «🍎 яблуко» — одне й те саме слово з картинкою.
CustomWord parseWordEntry(String raw) {
  final parts = raw.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  var text = '';
  var emoji = '';
  for (final part in parts) {
    if (part.contains(_letters)) {
      if (text.isEmpty) text = part;
    } else if (emoji.isEmpty) {
      emoji = part;
    }
  }
  return CustomWord(normalizeWord(text), emoji);
}

/// Чистимо слово для бази: мало літер, без зайвих символів.
String normalizeWord(String raw) {
  final lower = raw.trim().toLowerCase();
  final cleaned = lower.replaceAll(RegExp(r"[^а-яіїєґ'’\-]"), ' ').trim();
  return cleaned.replaceAll(RegExp(r'\s+'), '-');
}

bool isUsableWord(String text) =>
    text.length >= 2 && text.length <= 30 && syllabify(text).join() == text;

String encodeCustomPacks(List<CustomPack> packs) =>
    jsonEncode(packs.map((p) => p.toMap()).toList());

List<CustomPack> decodeCustomPacks(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  try {
    final json = jsonDecode(raw);
    if (json is! List) return const [];
    return json
        .whereType<Map>()
        .map((e) => CustomPack.fromMap(e.cast<String, dynamic>()))
        .where((p) => p.title.isNotEmpty)
        .toList(growable: false);
  } catch (_) {
    return const [];
  }
}

/// Усі власні слова одним набором для повторювача й статистики.
List<CustomWord> allCustomWords(List<CustomPack> packs) =>
    packs.expand((p) => p.words).toList(growable: false);
