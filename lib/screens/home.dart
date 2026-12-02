import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../responsive.dart';
import '../settings.dart';
import '../theme.dart';
import '../widgets.dart';
import 'alphabet_screen.dart';
import 'math_screen.dart';
import 'reading_hub.dart';
import 'stories_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final wide = screenSizeOf(context) != ScreenSize.compact;

    return Scaffold(
      appBar: AppBar(title: const Text('Складуки 🦉')),
      body: AdaptiveWidth(
        maxWidth: 800,
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight),
              child: Padding(
                padding: EdgeInsets.all(wide ? 32 : 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('🦉', style: TextStyle(fontSize: wide ? 100 : 80)),
                    const SizedBox(height: 12),
                    if (settings.streakDays > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.coral.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('🔥', style: TextStyle(fontSize: 24)),
                            const SizedBox(width: 8),
                            Text(
                              '${settings.streakDays} дн. поспіль',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: AppColors.coral,
                              ),
                            ),
                            if (settings.streakBonus > 0) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.teal,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '×${settings.streakBonus + 1}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    if (settings.streakDays > 0) const SizedBox(height: 12),
                    Text('Привіт! Обери гру 👇',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 24),
                    _SectionCard(
                      emoji: '📖',
                      title: 'Читання',
                      subtitle: 'Склади, слова, мапа пригод',
                      color: AppColors.coral,
                      stars: settings.totalStars,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ReadingHub())),
                    ),
                    const SizedBox(height: 16),
                    _SectionCard(
                      emoji: '🔤',
                      title: 'Азбука',
                      subtitle: 'Літери, звуки, віршики',
                      color: AppColors.teal,
                      stars: settings.lettersLearned,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AlphabetScreen())),
                    ),
                    const SizedBox(height: 16),
                    _SectionCard(
                      emoji: '🔢',
                      title: 'Лічба',
                      subtitle: 'Цифри, рахунок, задачі',
                      color: AppColors.grape,
                      stars: settings.numbersLearned,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const MathScreen())),
                    ),
                    const SizedBox(height: 16),
                    _SectionCard(
                      emoji: '📚',
                      title: 'Казки',
                      subtitle: 'Читаємо разом',
                      color: AppColors.sky,
                      stars: settings.storiesRead,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const StoriesScreen())),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.stars,
    required this.onTap,
  });
  final String emoji, title, subtitle;
  final Color color;
  final int stars;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isLocked = onTap == null;
    return SizedBox(
      height: 100,
      child: TapTile(
        color: isLocked ? Colors.grey.shade400 : color,
        onTap: onTap ?? () {},
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 44)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Colors.white)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withValues(alpha: 0.9))),
                  ],
                ),
              ),
              if (stars > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('⭐ $stars',
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Colors.white)),
                ),
              if (isLocked)
                const Icon(Icons.lock_outline_rounded, color: Colors.white70),
            ],
          ),
        ),
      ),
    );
  }
}
