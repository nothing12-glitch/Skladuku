import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../settings.dart';
import '../theme.dart';
import '../widgets.dart';
import 'table.dart';
import 'words.dart';
import 'game.dart';
import 'settings.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wordsRead = context.watch<AppSettings>().wordsRead;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Складики 🦉'),
        actions: [
          IconButton(
            tooltip: 'Для дорослих',
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => openSettingsWithGate(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Привіт! 👋',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          const Text('Обери гру — і вчимося читати по складах!'),
          const SizedBox(height: 20),
          _ModeCard(
            emoji: '🧩',
            title: 'Таблиця складів',
            subtitle: 'ба · бо · бу · би · бі · бе',
            color: AppColors.teal,
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const TableScreen())),
          ),
          const SizedBox(height: 16),
          _ModeCard(
            emoji: '📖',
            title: 'Читаємо слова',
            subtitle: 'ма-ма · со-ба-ка · ра-ке-та',
            color: AppColors.grape,
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const WordsScreen())),
          ),
          const SizedBox(height: 16),
          _ModeCard(
            emoji: '🎮',
            title: 'Збери слово',
            subtitle: 'Склади розсипались — збери слово!',
            color: AppColors.coral,
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const GameScreen())),
          ),
          const SizedBox(height: 24),
          Center(child: Chip(label: Text('⭐ Прочитано слів: $wordsRead'))),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
  final String emoji, title, subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 130,
      child: TapTile(
        color: color,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 52)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        style: TextStyle(
                            fontSize: 15, color: Colors.white.withValues(alpha: 0.9))),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
