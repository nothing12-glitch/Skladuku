import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'night_stories_data.dart';
import 'settings.dart';
import 'stories_data.dart';
import 'word_packs.dart';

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
  Achievement('story_all', '🏆', 'Знавець казок',
      'Прочитай усі казки та історії на ніч',
      (s) => s.storiesRead >= stories.length + nightTaleCount),
  Achievement('story_ten', '📚', 'Бібліотекар', 'Прочитай 10 казок',
      (s) => s.storiesRead >= 10),
  Achievement('library_three', '🗃️', 'Цікавун',
      'Загляни у 3 розділи Бібліотеки', (s) => s.librarySectionsVisited >= 3),
  Achievement('library_all', '📚', 'Усі полиці',
      'Відкрий усі 11 розділів Бібліотеки', (s) => s.librarySectionsVisited >= 11),
  Achievement('syllables_500', '📣', 'Диктор', 'Прослухай 500 складів',
      (s) => s.syllablesHeard >= 500),
  Achievement('streak_3', '🔥', 'Три дні', 'Граєш 3 дні поспіль',
      (s) => s.streakDays >= 3),
  Achievement('streak_7', '⚡', 'Тиждень', 'Граєш 7 днів поспіль',
      (s) => s.streakDays >= 7),
  Achievement('streak_30', '🌟', 'Місяць', 'Граєш 30 днів поспіль',
      (s) => s.streakDays >= 30),
  // === v1.8.0: читалка, набори, сім'я ===
  Achievement('reader_first', '🍓', 'Перша сторінка', 'Прочитай перший текст цілком',
      (s) => s.textsRead >= 1),
  Achievement('reader_five', '📗', 'Пʼять історій', 'Прочитай 5 текстів у Читалці',
      (s) => s.textsRead >= 5),
  Achievement('reader_fifteen', '🏵️', 'Гортач', 'Прочитай 15 текстів',
      (s) => s.textsRead >= 15),
  Achievement('reader_all', '🏛️', 'Уся читалка',
      'Прочитай усі 24 тексти чотирьох рівнів', (s) => s.textsRead >= 24),
  Achievement('wpm_20', '🐢', 'Рівний темп', 'Прочитай текст на 20 сл./хв',
      (s) => s.wpmBest >= 20),
  Achievement('wpm_40', '🐇', 'Швидкий читака', 'Темп читання 40 сл./хв',
      (s) => s.wpmBest >= 40),
  Achievement('wpm_70', '🚀', 'Ракета читання', 'Темп читання 70 сл./хв',
      (s) => s.wpmBest >= 70),
  Achievement('pack_first', '🎒', 'Перший набір', 'Топни перше слово в наборах',
      (s) => s.wordsKnown >= 1),
  Achievement('pack_twenty', '🧺', 'Два десятки', 'Вивчи 20 слів із наборів',
      (s) => s.wordsKnown >= 20),
  Achievement('pack_fifty', '🌻', 'Лексиконосець', 'Вивчи 50 слів із наборів',
      (s) => s.wordsKnown >= 50),
  Achievement('pack_all', '👑', 'Знавець наборів',
      'Вивчи всі $packWordCount слів восьми наборів',
      (s) => s.wordsKnown >= packWordCount),
  Achievement('two_children', '🧑‍🤝‍🧑', 'Двоє грають', 'Додай другу дитину в профілі',
      (s) => s.profileCount >= 2),
  Achievement('family_stars', '🌈', 'Сімейне сузірʼя', 'Разом у дітей 60 зірок',
      (s) => s.familyStars >= 60),
  Achievement('goal_day', '🎯', 'Мета взята', 'Виконай щоденну мету читання',
      (s) => s.goalReached),
  Achievement('week_full', '📅', 'Тиждень без пропусків',
      'Читай 7 днів поспіль хоча б по слову', (s) => s.weeklyActiveDays >= 7),
];

void checkAchievements(BuildContext context) {
  final s = context.read<AppSettings>();
  final seen = s.seenAchievements;
  final fresh = achievements
      .where((a) => !seen.contains(a.id) && a.check(s))
      .toList();
  if (fresh.isEmpty) return;
  s.markAchievementsSeen(fresh.map((a) => a.id));
  s.setFreshAchievements(s.freshAchievementCount + fresh.length);
  final a = fresh.last;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('🏅 Нове досягнення: ${a.emoji} ${a.name}!'),
      duration: const Duration(seconds: 3),
    ),
  );
}
