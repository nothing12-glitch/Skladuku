import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../responsive.dart';
import '../settings.dart';
import '../theme.dart';
import '../widgets.dart';
import 'dictionary_screen.dart';
import 'holidays_screen.dart';
import 'karaoke_screen.dart';
import 'missing_screen.dart';
import 'night_stories_screen.dart';
import 'my_packs_screen.dart';
import 'reader_screen.dart';
import 'review_screen.dart';
import 'riddles_screen.dart';
import 'sound_screen.dart';
import 'stories_screen.dart';
import 'tracing_screen.dart';
import 'twisters_screen.dart';
import 'word_packs_screen.dart';

/// Усі розділи Бібліотеки одним списком — тож лічильник не розходиться.
class _Section {
  const _Section(this.id, this.emoji, this.title, this.sub, this.color, this.screen);
  final String id, emoji, title, sub;
  final Color color;
  final Widget screen;
}

const _sections = <_Section>[
  _Section('stories', '📚', 'Казки', 'Читаємо разом', AppColors.sky, StoriesScreen()),
  _Section('night', '🌙', 'На ніч', 'Тихі казки перед сном', Color(0xFF5C6BC0), NightStoriesScreen()),
  _Section('dictionary', '🖼️', 'Словник', 'Перші слова за категоріями', AppColors.teal, DictionaryScreen()),
  _Section('packs', '🎒', 'Набори', '10 світів по 16 слів', Color(0xFFE8843C), WordPacksScreen()),
  _Section('reader', '📖', 'Читалка', 'Тексти з питанням на розуміння', Color(0xFF2F9E7E), ReaderScreen()),
  _Section('riddles', '❓', 'Загадки', 'Сова загадує — ти відгадуєш', AppColors.grape, RiddlesScreen()),
  _Section('twisters', '👅', 'Скоромовки', 'Тренуємо язичок', AppColors.coral, TwistersScreen()),
  _Section('holidays', '🎄', 'Свята', 'Різдво, Великдень, Незалежність', Color(0xFFFFA94D), HolidaysScreen()),
  _Section('tracing', '✍️', 'Прописи', 'Обводь літери й цифри пальцем', Color(0xFF4DABF7), TracingScreen()),
  _Section('karaoke', '🎤', 'Караоке', 'Читай по складах разом із голосом', Color(0xFF20C997), KaraokeScreen()),
  _Section('sound', '🎭', 'Голоси', 'Герої та колискова-фон', Color(0xFF9775FA), SoundScreen()),
  _Section('review', '🔁', 'Повторювач', 'Слова, які час пригадати', Color(0xFF5C7CFA), ReviewScreen()),
  _Section('missing', '👀', 'Що зникло?', "Пам'ять і слова", Color(0xFF9C6ADE), MissingScreen()),
  _Section('myPacks', '💛', 'Мої набори', 'Слова вашої родини', Color(0xFFE64980), MyPacksScreen()),
];

final int librarySectionCount = _sections.length;

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cols = gridColumns(context, compact: 1, medium: 2, expanded: 3);
    final tiles = [for (final t in _sections)
      _tile(context, t.id, t.emoji, t.title, t.sub, t.color, t.screen),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Бібліотека 📚')),
      body: SafeArea(
        child: AdaptiveWidth(
          maxWidth: 1000,
          child: GridView.count(
            padding: const EdgeInsets.all(18),
            crossAxisCount: cols,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: screenSizeOf(context) != ScreenSize.compact ? 2.1 : 2.4,
            children: tiles,
          ),
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, String id, String emoji, String title, String sub,
      Color color, Widget screen) {
    return TapTile(
      color: color,
      onTap: () {
        context.read<AppSettings>().markLibrarySection(id);
        Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 40)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: Colors.white)),
                  const SizedBox(height: 2),
                  Text(sub,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.9))),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white70, size: 30),
          ],
        ),
      ),
    );
  }
}
