import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data.dart';
import '../settings.dart';
import '../theme.dart';
import '../widgets.dart';
import 'table.dart';
import 'words.dart';
import 'game.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final totalStars = settings.totalStars;

    return Scaffold(
      appBar: AppBar(title: const Text('Мапа пригод 🗺️')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Chip(
              label: Text('⭐ Всього зірок: $totalStars / 54',
                  style: const TextStyle(fontWeight: FontWeight.w900)),
            ),
          ),
          const SizedBox(height: 20),
          for (final loc in locations)
            _LocationCard(location: loc),
        ],
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({required this.location});
  final Location location;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(location.emoji, style: const TextStyle(fontSize: 48)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(location.name,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w900)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final level in location.levels)
              _LevelTile(level: level),
          ],
        ),
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({required this.level});
  final Level level;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final stars = settings.getLevelStars(level.id);
    final isUnlocked = level.id == 1 || settings.getLevelStars(level.id - 1) > 0;
    final isCompleted = stars > 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TapTile(
        color: isUnlocked
            ? (isCompleted ? AppColors.teal : AppColors.coral)
            : Colors.grey.shade400,
        onTap: isUnlocked ? () => _openLevel(context) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Text(level.emoji, style: const TextStyle(fontSize: 32)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(level.name,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
                    const SizedBox(height: 2),
                    Text(
                      isUnlocked
                          ? (isCompleted ? '⭐' * stars : 'Доступно')
                          : '🔒 Пройди попередній',
                      style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.9)),
                    ),
                  ],
                ),
              ),
              if (isUnlocked)
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  void _openLevel(BuildContext context) {
    Widget screen;
    switch (level.type) {
      case 'table':
        screen = const TableScreen();
        break;
      case 'words':
        screen = WordsScreen(words: level.words);
        break;
      case 'game':
        screen = GameScreen(words: level.words);
        break;
      default:
        return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}
