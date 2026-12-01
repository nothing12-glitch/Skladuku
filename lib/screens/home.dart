import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../responsive.dart';
import '../settings.dart';
import '../theme.dart';
import '../widgets.dart';
import 'map.dart';
import 'achievements_screen.dart';
import 'settings.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final wordsRead = settings.wordsRead;
    final totalStars = settings.totalStars;
    final wide = screenSizeOf(context) != ScreenSize.compact;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Складики 🦉'),
        actions: [
          IconButton(
            tooltip: 'Досягнення',
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const AchievementsScreen())),
          ),
          IconButton(
            tooltip: 'Для дорослих',
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => openSettingsWithGate(context),
          ),
        ],
      ),
      body: AdaptiveWidth(
        maxWidth: 640,
        child: Padding(
          padding: EdgeInsets.all(wide ? 32 : 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('🦉', style: TextStyle(fontSize: wide ? 128 : 96)),
              const SizedBox(height: 16),
              Text('Привіт! 👋',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              const Text('Вчимося читати по складах!', textAlign: TextAlign.center),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: wide ? 72 : 64,
                child: TapTile(
                  color: AppColors.coral,
                  onTap: () => Navigator.push(
                      context, MaterialPageRoute(builder: (_) => const MapScreen())),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('🗺️', style: TextStyle(fontSize: wide ? 36 : 32)),
                      const SizedBox(width: 12),
                      Text('Мапа пригод',
                          style: TextStyle(
                              fontSize: wide ? 26 : 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.white)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Chip(label: Text('⭐ $totalStars')),
                  const SizedBox(width: 8),
                  Chip(label: Text('📖 $wordsRead')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
