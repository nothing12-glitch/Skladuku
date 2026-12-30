import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'settings.dart';

class Achievement {
  const Achievement(this.id, this.emoji, this.name, this.desc, this.check);
  final String id;
  final String emoji;
  final String name;
  final String desc;
  final bool Function(AppSettings s) check;
}

final achievements = <Achievement>[
  Achievement('first_word', '🐣', 'Перше слово', 'Прочитай перше слово',
      (s) => s.wordsRead >= 1),
  Achievement('ten_words', '📚', 'Десяточка', 'Прочитай 10 слів',
      (s) => s.wordsRead >= 10),
  Achievement('reader_25', '🎓', 'Читака', 'Прочитай 25 слів',
      (s) => s.wordsRead >= 25),
  Achievement('champ_50', '🏅', 'Чемпіон читання', 'Прочитай 50 слів',
      (s) => s.wordsRead >= 50),
  Achievement('first_star', '⭐', 'Перша зірка', 'Здобудь першу зірку',
      (s) => s.totalStars >= 1),
  Achievement('ten_stars', '🌟', 'Зорепад', 'Збери 10 зірок',
      (s) => s.totalStars >= 10),
  Achievement('thirty_stars', '💫', 'Зоряний шлях', 'Збери 30 зірок',
      (s) => s.totalStars >= 30),
  Achievement('sixty_stars', '🌌', 'Зоряне небо', 'Збери 60 зірок',
      (s) => s.totalStars >= 60),
  Achievement('first_game', '🎮', 'Гравець', 'Пройди раунд «Збери слово»',
      (s) => s.gamesPlayed >= 1),
  Achievement('ten_games', '🕹️', 'Ігроман', 'Пройди 10 раундів «Збери слово»',
      (s) => s.gamesPlayed >= 10),
  Achievement('perfect', '💯', 'Без помилок', 'Отримай 3 зірки за раунд',
      (s) => s.perfectRounds >= 1),
  Achievement('five_perfect', '🎯', 'Снайпер', '5 раундів без помилок',
      (s) => s.perfectRounds >= 5),
  Achievement('memory_win', '🃏', "Пам'ять", 'Виграй у Меморі',
      (s) => s.memoryWins >= 1),
  Achievement('memory_five', '🧠', 'Гострий розум', 'Виграй у Меморі 5 разів',
      (s) => s.memoryWins >= 5),
  Achievement('memory_smart', '🍀', 'Щасливчик',
      'Виграй Меморі майже без промахів', (s) => s.memorySmartWins >= 1),
  Achievement('syllables_50', '🔊', 'Голосистий', 'Прослухай 50 складів',
      (s) => s.syllablesHeard >= 50),
  Achievement('levels_4', '🗺️', 'Мандрівник', 'Пройди 4 рівні на мапі',
      (s) => s.levelsDone >= 4),
  Achievement('levels_12', '🧭', 'Первопроходець', 'Пройди 12 рівнів на мапі',
      (s) => s.levelsDone >= 12),
  Achievement('levels_24', '🦉', 'Легенда Складуків', 'Пройди всі 24 рівні',
      (s) => s.levelsDone >= 24),
  Achievement('alphabet_first', '🔤', 'Перша літера',
      'Відкрий першу літеру Азбуки', (s) => s.lettersLearned >= 1),
  Achievement('alphabet_half', '📖', 'Пів азбуки', 'Відкрий 17 літер',
      (s) => s.lettersLearned >= 17),
  Achievement('alphabet_all', '🎓', 'Знаю абетку', 'Відкрий усі 33 літери',
      (s) => s.lettersLearned >= 33),
  Achievement('math_first', '🔢', 'Перша цифра', 'Вивчи першу цифру',
      (s) => s.numbersLearned >= 1),
  Achievement('math_all', '🎓', 'Знаю цифри', 'Вивчи всі 11 цифр',
      (s) => s.numbersLearned >= 11),
  Achievement('counting_5', '🎯', 'Лічильник', 'Виграй 5 ігор «Порахуй»',
      (s) => s.countingWins >= 5),
  Achievement('addition_5', '➕', 'Математик', "Розв'яжи 5 прикладів",
      (s) => s.additionWins >= 5),
  Achievement('story_first', '📚', 'Перша казка', 'Прочитай першу казку',
      (s) => s.storiesRead >= 1),
  Achievement('story_three', '📖', 'Казкар', 'Прочитай 3 казки',
      (s) => s.storiesRead >= 3),
  Achievement('story_all', '🏆', 'Знавець казок', 'Прочитай усі 15 історій',
      (s) => s.storiesRead >= 15),
  Achievement('story_ten', '📚', 'Бібліотекар', 'Прочитай 10 казок',
      (s) => s.storiesRead >= 10),
  Achievement('library_three', '🗃️', 'Цікавун',
      'Загляни у 3 розділи Бібліотеки', (s) => s.librarySectionsVisited >= 3),
  Achievement('library_all', '📚', 'Усі полиці',
      'Відкрий усі 9 розділів Бібліотеки', (s) => s.librarySectionsVisited >= 9),
  Achievement('syllables_500', '📣', 'Диктор', 'Прослухай 500 складів',
      (s) => s.syllablesHeard >= 500),
  Achievement('streak_3', '🔥', 'Три дні', 'Граєш 3 дні поспіль',
      (s) => s.streakDays >= 3),
  Achievement('streak_7', '⚡', 'Тиждень', 'Граєш 7 днів поспіль',
      (s) => s.streakDays >= 7),
  Achievement('streak_30', '🌟', 'Місяць', 'Граєш 30 днів поспіль',
      (s) => s.streakDays >= 30),
];

void checkAchievements(BuildContext context) {
  final s = context.read<AppSettings>();
  final seen = s.seenAchievements;
  final fresh = achievements
      .where((a) => !seen.contains(a.id) && a.check(s))
      .toList();
  if (fresh.isEmpty) return;
  s.markAchievementsSeen(fresh.map((a) => a.id));
  final a = fresh.last;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('🏅 Нове досягнення: ${a.emoji} ${a.name}!'),
      duration: const Duration(seconds: 3),
    ),
  );
}
