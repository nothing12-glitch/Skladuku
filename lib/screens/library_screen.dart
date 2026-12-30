import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../responsive.dart';
import '../settings.dart';
import '../theme.dart';
import '../widgets.dart';
import 'dictionary_screen.dart';
import 'holidays_screen.dart';
import 'karaoke_screen.dart';
import 'night_stories_screen.dart';
import 'reader_screen.dart';
import 'riddles_screen.dart';
import 'sound_screen.dart';
import 'stories_screen.dart';
import 'tracing_screen.dart';
import 'twisters_screen.dart';
import 'word_packs_screen.dart';

const librarySectionCount = 11;

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cols = gridColumns(context, compact: 1, medium: 2, expanded: 3);
    final tiles = <Widget>[
      _tile(context, 'stories', '📚', 'Казки', 'Читаємо разом', AppColors.sky, const StoriesScreen()),
      _tile(context, 'night', '🌙', 'На ніч', 'Тихі казки перед сном', const Color(0xFF5C6BC0), const NightStoriesScreen()),
      _tile(context, 'dictionary', '🖼️', 'Словник', 'Перші слова за категоріями', AppColors.teal, const DictionaryScreen()),
      _tile(context, 'packs', '🎒', 'Набори', '8 світів по 16 слів', const Color(0xFFE8843C), const WordPacksScreen()),
      _tile(context, 'reader', '📖', 'Читалка', 'Тексти з питанням на розуміння', const Color(0xFF2F9E7E), const ReaderScreen()),
      _tile(context, 'riddles', '❓', 'Загадки', 'Сова загадує — ти відгадуєш', AppColors.grape, const RiddlesScreen()),
      _tile(context, 'twisters', '👅', 'Скоромовки', 'Тренуємо язичок', AppColors.coral, const TwistersScreen()),
      _tile(context, 'holidays', '🎄', 'Свята', 'Різдво, Великдень, Незалежність', const Color(0xFFFFA94D), const HolidaysScreen()),
      _tile(context, 'tracing', '✍️', 'Прописи', 'Обводь літери й цифри пальцем', const Color(0xFF4DABF7), const TracingScreen()),
      _tile(context, 'karaoke', '🎤', 'Караоке', 'Читай по складах разом із голосом', const Color(0xFF20C997), const KaraokeScreen()),
      _tile(context, 'sound', '🎭', 'Голоси', 'Герої та колискова-фон', const Color(0xFF9775FA), const SoundScreen()),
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
